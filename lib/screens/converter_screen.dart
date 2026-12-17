import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../expression.dart';
import '../share.dart';
import '../theme.dart';
import '../units.dart';
import '../widgets/keypad.dart';
import '../widgets/unit_picker.dart';
import 'search_screen.dart';

class ConverterScreen extends StatelessWidget {
  const ConverterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        _Header(),
        _CategoryBar(),
        Expanded(child: _AllUnitsList()),
        _KeypadPanel(),
      ],
    );
  }
}

void _toast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
}

String _resultLine(AppState state) =>
    '${state.format(state.value)} ${state.from.symbol} = '
    '${state.format(state.result)} ${state.to.symbol}';

class _Header extends StatefulWidget {
  const _Header();

  @override
  State<_Header> createState() => _HeaderState();
}

class _HeaderState extends State<_Header> {
  double _swapTurns = 0;

  Future<void> _pickUnit(AppState state, {required bool isFrom}) async {
    final unit = await showUnitPicker(
      context,
      category: state.category,
      selected: isFrom ? state.from : state.to,
      title: isFrom ? 'Convert from' : 'Convert to',
    );
    if (unit != null) {
      isFrom ? state.setFrom(unit) : state.setTo(unit);
    }
  }

  void _copy(AppState state) {
    if (state.result == null) {
      return;
    }
    state.tap();
    state.commitHistory();
    Clipboard.setData(
      ClipboardData(text: '${state.format(state.result)} ${state.to.symbol}'),
    );
    _toast(context, 'Result copied');
  }

  Future<void> _share(AppState state) async {
    if (state.result == null) {
      return;
    }
    state.tap();
    state.commitHistory();
    final text = _resultLine(state);
    if (!await shareText(text)) {
      await Clipboard.setData(ClipboardData(text: text));
      if (mounted) {
        _toast(context, 'Copied to share');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    const onHeader = Colors.white;
    final showExpression = isCalculation(state.input);

    return Container(
      decoration: BoxDecoration(
        gradient: Brand.header(theme.brightness),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 8, 14),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Unit Converter',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: onHeader,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Search units',
                    color: onHeader,
                    icon: const Icon(Icons.search_rounded),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const SearchScreen(),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: state.isFavorite
                        ? 'Remove from favorites'
                        : 'Add to favorites',
                    color: onHeader,
                    icon: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      transitionBuilder: (child, animation) =>
                          ScaleTransition(scale: animation, child: child),
                      child: Icon(
                        state.isFavorite
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        key: ValueKey(state.isFavorite),
                        color: state.isFavorite
                            ? const Color(0xFFFAC775)
                            : onHeader,
                      ),
                    ),
                    onPressed: () {
                      state.tap();
                      state.toggleFavorite();
                      _toast(
                        context,
                        state.isFavorite
                            ? 'Added to favorites'
                            : 'Removed from favorites',
                      );
                    },
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.16),
                    ),
                  ),
                  child: Column(
                    children: [
                      _ValueRow(
                        label: 'From',
                        unit: state.from,
                        onPickUnit: () => _pickUnit(state, isFrom: true),
                        caption: showExpression ? state.input : null,
                        value: showExpression
                            ? state.format(state.value)
                            : (state.input.isEmpty ? '0' : state.input),
                        valueKey: const ValueKey('input-display'),
                        dimValue: state.input.isEmpty,
                      ),
                      SizedBox(
                        height: 1,
                        child: Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.center,
                          children: [
                            Container(
                              height: 1,
                              color: Colors.white.withValues(alpha: 0.16),
                            ),
                            Positioned(
                              left: 0,
                              right: 0,
                              child: Center(
                                child: _SwapButton(
                                  turns: _swapTurns,
                                  onPressed: () {
                                    state.tap();
                                    setState(() => _swapTurns += 0.5);
                                    state.swap();
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      _ValueRow(
                        label: 'To',
                        unit: state.to,
                        onPickUnit: () => _pickUnit(state, isFrom: false),
                        value: state.format(state.result),
                        valueKey: const ValueKey('result'),
                        emphasize: true,
                        actions: [
                          _MiniAction(
                            icon: Icons.copy_rounded,
                            tooltip: 'Copy result',
                            onPressed: () => _copy(state),
                          ),
                          _MiniAction(
                            icon: Icons.share_rounded,
                            tooltip: 'Share result',
                            onPressed: () => _share(state),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ValueRow extends StatelessWidget {
  const _ValueRow({
    required this.label,
    required this.unit,
    required this.onPickUnit,
    required this.value,
    required this.valueKey,
    this.caption,
    this.emphasize = false,
    this.dimValue = false,
    this.actions = const [],
  });

  final String label;
  final Unit unit;
  final VoidCallback onPickUnit;
  final String value;
  final Key valueKey;
  final String? caption;
  final bool emphasize;
  final bool dimValue;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subtle = Colors.white.withValues(alpha: 0.72);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: Row(
        children: [
          Flexible(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 28,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        label.toUpperCase(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: subtle,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      ...actions,
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: onPickUnit,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(12, 7, 6, 7),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            unit.name,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.expand_more_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (caption != null)
                  Text(
                    caption!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(color: subtle),
                  ),
                FittedBox(
                  key: valueKey,
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween(
                          begin: const Offset(0, 0.15),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    ),
                    child: Text(
                      value,
                      key: emphasize ? ValueKey(value) : null,
                      maxLines: 1,
                      textScaler: TextScaler.noScaling,
                      style: theme.textTheme.displaySmall?.copyWith(
                        color: dimValue ? subtle : Colors.white,
                        fontWeight: emphasize
                            ? FontWeight.w700
                            : FontWeight.w500,
                        fontSize: 32,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ),
                ),
                Text(
                  unit.symbol,
                  style: theme.textTheme.bodySmall?.copyWith(color: subtle),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniAction extends StatelessWidget {
  const _MiniAction({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      iconSize: 17,
      constraints: const BoxConstraints(minWidth: 32, minHeight: 28),
      padding: EdgeInsets.zero,
      color: Colors.white.withValues(alpha: 0.85),
      onPressed: onPressed,
      icon: Icon(icon),
    );
  }
}

class _SwapButton extends StatelessWidget {
  const _SwapButton({required this.turns, required this.onPressed});

  final double turns;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 4,
      shadowColor: Brand.deep.withValues(alpha: 0.5),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: Tooltip(
          message: 'Swap units',
          child: SizedBox(
            width: 44,
            height: 44,
            child: AnimatedRotation(
              turns: turns,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutBack,
              child: const Icon(Icons.swap_vert_rounded, color: Brand.main),
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryBar extends StatelessWidget {
  const _CategoryBar();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: 60,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = categories[index];
          final selected = category == state.category;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: selected
                  ? scheme.primary
                  : (isDark ? const Color(0xFF1C1A28) : Colors.white),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: selected
                    ? scheme.primary
                    : (isDark
                          ? const Color(0xFF2A2740)
                          : const Color(0xFFE6E4F8)),
              ),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () {
                state.tap();
                state.selectCategory(category);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    Icon(
                      category.icon,
                      size: 18,
                      color: selected ? scheme.onPrimary : scheme.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      category.name,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: selected ? scheme.onPrimary : scheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _AllUnitsList extends StatelessWidget {
  const _AllUnitsList();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final units = state.category.units.where((u) => u != state.from).toList();
    return ListView.builder(
      key: const PageStorageKey('all-units'),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      itemCount: units.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
            child: Text(
              '${state.format(state.value)} ${state.from.symbol} equals',
              style: theme.textTheme.titleSmall?.copyWith(
                color: scheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          );
        }
        final unit = units[index - 1];
        final selected = unit == state.to;
        final first = index == 1;
        final last = index == units.length;
        return Material(
          color: selected
              ? (isDark ? const Color(0xFF2A2560) : Brand.mist)
              : theme.cardTheme.color,
          borderRadius: BorderRadius.vertical(
            top: first ? const Radius.circular(18) : Radius.zero,
            bottom: last ? const Radius.circular(18) : Radius.zero,
          ),
          child: InkWell(
            borderRadius: BorderRadius.vertical(
              top: first ? const Radius.circular(18) : Radius.zero,
              bottom: last ? const Radius.circular(18) : Radius.zero,
            ),
            onTap: () {
              state.tap();
              state.setTo(unit);
            },
            onLongPress: () {
              Clipboard.setData(
                ClipboardData(text: '${state.resultFor(unit)} ${unit.symbol}'),
              );
              _toast(context, '${unit.name} copied');
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                border: last
                    ? null
                    : Border(
                        bottom: BorderSide(
                          color: isDark
                              ? const Color(0xFF2A2740)
                              : const Color(0xFFEFEEFA),
                        ),
                      ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      unit.name,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: selected ? FontWeight.w600 : null,
                      ),
                    ),
                  ),
                  Flexible(
                    child: Text(
                      state.resultFor(unit),
                      textAlign: TextAlign.right,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    constraints: const BoxConstraints(minWidth: 44),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? scheme.primary
                          : (isDark ? const Color(0xFF2A2740) : Brand.mist),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      unit.symbol,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: selected ? scheme.onPrimary : scheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _KeypadPanel extends StatelessWidget {
  const _KeypadPanel();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Keypad(
      onKey: (key) {
        state.tap();
        state.press(key);
      },
      onEquals: () {
        state.tap();
        state.collapseInput();
      },
      isOpen: state.keypadOpen,
      onToggle: () {
        state.tap();
        state.toggleKeypad();
      },
    );
  }
}
