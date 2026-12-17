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

final _tools = <_Tool>[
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
    'BMI',
    'Body mass index',
    Icons.monitor_weight_rounded,
    (_) => const BmiTool(),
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

class ToolsScreen extends StatelessWidget {
  const ToolsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: const Text('Tools')),
      body: GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          mainAxisExtent: 164,
        ),
        itemCount: _tools.length,
        itemBuilder: (context, index) {
          final tool = _tools[index];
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
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        gradient: Brand.header(theme.brightness),
                        borderRadius: BorderRadius.circular(16),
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
        },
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

class BmiTool extends StatefulWidget {
  const BmiTool({super.key});

  @override
  State<BmiTool> createState() => _BmiToolState();
}

class _BmiToolState extends _FieldsState<BmiTool> {
  @override
  Map<String, String> get initialValues => {'weight': '70', 'height': '170'};

  @override
  Widget build(BuildContext context) {
    final weight = number('weight');
    final height = number('height');
    final value = weight != null && height != null && height > 0
        ? bmi(weight, height)
        : null;
    return ToolPage(
      title: 'BMI',
      icon: Icons.monitor_weight_rounded,
      children: [
        NumberField(
          label: 'Weight',
          controller: field('weight'),
          onChanged: refresh,
          suffix: 'kg',
        ),
        NumberField(
          label: 'Height',
          controller: field('height'),
          onChanged: refresh,
          suffix: 'cm',
        ),
        ResultPanel(
          caption: 'Body mass index',
          headline: value == null ? '—' : value.toStringAsFixed(1),
          badge: value == null ? null : bmiCategory(value),
          lines: const [
            ('Underweight', 'below 18.5'),
            ('Normal', '18.5 – 24.9'),
            ('Overweight', '25 – 29.9'),
            ('Obese', '30 and above'),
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
