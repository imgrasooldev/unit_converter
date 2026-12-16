import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'units.dart';

const appVersion = '1.0.0';

void main() => runApp(const UnitConverterApp());

class UnitConverterApp extends StatelessWidget {
  const UnitConverterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Unit Converter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.teal),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.dark,
      ),
      home: const ConverterScreen(),
    );
  }
}

class ConverterScreen extends StatefulWidget {
  const ConverterScreen({super.key});

  @override
  State<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen> {
  int _categoryIndex = 0;
  late Unit _from;
  late Unit _to;
  final _input = TextEditingController(text: '1');

  Category get _category => categories[_categoryIndex];

  double? get _value =>
      double.tryParse(_input.text.trim().replaceAll(',', '.'));

  @override
  void initState() {
    super.initState();
    _resetUnits();
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _resetUnits() {
    _from = _category.units[_category.defaultFrom];
    _to = _category.units[_category.defaultTo];
  }

  String _resultFor(Unit to) {
    final value = _value;
    return value == null ? '—' : formatNumber(convert(value, _from, to));
  }

  void _copyResult() {
    final result = _resultFor(_to);
    if (result == '—') {
      return;
    }
    Clipboard.setData(ClipboardData(text: '$result ${_to.symbol}'));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Result copied')));
  }

  void _showAbout() {
    showAboutDialog(
      context: context,
      applicationName: 'Unit Converter',
      applicationVersion: appVersion,
      applicationIcon: const Icon(Icons.swap_horiz, size: 40),
      children: const [
        Text(
          'Convert length, weight, temperature, area, volume, speed, '
          'time, data, pressure and energy.\n\n'
          'Works fully offline. This app does not collect, store or share '
          'any personal data.',
        ),
      ],
    );
  }

  Widget _unitPicker(String label, Unit value, ValueChanged<Unit> onChanged) {
    return DropdownButtonFormField<Unit>(
      key: ValueKey('$label-$_categoryIndex-${value.name}'),
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      items: [
        for (final unit in _category.units)
          DropdownMenuItem(
            value: unit,
            child: Text('${unit.name} (${unit.symbol})'),
          ),
      ],
      onChanged: (unit) => setState(() => onChanged(unit!)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Unit Converter'),
        actions: [
          IconButton(
            tooltip: 'About',
            icon: const Icon(Icons.info_outline),
            onPressed: _showAbout,
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < categories.length; i++)
                  ChoiceChip(
                    avatar: Icon(categories[i].icon, size: 18),
                    label: Text(categories[i].name),
                    showCheckmark: false,
                    selected: i == _categoryIndex,
                    onSelected: (_) => setState(() {
                      _categoryIndex = i;
                      _resetUnits();
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            TextField(
              key: const ValueKey('value-input'),
              controller: _input,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,\-]')),
              ],
              style: theme.textTheme.headlineSmall,
              decoration: InputDecoration(
                labelText: 'Value',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  tooltip: 'Clear',
                  icon: const Icon(Icons.clear),
                  onPressed: () => setState(_input.clear),
                ),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            _unitPicker('From', _from, (unit) => _from = unit),
            Center(
              child: IconButton(
                tooltip: 'Swap units',
                icon: const Icon(Icons.swap_vert),
                onPressed: () => setState(() {
                  final previous = _from;
                  _from = _to;
                  _to = previous;
                }),
              ),
            ),
            _unitPicker('To', _to, (unit) => _to = unit),
            const SizedBox(height: 24),
            Card(
              color: colors.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 8, 20),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Text(
                          'Result',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: colors.onPrimaryContainer,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          tooltip: 'Copy result',
                          icon: const Icon(Icons.copy),
                          color: colors.onPrimaryContainer,
                          onPressed: _copyResult,
                        ),
                      ],
                    ),
                    SelectableText(
                      _resultFor(_to),
                      key: const ValueKey('result'),
                      style: theme.textTheme.displaySmall?.copyWith(
                        color: colors.onPrimaryContainer,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _to.name,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: colors.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'All ${_category.name} units',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  for (final unit in _category.units)
                    ListTile(
                      dense: true,
                      title: Text(unit.name),
                      trailing: Text(
                        '${_resultFor(unit)} ${unit.symbol}',
                        style: theme.textTheme.bodyLarge,
                      ),
                      onTap: () => setState(() => _to = unit),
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
