import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:unit_converter/main.dart';

String resultText(WidgetTester tester) =>
    tester.widget<SelectableText>(find.byKey(const ValueKey('result'))).data!;

void main() {
  testWidgets('shows meters to feet by default', (tester) async {
    await tester.pumpWidget(const UnitConverterApp());

    expect(resultText(tester), '3.280839895');
  });

  testWidgets('typing a value updates the result', (tester) async {
    await tester.pumpWidget(const UnitConverterApp());

    await tester.enterText(find.byKey(const ValueKey('value-input')), '10');
    await tester.pump();

    expect(resultText(tester), '32.80839895');
  });

  testWidgets('switching category resets to its default units', (tester) async {
    await tester.pumpWidget(const UnitConverterApp());

    await tester.tap(find.text('Temperature'));
    await tester.pump();

    expect(resultText(tester), '33.8');
  });

  testWidgets('swap reverses the conversion', (tester) async {
    await tester.pumpWidget(const UnitConverterApp());

    await tester.tap(find.byTooltip('Swap units'));
    await tester.pump();

    expect(resultText(tester), '0.3048');
  });

  testWidgets('clearing the value shows a dash', (tester) async {
    await tester.pumpWidget(const UnitConverterApp());

    await tester.tap(find.byTooltip('Clear'));
    await tester.pump();

    expect(resultText(tester), '—');
  });
}
