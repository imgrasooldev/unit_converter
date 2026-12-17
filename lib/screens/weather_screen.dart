import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../net.dart';
import '../theme.dart';
import '../weather.dart';
import 'currency_screen.dart' show offlineNotice;

/// Weather and a 7-day forecast for a city picked from the app's list.
class WeatherScreen extends StatelessWidget {
  const WeatherScreen({super.key});

  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  static String _hour(DateTime time) {
    final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
    return '$hour ${time.hour < 12 ? 'AM' : 'PM'}';
  }

  static String _clock(DateTime time) {
    final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute ${time.hour < 12 ? 'AM' : 'PM'}';
  }

  Future<void> _pickCity(BuildContext context, WeatherStore store) async {
    final city = await showModalBottomSheet<City>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => _CityPicker(selected: store.city),
    );
    if (city != null) {
      await store.selectCity(city);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context).weather;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final theme = Theme.of(context);
        final report = store.report;
        return Scaffold(
          appBar: AppBar(
            title: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => _pickCity(context, store),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.location_city_rounded,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        store.city.name,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Icon(Icons.expand_more_rounded),
                  ],
                ),
              ),
            ),
            actions: [
              IconButton(
                tooltip: 'Refresh weather',
                onPressed: store.loading
                    ? null
                    : () => store.refresh(force: true),
                icon: store.loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      )
                    : const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: () => store.refresh(force: true),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                if (store.error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: offlineNotice(
                      store.error!,
                      () => store.refresh(force: true),
                    ),
                  ),
                if (report == null && store.error == null)
                  const Padding(
                    padding: EdgeInsets.only(top: 120),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                if (report != null) ...[
                  _NowCard(report: report, city: store.city),
                  const SizedBox(height: 12),
                  _StatsRow(report: report),
                  const SizedBox(height: 16),
                  Text(
                    'Next 24 hours',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 108,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: report.hours.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final hour = report.hours[index];
                        final info = describeWeather(
                          hour.code,
                          isDay: hour.isDay,
                        );
                        return Container(
                          width: 66,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: index == 0
                                ? theme.colorScheme.primary
                                : theme.cardTheme.color,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: index == 0
                                  ? theme.colorScheme.primary
                                  : (theme.brightness == Brightness.dark
                                        ? const Color(0xFF2A2740)
                                        : const Color(0xFFE6E4F8)),
                            ),
                          ),
                          child: DefaultTextStyle.merge(
                            style: TextStyle(
                              color: index == 0 ? Colors.white : null,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  index == 0 ? 'Now' : _hour(hour.time),
                                  style: const TextStyle(fontSize: 12),
                                ),
                                Icon(
                                  info.icon,
                                  color: index == 0
                                      ? Colors.white
                                      : theme.colorScheme.primary,
                                ),
                                Text(
                                  '${hour.temperature.round()}°',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '7-day forecast',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: Column(
                      children: [
                        for (final (index, day) in report.days.indexed)
                          _DayRow(
                            label: index == 0
                                ? 'Today'
                                : _weekdays[day.date.weekday - 1],
                            day: day,
                            weekMin: report.days
                                .map((d) => d.min)
                                .reduce((a, b) => a < b ? a : b),
                            weekMax: report.days
                                .map((d) => d.max)
                                .reduce((a, b) => a > b ? a : b),
                          ),
                      ],
                    ),
                  ),
                  if (report.days.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _SunTile(
                            icon: Icons.wb_twilight_rounded,
                            label: 'Sunrise',
                            value: _clock(report.days.first.sunrise),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _SunTile(
                            icon: Icons.nights_stay_rounded,
                            label: 'Sunset',
                            value: _clock(report.days.first.sunset),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 16),
                  Text(
                    [
                      if (store.updated != null)
                        'Updated ${timeAgo(store.updated!)}',
                      'Weather data by Open-Meteo.com',
                    ].join(' · '),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _NowCard extends StatelessWidget {
  const _NowCard({required this.report, required this.city});

  final WeatherReport report;
  final City city;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final info = describeWeather(report.code, isDay: report.isDay);
    final today = report.days.isEmpty ? null : report.days.first;
    final subtle = Colors.white.withValues(alpha: 0.78);
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      decoration: BoxDecoration(
        gradient: Brand.header(theme.brightness),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${city.name}, ${city.country}',
                  style: theme.textTheme.bodyMedium?.copyWith(color: subtle),
                ),
                const SizedBox(height: 4),
                Text(
                  '${report.temperature.round()}°',
                  key: const ValueKey('weather-temp'),
                  style: theme.textTheme.displayLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w300,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  info.label,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (today != null)
                  Text(
                    'H ${today.max.round()}°  ·  L ${today.min.round()}°  ·  '
                    'Feels ${report.feelsLike.round()}°',
                    style: theme.textTheme.bodySmall?.copyWith(color: subtle),
                  ),
              ],
            ),
          ),
          Icon(info.icon, size: 92, color: const Color(0xFFFAC775)),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.report});

  final WeatherReport report;

  @override
  Widget build(BuildContext context) {
    final today = report.days.isEmpty ? null : report.days.first;
    final stats = <(IconData, String, String)>[
      (Icons.water_drop_outlined, 'Humidity', '${report.humidity}%'),
      (Icons.air_rounded, 'Wind', '${report.wind.round()} km/h'),
      (Icons.umbrella_outlined, 'Rain', '${today?.rainChance ?? 0}%'),
      (Icons.light_mode_outlined, 'UV', '${today?.uvIndex.round() ?? 0}'),
    ];
    return Row(
      children: [
        for (final (index, (icon, label, value)) in stats.indexed) ...[
          if (index > 0) const SizedBox(width: 8),
          Expanded(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  children: [
                    Icon(
                      icon,
                      size: 20,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      child: Text(
                        value,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Text(label, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({
    required this.label,
    required this.day,
    required this.weekMin,
    required this.weekMax,
  });

  final String label;
  final DayWeather day;
  final double weekMin;
  final double weekMax;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final info = describeWeather(day.code);
    final span = (weekMax - weekMin).abs() < 0.1 ? 1 : weekMax - weekMin;
    final start = (day.min - weekMin) / span;
    final end = (day.max - weekMin) / span;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          SizedBox(
            width: 52,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Icon(info.icon, size: 22, color: theme.colorScheme.primary),
          SizedBox(
            width: 44,
            child: Text(
              day.rainChance >= 20 ? '${day.rainChance}%' : '',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: const Color(0xFF378ADD),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          SizedBox(
            width: 34,
            child: Text(
              '${day.min.round()}°',
              textAlign: TextAlign.right,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) => Container(
                height: 6,
                decoration: BoxDecoration(
                  color: theme.brightness == Brightness.dark
                      ? const Color(0xFF2A2740)
                      : Brand.mist,
                  borderRadius: BorderRadius.circular(3),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      left: constraints.maxWidth * start,
                      width: (constraints.maxWidth * (end - start)).clamp(
                        6,
                        constraints.maxWidth,
                      ),
                      top: 0,
                      bottom: 0,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF7F77DD), Color(0xFFEF9F27)],
                          ),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 34,
            child: Text(
              '${day.max.round()}°',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _SunTile extends StatelessWidget {
  const _SunTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFFEF9F27)),
        title: Text(label, style: Theme.of(context).textTheme.bodySmall),
        subtitle: Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        ),
      ),
    );
  }
}

class _CityPicker extends StatefulWidget {
  const _CityPicker({required this.selected});

  final City selected;

  @override
  State<_CityPicker> createState() => _CityPickerState();
}

class _CityPickerState extends State<_CityPicker> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final query = _query.toLowerCase();
    final list = cities
        .where(
          (c) =>
              c.name.toLowerCase().contains(query) ||
              c.country.toLowerCase().contains(query),
        )
        .toList();
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      builder: (context, controller) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              onChanged: (text) => setState(() => _query = text),
              decoration: const InputDecoration(
                hintText: 'Search city',
                prefixIcon: Icon(Icons.search_rounded),
                isDense: true,
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: controller,
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
              itemCount: list.length,
              itemBuilder: (context, index) {
                final city = list[index];
                final selected = city == widget.selected;
                return ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  selected: selected,
                  selectedTileColor: isDark
                      ? const Color(0xFF2A2560)
                      : Brand.mist,
                  leading: Icon(
                    Icons.location_on_outlined,
                    color: scheme.primary,
                  ),
                  title: Text(
                    city.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(city.country),
                  trailing: selected
                      ? Icon(Icons.check_circle_rounded, color: scheme.primary)
                      : null,
                  onTap: () => Navigator.pop(context, city),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
