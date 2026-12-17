import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../currency.dart';
import '../expression.dart';
import '../net.dart';
import '../share.dart';
import '../theme.dart';

/// Live exchange rates with an offline copy.
class CurrencyScreen extends StatefulWidget {
  const CurrencyScreen({super.key});

  @override
  State<CurrencyScreen> createState() => _CurrencyScreenState();
}

class _CurrencyScreenState extends State<CurrencyScreen> {
  late final TextEditingController _amount;
  double _swapTurns = 0;

  @override
  void initState() {
    super.initState();
    _amount = TextEditingController(
      text: AppScope.read(context).currency.amount,
    );
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _pick(CurrencyRates rates, {required bool isFrom}) async {
    final code = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => _CurrencyPicker(selected: isFrom ? rates.from : rates.to),
    );
    if (code != null) {
      isFrom ? rates.setFrom(code) : rates.setTo(code);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final rates = state.currency;
    return ListenableBuilder(
      listenable: rates,
      builder: (context, _) {
        final theme = Theme.of(context);
        final amount = evaluateExpression(_amount.text);
        final result = amount == null
            ? null
            : convertCurrency(amount, rates.from, rates.to, rates.rates);
        final from = currencyFor(rates.from);
        final to = currencyFor(rates.to);
        final perUnit = convertCurrency(1, rates.from, rates.to, rates.rates);
        final others = currencies
            .where((c) => c.code != rates.from && c.code != rates.to)
            .take(12)
            .toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Currency'),
            actions: [
              IconButton(
                tooltip: 'Refresh rates',
                onPressed: rates.loading
                    ? null
                    : () => rates.refresh(force: true),
                icon: rates.loading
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
            onRefresh: () => rates.refresh(force: true),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                Container(
                  decoration: BoxDecoration(
                    gradient: Brand.header(theme.brightness),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    children: [
                      _MoneyRow(
                        label: 'Amount',
                        currency: from,
                        onPick: () => _pick(rates, isFrom: true),
                        child: TextField(
                          key: const ValueKey('currency-amount'),
                          controller: _amount,
                          textAlign: TextAlign.right,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9.,+\-*/()%]'),
                            ),
                          ],
                          style: theme.textTheme.headlineMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                          cursorColor: Colors.white,
                          decoration: const InputDecoration(
                            filled: false,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                          onChanged: rates.setAmount,
                        ),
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
                                child: Material(
                                  color: Colors.white,
                                  shape: const CircleBorder(),
                                  elevation: 4,
                                  child: InkWell(
                                    customBorder: const CircleBorder(),
                                    onTap: () {
                                      state.tap();
                                      setState(() => _swapTurns += 0.5);
                                      rates.swap();
                                    },
                                    child: Tooltip(
                                      message: 'Swap currencies',
                                      child: SizedBox(
                                        width: 42,
                                        height: 42,
                                        child: AnimatedRotation(
                                          turns: _swapTurns,
                                          duration: const Duration(
                                            milliseconds: 300,
                                          ),
                                          child: const Icon(
                                            Icons.swap_vert_rounded,
                                            color: Brand.main,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      _MoneyRow(
                        label: 'Converted',
                        currency: to,
                        onPick: () => _pick(rates, isFrom: false),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Text(
                            result == null ? '—' : state.format(result),
                            key: const ValueKey('currency-result'),
                            style: theme.textTheme.headlineMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        perUnit == null
                            ? ' '
                            : '1 ${from.code} = ${state.format(perUnit)} ${to.code}',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (result != null) ...[
                      IconButton(
                        tooltip: 'Copy',
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.copy_rounded, size: 20),
                        onPressed: () {
                          Clipboard.setData(
                            ClipboardData(
                              text: '${state.format(result)} ${to.code}',
                            ),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Copied')),
                          );
                        },
                      ),
                      IconButton(
                        tooltip: 'Share',
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.share_rounded, size: 20),
                        onPressed: () => shareText(
                          '${_amount.text} ${from.code} = '
                          '${state.format(result)} ${to.code}',
                        ),
                      ),
                    ],
                  ],
                ),
                if (rates.error != null)
                  _Notice(message: rates.error!, onRetry: rates.refresh),
                const SizedBox(height: 8),
                if (amount != null && rates.rates.isNotEmpty)
                  Card(
                    child: Column(
                      children: [
                        for (final currency in others)
                          ListTile(
                            dense: true,
                            leading: Text(
                              currency.flag,
                              style: const TextStyle(fontSize: 24),
                            ),
                            title: Text(
                              currency.code,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(currency.name),
                            trailing: Text(
                              state.format(
                                convertCurrency(
                                  amount,
                                  rates.from,
                                  currency.code,
                                  rates.rates,
                                ),
                              ),
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            onTap: () => rates.setTo(currency.code),
                          ),
                      ],
                    ),
                  ),
                const SizedBox(height: 12),
                Text(
                  [
                    if (rates.updated != null)
                      'Rates updated ${timeAgo(rates.updated!)}',
                    'Rates by ExchangeRate-API (open.er-api.com). '
                        'For information only.',
                  ].join(' · '),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MoneyRow extends StatelessWidget {
  const _MoneyRow({
    required this.label,
    required this.currency,
    required this.onPick,
    required this.child,
  });

  final String label;
  final Currency currency;
  final VoidCallback onPick;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label.toUpperCase(),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.72),
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: onPick,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(10, 6, 6, 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(currency.flag, style: const TextStyle(fontSize: 20)),
                      const SizedBox(width: 6),
                      Text(
                        currency.code,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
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
          const SizedBox(width: 16),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function({bool force}) onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.fromLTRB(14, 4, 4, 4),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(
            Icons.wifi_off_rounded,
            color: scheme.onErrorContainer,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: scheme.onErrorContainer),
            ),
          ),
          TextButton(
            onPressed: () => onRetry(force: true),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

/// Shared with the weather screen for its own error banner.
Widget offlineNotice(String message, VoidCallback onRetry) => _Notice(
  message: message,
  onRetry: ({bool force = false}) async => onRetry(),
);

class _CurrencyPicker extends StatefulWidget {
  const _CurrencyPicker({required this.selected});

  final String selected;

  @override
  State<_CurrencyPicker> createState() => _CurrencyPickerState();
}

class _CurrencyPickerState extends State<_CurrencyPicker> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final query = _query.toLowerCase();
    final list = currencies
        .where(
          (c) =>
              c.code.toLowerCase().contains(query) ||
              c.name.toLowerCase().contains(query),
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
                hintText: 'Search currency',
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
                final currency = list[index];
                final selected = currency.code == widget.selected;
                return ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  selected: selected,
                  selectedTileColor: isDark
                      ? const Color(0xFF2A2560)
                      : Brand.mist,
                  leading: Text(
                    currency.flag,
                    style: const TextStyle(fontSize: 26),
                  ),
                  title: Text(
                    currency.code,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(currency.name),
                  trailing: selected
                      ? Icon(Icons.check_circle_rounded, color: scheme.primary)
                      : null,
                  onTap: () => Navigator.pop(context, currency.code),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
