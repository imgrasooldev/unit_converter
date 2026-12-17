import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../theme.dart';
import '../tools.dart';
import '../widgets/tool_widgets.dart';

class _Tool {
  const _Tool(this.name, this.description, this.icon, this.builder);

  final String name;
  final String description;
  final IconData icon;
  final WidgetBuilder builder;
}

final _pakistanTools = <_Tool>[
  _Tool(
    'Gold price',
    'Tola, karat and today\'s rate',
    Icons.diamond_rounded,
    (_) => const GoldTool(),
  ),
  _Tool(
    'Land area',
    'Feet to marla and kanal',
    Icons.landscape_rounded,
    (_) => const LandTool(),
  ),
  _Tool(
    'Zakat',
    '2.5% on savings',
    Icons.volunteer_activism_rounded,
    (_) => const ZakatTool(),
  ),
  _Tool(
    'Fuel cost',
    'Petrol for a trip',
    Icons.local_gas_station_rounded,
    (_) => const FuelTool(),
  ),
  _Tool(
    'Loan installment',
    'Monthly qist (EMI)',
    Icons.account_balance_rounded,
    (_) => const LoanTool(),
  ),
];

final _everydayTools = <_Tool>[
  _Tool(
    'Percentage',
    'X% of Y, share, change',
    Icons.percent_rounded,
    (_) => const PercentageTool(),
  ),
  _Tool(
    'Discount',
    'Sale price and savings',
    Icons.local_offer_rounded,
    (_) => const DiscountTool(),
  ),
  _Tool(
    'Bill split',
    'Tip and share per person',
    Icons.groups_rounded,
    (_) => const BillSplitTool(),
  ),
  _Tool(
    'Age',
    'Exact age, next birthday',
    Icons.cake_rounded,
    (_) => const AgeTool(),
  ),
  _Tool(
    'Date difference',
    'Days between two dates',
    Icons.date_range_rounded,
    (_) => const DateDifferenceTool(),
  ),
  _Tool(
    'Number base',
    'Decimal, binary, hex',
    Icons.code_rounded,
    (_) => const NumberBaseTool(),
  ),
];

/// How many tools the app has, for the About card.
int get toolCount => _pakistanTools.length + _everydayTools.length;

class ToolsScreen extends StatelessWidget {
  const ToolsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget title(String text) => SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
      sliver: SliverToBoxAdapter(
        child: Text(
          text.toUpperCase(),
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.primary,
            letterSpacing: 1.2,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
    Widget grid(List<_Tool> tools) => SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      sliver: SliverGrid.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          mainAxisExtent: 150,
        ),
        itemCount: tools.length,
        itemBuilder: (context, index) => _ToolCard(tool: tools[index]),
      ),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Tools')),
      body: CustomScrollView(
        slivers: [
          title('Pakistan'),
          grid(_pakistanTools),
          title('Everyday'),
          grid(_everydayTools),
        ],
      ),
    );
  }
}

class _ToolCard extends StatelessWidget {
  const _ToolCard({required this.tool});

  final _Tool tool;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          AppScope.read(context).tap();
          Navigator.of(context)
              .push(MaterialPageRoute<void>(builder: tool.builder));
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  gradient: Brand.header(theme.brightness),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(tool.icon, color: Colors.white),
              ),
              const Spacer(),
              Text(
                tool.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                tool.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: isDark
                      ? Brand.pale
                      : theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Base for tools whose inputs are text fields.
abstract class _FieldsState<T extends StatefulWidget> extends State<T> {
  final Map<String, TextEditingController> _fields = {};

  /// Starting text for each field, so the tool shows an example answer.
  Map<String, String> get initialValues;

  TextEditingController field(String name) => _fields.putIfAbsent(
    name,
    () => TextEditingController(text: initialValues[name] ?? ''),
  );

  double? number(String name) => readNumber(field(name));

  String show(double? value) => AppScope.of(context).format(value);

  void refresh() => setState(() {});

  @override
  void dispose() {
    for (final controller in _fields.values) {
      controller.dispose();
    }
    super.dispose();
  }
}

class PercentageTool extends StatefulWidget {
  const PercentageTool({super.key});

  @override
  State<PercentageTool> createState() => _PercentageToolState();
}

class _PercentageToolState extends _FieldsState<PercentageTool> {
  @override
  Map<String, String> get initialValues => {'a': '15', 'b': '2000'};

  int _mode = 0;

  @override
  Widget build(BuildContext context) {
    final a = number('a');
    final b = number('b');
    String headline = '—';
    String caption;
    String labelA;
    String labelB;
    switch (_mode) {
      case 0:
        labelA = 'Percent';
        labelB = 'Of amount';
        caption = 'Result';
        if (a != null && b != null) {
          headline = show(percentOf(a, b));
        }
      case 1:
        labelA = 'Part';
        labelB = 'Whole';
        caption = 'Share';
        if (a != null && b != null && b != 0) {
          headline = '${show(percentShare(a, b))}%';
        }
      default:
        labelA = 'From';
        labelB = 'To';
        caption = 'Change';
        if (a != null && b != null && a != 0) {
          final change = percentChange(a, b);
          headline = '${change > 0 ? '+' : ''}${show(change)}%';
        }
    }
    return ToolPage(
      title: 'Percentage',
      icon: Icons.percent_rounded,
      children: [
        SegmentedButton<int>(
          segments: const [
            ButtonSegment(value: 0, label: Text('X% of Y')),
            ButtonSegment(value: 1, label: Text('X is ?% of Y')),
            ButtonSegment(value: 2, label: Text('% change')),
          ],
          selected: {_mode},
          showSelectedIcon: false,
          onSelectionChanged: (value) => setState(() => _mode = value.first),
        ),
        const SizedBox(height: 16),
        NumberField(
          label: labelA,
          controller: field('a'),
          onChanged: refresh,
          suffix: _mode == 0 ? '%' : null,
        ),
        NumberField(label: labelB, controller: field('b'), onChanged: refresh),
        ResultPanel(caption: caption, headline: headline),
      ],
    );
  }
}

class DiscountTool extends StatefulWidget {
  const DiscountTool({super.key});

  @override
  State<DiscountTool> createState() => _DiscountToolState();
}

class _DiscountToolState extends _FieldsState<DiscountTool> {
  @override
  Map<String, String> get initialValues => {'price': '2500', 'percent': '20'};

  @override
  Widget build(BuildContext context) {
    final price = number('price');
    final percent = number('percent');
    final result = price != null && percent != null
        ? applyDiscount(price, percent)
        : null;
    return ToolPage(
      title: 'Discount',
      icon: Icons.local_offer_rounded,
      children: [
        NumberField(
          label: 'Original price',
          controller: field('price'),
          onChanged: refresh,
          icon: Icons.sell_rounded,
        ),
        NumberField(
          label: 'Discount',
          controller: field('percent'),
          onChanged: refresh,
          suffix: '%',
        ),
        ResultPanel(
          caption: 'You pay',
          headline: show(result?.finalPrice),
          badge: percent == null ? null : '${show(percent)}% off',
          lines: [('You save', show(result?.saved))],
        ),
      ],
    );
  }
}

class BillSplitTool extends StatefulWidget {
  const BillSplitTool({super.key});

  @override
  State<BillSplitTool> createState() => _BillSplitToolState();
}

class _BillSplitToolState extends _FieldsState<BillSplitTool> {
  @override
  Map<String, String> get initialValues => {'amount': '4800'};

  int _people = 2;
  double _tip = 10;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final amount = number('amount');
    final result = amount == null ? null : splitBill(amount, _tip, _people);
    return ToolPage(
      title: 'Bill split',
      icon: Icons.groups_rounded,
      children: [
        NumberField(
          label: 'Bill amount',
          controller: field('amount'),
          onChanged: refresh,
          icon: Icons.receipt_long_rounded,
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('Tip', style: theme.textTheme.titleSmall),
                    const Spacer(),
                    Text(
                      '${_tip.round()}%',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: _tip,
                  max: 30,
                  divisions: 30,
                  onChanged: (value) => setState(() => _tip = value),
                ),
                Row(
                  children: [
                    Text('People', style: theme.textTheme.titleSmall),
                    const Spacer(),
                    IconButton.filledTonal(
                      tooltip: 'Fewer people',
                      onPressed: _people > 1
                          ? () => setState(() => _people--)
                          : null,
                      icon: const Icon(Icons.remove_rounded),
                    ),
                    SizedBox(
                      width: 44,
                      child: Text(
                        '$_people',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton.filledTonal(
                      tooltip: 'More people',
                      onPressed: () => setState(() => _people++),
                      icon: const Icon(Icons.add_rounded),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 4),
        ResultPanel(
          caption: 'Each person pays',
          headline: show(result?.perPerson),
          lines: [
            ('Tip', show(result?.tip)),
            ('Total with tip', show(result?.total)),
          ],
        ),
      ],
    );
  }
}

class AgeTool extends StatefulWidget {
  const AgeTool({super.key});

  @override
  State<AgeTool> createState() => _AgeToolState();
}

class _AgeToolState extends State<AgeTool> {
  DateTime _birth = DateTime(2000, 1, 1);
  DateTime _today = DateUtils.dateOnly(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final valid = !_birth.isAfter(_today);
    final span = valid ? calendarSpan(_birth, _today) : null;
    final totalDays = daysBetween(_birth, _today);
    return ToolPage(
      title: 'Age',
      icon: Icons.cake_rounded,
      children: [
        DateField(
          label: 'Date of birth',
          date: _birth,
          onChanged: (date) => setState(() => _birth = date),
        ),
        DateField(
          label: 'Age on',
          date: _today,
          onChanged: (date) => setState(() => _today = date),
        ),
        ResultPanel(
          caption: 'Age',
          headline: span == null ? '—' : '${span.years} years',
          lines: span == null
              ? const []
              : [
                  ('Exact', '${span.years}y ${span.months}m ${span.days}d'),
                  ('Total days', '$totalDays'),
                  ('Total weeks', '${totalDays ~/ 7}'),
                  (
                    'Next birthday',
                    '${daysToNextBirthday(_birth, _today)} days',
                  ),
                ],
        ),
      ],
    );
  }
}

class DateDifferenceTool extends StatefulWidget {
  const DateDifferenceTool({super.key});

  @override
  State<DateDifferenceTool> createState() => _DateDifferenceToolState();
}

class _DateDifferenceToolState extends State<DateDifferenceTool> {
  DateTime _start = DateUtils.dateOnly(DateTime.now());
  DateTime _end = DateUtils.dateOnly(DateTime.now())
      .add(const Duration(days: 30));

  @override
  Widget build(BuildContext context) {
    final forward = !_end.isBefore(_start);
    final first = forward ? _start : _end;
    final last = forward ? _end : _start;
    final days = daysBetween(first, last);
    final span = calendarSpan(first, last);
    return ToolPage(
      title: 'Date difference',
      icon: Icons.date_range_rounded,
      children: [
        DateField(
          label: 'From',
          date: _start,
          onChanged: (date) => setState(() => _start = date),
        ),
        DateField(
          label: 'To',
          date: _end,
          onChanged: (date) => setState(() => _end = date),
        ),
        ResultPanel(
          caption: 'Difference',
          headline: '$days days',
          lines: [
            (
              'Years, months, days',
              '${span.years}y ${span.months}m ${span.days}d',
            ),
            ('Weeks', '${days ~/ 7} weeks ${days % 7} days'),
            ('Hours', '${days * 24}'),
          ],
        ),
      ],
    );
  }
}

class NumberBaseTool extends StatefulWidget {
  const NumberBaseTool({super.key});

  @override
  State<NumberBaseTool> createState() => _NumberBaseToolState();
}

class _NumberBaseToolState extends State<NumberBaseTool> {
  final _controller = TextEditingController(text: '255');
  String _base = 'Decimal';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final results = convertNumberBase(_controller.text, numberBases[_base]!);
    return ToolPage(
      title: 'Number base',
      icon: Icons.code_rounded,
      children: [
        SegmentedButton<String>(
          segments: [
            for (final name in numberBases.keys)
              ButtonSegment(value: name, label: Text(name)),
          ],
          selected: {_base},
          showSelectedIcon: false,
          onSelectionChanged: (value) => setState(() => _base = value.first),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _controller,
          textCapitalization: TextCapitalization.characters,
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w600),
          decoration: InputDecoration(labelText: '$_base number'),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        ResultPanel(
          caption: results == null ? 'Not a valid $_base number' : 'Hex',
          headline: results?['Hex'] ?? '—',
          lines: results == null
              ? const []
              : [
                  for (final name in ['Decimal', 'Binary', 'Octal'])
                    (name, results[name]!),
                ],
        ),
      ],
    );
  }
}

class GoldTool extends StatefulWidget {
  const GoldTool({super.key});

  @override
  State<GoldTool> createState() => _GoldToolState();
}

class _GoldToolState extends _FieldsState<GoldTool> {
  int _karat = 22;
  bool _inGrams = false;

  @override
  Map<String, String> get initialValues => {'weight': '1', 'rate': ''};

  @override
  Widget build(BuildContext context) {
    final weight = number('weight');
    final rate = number('rate');
    final tola = weight == null
        ? null
        : (_inGrams ? weight / gramsPerTola : weight);
    final price = tola != null && rate != null
        ? goldPrice(tola, _karat, rate)
        : null;
    return ToolPage(
      title: 'Gold price',
      icon: Icons.diamond_rounded,
      children: [
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: false, label: Text('Tola')),
            ButtonSegment(value: true, label: Text('Gram')),
          ],
          selected: {_inGrams},
          showSelectedIcon: false,
          onSelectionChanged: (value) => setState(() => _inGrams = value.first),
        ),
        const SizedBox(height: 16),
        NumberField(
          label: 'Weight',
          controller: field('weight'),
          onChanged: refresh,
          suffix: _inGrams ? 'g' : 'tola',
        ),
        NumberField(
          label: 'Today\'s 24K rate per tola',
          controller: field('rate'),
          onChanged: refresh,
          icon: Icons.sell_rounded,
        ),
        Wrap(
          spacing: 8,
          children: [
            for (final karat in goldKarats)
              ChoiceChip(
                label: Text('${karat}K'),
                selected: karat == _karat,
                onSelected: (_) => setState(() => _karat = karat),
              ),
          ],
        ),
        const SizedBox(height: 8),
        ResultPanel(
          caption: 'Gold value',
          headline: price == null ? 'Enter the rate' : show(price),
          badge: '${_karat}K',
          lines: [
            if (tola != null) ('Weight in tola', show(tola)),
            if (tola != null) ('Weight in grams', show(tola * gramsPerTola)),
            if (tola != null)
              ('Masha / ratti', '${show(tola * 12)} / ${show(tola * 96)}'),
          ],
        ),
      ],
    );
  }
}

class LandTool extends StatefulWidget {
  const LandTool({super.key});

  @override
  State<LandTool> createState() => _LandToolState();
}

class _LandToolState extends _FieldsState<LandTool> {
  @override
  Map<String, String> get initialValues => {'length': '50', 'width': '30'};

  @override
  Widget build(BuildContext context) {
    final length = number('length');
    final width = number('width');
    final area = length != null && width != null
        ? landArea(length, width)
        : null;
    return ToolPage(
      title: 'Land area',
      icon: Icons.landscape_rounded,
      children: [
        NumberField(
          label: 'Length',
          controller: field('length'),
          onChanged: refresh,
          suffix: 'ft',
        ),
        NumberField(
          label: 'Width',
          controller: field('width'),
          onChanged: refresh,
          suffix: 'ft',
        ),
        ResultPanel(
          caption: 'Area',
          headline: area == null ? '—' : '${show(area.marla)} marla',
          badge: '272.25 ft² marla',
          lines: area == null
              ? const []
              : [
                  ('Square feet', show(area.squareFeet)),
                  ('Square yards (gaz)', show(area.squareYards)),
                  ('Kanal', show(area.kanal)),
                  ('Marla (225 ft²)', show(area.marla225)),
                ],
        ),
      ],
    );
  }
}

class ZakatTool extends StatefulWidget {
  const ZakatTool({super.key});

  @override
  State<ZakatTool> createState() => _ZakatToolState();
}

class _ZakatToolState extends _FieldsState<ZakatTool> {
  static const _assetFields = {
    'cash': 'Cash and bank balance',
    'gold': 'Value of gold',
    'silver': 'Value of silver',
    'business': 'Business stock',
    'receivable': 'Money others owe you',
  };

  @override
  Map<String, String> get initialValues => {'cash': '500000'};

  @override
  Widget build(BuildContext context) {
    final assets = _assetFields.keys.fold<double>(
      0,
      (sum, name) => sum + (number(name) ?? 0),
    );
    final debts = number('debts') ?? 0;
    final result = zakatDue(
      assets,
      debts,
      silverRatePerTola: number('silverRate'),
    );
    return ToolPage(
      title: 'Zakat',
      icon: Icons.volunteer_activism_rounded,
      children: [
        for (final entry in _assetFields.entries)
          NumberField(
            label: entry.value,
            controller: field(entry.key),
            onChanged: refresh,
          ),
        NumberField(
          label: 'Debts due now',
          controller: field('debts'),
          onChanged: refresh,
          icon: Icons.remove_circle_outline_rounded,
        ),
        NumberField(
          label: 'Silver rate per tola (optional, for nisab)',
          controller: field('silverRate'),
          onChanged: refresh,
        ),
        ResultPanel(
          caption: 'Zakat to pay',
          headline: show(result.zakat),
          badge: result.due ? '2.5%' : 'Below nisab',
          lines: [
            ('Total assets', show(assets)),
            ('Net after debts', show(result.net)),
            if (result.nisab != null)
              ('Nisab (52.5 tola silver)', show(result.nisab)),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          'A general guide only. For your own case, please ask a scholar.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class FuelTool extends StatefulWidget {
  const FuelTool({super.key});

  @override
  State<FuelTool> createState() => _FuelToolState();
}

class _FuelToolState extends _FieldsState<FuelTool> {
  bool _roundTrip = false;

  @override
  Map<String, String> get initialValues => {
    'distance': '380',
    'average': '14',
    'price': '',
  };

  @override
  Widget build(BuildContext context) {
    final distance = number('distance');
    final average = number('average');
    final price = number('price');
    final result = distance != null && average != null && average > 0
        ? fuelCost(distance, average, price ?? 0, roundTrip: _roundTrip)
        : null;
    return ToolPage(
      title: 'Fuel cost',
      icon: Icons.local_gas_station_rounded,
      children: [
        NumberField(
          label: 'Distance',
          controller: field('distance'),
          onChanged: refresh,
          suffix: 'km',
        ),
        NumberField(
          label: 'Car average',
          controller: field('average'),
          onChanged: refresh,
          suffix: 'km/L',
        ),
        NumberField(
          label: 'Petrol price per liter',
          controller: field('price'),
          onChanged: refresh,
        ),
        SwitchListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 4),
          title: const Text('Round trip (go and come back)'),
          value: _roundTrip,
          onChanged: (value) => setState(() => _roundTrip = value),
        ),
        ResultPanel(
          caption: 'Trip cost',
          headline: result == null || price == null
              ? 'Enter the price'
              : show(result.cost),
          lines: [
            if (result != null) ('Fuel needed', '${show(result.liters)} L'),
            if (distance != null)
              ('Distance', '${show(distance * (_roundTrip ? 2 : 1))} km'),
          ],
        ),
      ],
    );
  }
}

class LoanTool extends StatefulWidget {
  const LoanTool({super.key});

  @override
  State<LoanTool> createState() => _LoanToolState();
}

class _LoanToolState extends _FieldsState<LoanTool> {
  @override
  Map<String, String> get initialValues => {
    'amount': '1000000',
    'rate': '18',
    'months': '36',
  };

  @override
  Widget build(BuildContext context) {
    final amount = number('amount');
    final rate = number('rate');
    final months = number('months')?.round();
    final result =
        amount != null && rate != null && months != null && months > 0
        ? loanInstallment(amount, rate, months)
        : null;
    return ToolPage(
      title: 'Loan installment',
      icon: Icons.account_balance_rounded,
      children: [
        NumberField(
          label: 'Amount',
          controller: field('amount'),
          onChanged: refresh,
        ),
        NumberField(
          label: 'Yearly rate',
          controller: field('rate'),
          onChanged: refresh,
          suffix: '%',
        ),
        NumberField(
          label: 'Months',
          controller: field('months'),
          onChanged: refresh,
        ),
        ResultPanel(
          caption: 'Monthly installment',
          headline: show(result?.installment),
          lines: [
            ('Total you pay', show(result?.total)),
            ('Total markup', show(result?.interest)),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          'An estimate only. Banks may charge fees or calculate differently.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
