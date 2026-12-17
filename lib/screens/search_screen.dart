import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../theme.dart';
import '../units.dart';

/// Finds any unit across all categories and opens it in the converter.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final query = _query.trim().toLowerCase();

    final matches = <(Category, Unit)>[
      for (final category in categories)
        for (final unit in category.units)
          if (query.isEmpty ||
              unit.name.toLowerCase().contains(query) ||
              unit.symbol.toLowerCase().contains(query) ||
              category.name.toLowerCase().contains(query))
            (category, unit),
    ];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          autofocus: true,
          onChanged: (text) => setState(() => _query = text),
          decoration: const InputDecoration(
            hintText: 'Search units: marla, tola, psi…',
            filled: false,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
          ),
        ),
      ),
      body: matches.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.search_off_rounded,
                    size: 56,
                    color: scheme.outline,
                  ),
                  const SizedBox(height: 12),
                  Text('No unit called "$_query"'),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
              itemCount: matches.length,
              itemBuilder: (context, index) {
                final (category, unit) = matches[index];
                return ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  leading: CircleAvatar(
                    backgroundColor: isDark
                        ? const Color(0xFF2A2560)
                        : Brand.mist,
                    child: Icon(category.icon, color: scheme.primary),
                  ),
                  title: Text(
                    unit.name,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  subtitle: Text('${category.name} · ${unit.symbol}'),
                  trailing: const Icon(Icons.north_west_rounded, size: 18),
                  onTap: () {
                    AppScope.read(context)
                        .open(category.name, fromName: unit.name);
                    Navigator.of(context).pop();
                  },
                );
              },
            ),
    );
  }
}
