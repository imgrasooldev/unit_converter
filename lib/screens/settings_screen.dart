import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../theme.dart';
import '../units.dart';
import '../update.dart';
import '../widgets/update_dialog.dart';
import 'tools_screen.dart' show toolCount;

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const _decimalChoices = <int?>[null, 0, 2, 4, 6, 8];

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final unitCount = categories.fold<int>(0, (sum, c) => sum + c.units.length);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          const _SectionTitle('Appearance'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Theme', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<ThemeMode>(
                      segments: const [
                        ButtonSegment(
                          value: ThemeMode.system,
                          icon: Icon(Icons.brightness_auto_rounded),
                          label: Text('System'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.light,
                          icon: Icon(Icons.light_mode_rounded),
                          label: Text('Light'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.dark,
                          icon: Icon(Icons.dark_mode_rounded),
                          label: Text('Dark'),
                        ),
                      ],
                      selected: {state.themeMode},
                      showSelectedIcon: false,
                      onSelectionChanged: (value) =>
                          state.setThemeMode(value.first),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const _SectionTitle('Numbers'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const _SettingIcon(Icons.pin_rounded),
                  title: const Text('Decimal places'),
                  subtitle: const Text('How results are rounded'),
                  trailing: DropdownButton<int?>(
                    value: state.decimals,
                    underline: const SizedBox.shrink(),
                    borderRadius: BorderRadius.circular(16),
                    items: [
                      for (final places in _decimalChoices)
                        DropdownMenuItem(
                          value: places,
                          child: Text(places == null ? 'Auto' : '$places'),
                        ),
                    ],
                    onChanged: state.setDecimals,
                  ),
                ),
                SwitchListTile(
                  secondary: const _SettingIcon(Icons.format_list_numbered),
                  title: const Text('Thousands separator'),
                  subtitle: Text(
                    formatNumber(1234567.89, grouping: state.grouping),
                  ),
                  value: state.grouping,
                  onChanged: state.setGrouping,
                ),
                SwitchListTile(
                  secondary: const _SettingIcon(Icons.vibration_rounded),
                  title: const Text('Vibrate on tap'),
                  subtitle: const Text('Light feedback on keys and buttons'),
                  value: state.haptics,
                  onChanged: state.setHaptics,
                ),
              ],
            ),
          ),
          const _SectionTitle('Data'),
          Card(
            child: ListTile(
              leading: const _SettingIcon(Icons.history_toggle_off_rounded),
              title: const Text('Clear history'),
              subtitle: Text('${state.history.length} saved conversions'),
              enabled: state.history.isNotEmpty,
              onTap: () {
                state.clearHistory();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('History cleared')),
                );
              },
            ),
          ),
          const _SectionTitle('About'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: Brand.header(theme.brightness),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(
                      Icons.swap_horiz_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Unit Converter',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text('Version $appVersion'),
                        const SizedBox(height: 4),
                        Text(
                          '${categories.length} categories · $unitCount units · '
                          '$toolCount tools · currency · weather',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const _SettingIcon(Icons.system_update_rounded),
              title: const Text('Check for updates'),
              subtitle: const Text('Get the newest version from Google Play'),
              onTap: () => checkForUpdateNow(context, state.updates),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                Icons.verified_user_rounded,
                size: 18,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'No account, no ads, no tracking. Converter and tools work '
                  'offline. Currency rates, weather and update notices are '
                  'downloaded from public services; nothing about you is '
                  'sent. Your '
                  'favorites and history stay on this phone.',
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
      child: Text(
        text.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          letterSpacing: 1.2,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _SettingIcon extends StatelessWidget {
  const _SettingIcon(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2560) : Brand.mist,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: Theme.of(context).colorScheme.primary, size: 22),
    );
  }
}
