import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../units.dart';

/// Shows a searchable bottom sheet of [category]'s units.
Future<Unit?> showUnitPicker(
  BuildContext context, {
  required Category category,
  required Unit selected,
  required String title,
}) {
  return showModalBottomSheet<Unit>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (context) =>
        _UnitPicker(category: category, selected: selected, title: title),
  );
}

class _UnitPicker extends StatefulWidget {
  const _UnitPicker({
    required this.category,
    required this.selected,
    required this.title,
  });

  final Category category;
  final Unit selected;
  final String title;

  @override
  State<_UnitPicker> createState() => _UnitPickerState();
}

class _UnitPickerState extends State<_UnitPicker> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final query = _query.toLowerCase();
    final units = widget.category.units
        .where(
          (u) =>
              u.name.toLowerCase().contains(query) ||
              u.symbol.toLowerCase().contains(query),
        )
        .toList();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      builder: (context, controller) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Row(
              children: [
                Icon(widget.category.icon, color: scheme.primary),
                const SizedBox(width: 10),
                Text(
                  widget.title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              onChanged: (text) => setState(() => _query = text),
              decoration: const InputDecoration(
                hintText: 'Search units',
                prefixIcon: Icon(Icons.search_rounded),
                isDense: true,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              controller: controller,
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
              itemCount: units.length,
              itemBuilder: (context, index) {
                final unit = units[index];
                final selected = unit == widget.selected;
                return ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  selected: selected,
                  selectedTileColor: isDark
                      ? const Color(0xFF2A2560)
                      : Brand.mist,
                  leading: Container(
                    width: 52,
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      color: selected
                          ? scheme.primary
                          : (isDark ? const Color(0xFF2A2740) : Brand.mist),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          unit.symbol,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: selected ? scheme.onPrimary : scheme.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  title: Text(
                    unit.name,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  trailing: selected
                      ? Icon(Icons.check_circle_rounded, color: scheme.primary)
                      : null,
                  onTap: () => Navigator.of(context).pop(unit),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
