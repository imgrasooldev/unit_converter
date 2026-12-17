import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// The converter's calculator keypad.
class Keypad extends StatelessWidget {
  const Keypad({
    super.key,
    required this.onKey,
    required this.onEquals,
    required this.isOpen,
    required this.onToggle,
    this.keyHeight = 46,
  });

  final double keyHeight;

  final ValueChanged<String> onKey;
  final VoidCallback onEquals;
  final bool isOpen;
  final VoidCallback onToggle;

  static const _rows = [
    ['C', '()', '%', '÷'],
    ['7', '8', '9', '×'],
    ['4', '5', '6', '−'],
    ['1', '2', '3', '+'],
    ['.', '0', '⌫', '='],
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF17151F) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Brand.deep.withValues(alpha: isDark ? 0.4 : 0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              button: true,
              label: isOpen ? 'Hide keypad' : 'Show keypad',
              child: InkWell(
                key: const ValueKey('keypad-toggle'),
                borderRadius: BorderRadius.circular(12),
                onTap: onToggle,
                child: SizedBox(
                  height: 26,
                  width: double.infinity,
                  child: Center(
                    child: isOpen
                        ? Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .colorScheme
                                  .outlineVariant,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          )
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.dialpad_rounded,
                                size: 18,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Show keypad',
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ),
            if (isOpen)
              for (final row in _rows)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2.5),
                  child: Row(
                    children: [
                      for (final key in row)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: _Key(
                              label: key,
                              height: keyHeight,
                              onTap: () => key == '=' ? onEquals() : onKey(key),
                              onLongPress: key == '⌫' ? () => onKey('C') : null,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({
    required this.label,
    required this.onTap,
    required this.height,
    this.onLongPress,
  });

  final String label;
  final double height;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  bool get _isOperator => '÷×−+%()'.contains(label);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    Color background;
    Color foreground;
    if (label == '=') {
      background = scheme.primary;
      foreground = scheme.onPrimary;
    } else if (label == 'C') {
      background = isDark ? const Color(0xFF3A1F2A) : const Color(0xFFFCEBEB);
      foreground = isDark ? const Color(0xFFF09595) : const Color(0xFFA32D2D);
    } else if (_isOperator) {
      background = isDark ? const Color(0xFF2A2560) : Brand.mist;
      foreground = isDark ? Brand.pale : Brand.main;
    } else {
      background = isDark ? const Color(0xFF221F30) : const Color(0xFFF7F6FE);
      foreground = scheme.onSurface;
    }

    final Widget content = label == '⌫'
        ? Icon(Icons.backspace_outlined, color: foreground, size: 22)
        : Text(
            label,
            style: theme.textTheme.titleLarge?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w600,
            ),
          );

    return Semantics(
      button: true,
      label: label == '⌫' ? 'Backspace' : label,
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          key: ValueKey('key-$label'),
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          onLongPress: onLongPress,
          child: SizedBox(
            height: height,
            child: Center(child: content),
          ),
        ),
      ),
    );
  }
}
