import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unit_converter/app_state.dart';
import 'package:unit_converter/main.dart';

import 'fake_network.dart';

Future<AppState> pumpApp(
  WidgetTester tester, [
  Map<String, Object> saved = const {},
]) async {
  SharedPreferences.setMockInitialValues(saved);
  final state = AppState(
    await SharedPreferences.getInstance(),
    fetcher: fakeFetcher,
  );
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(UnitConverterApp(state: state));
  await tester.pumpAndSettle();
  return state;
}

String resultText(WidgetTester tester) => tester
    .widget<Text>(
      find.descendant(
        of: find.byKey(const ValueKey('result')),
        matching: find.byType(Text),
      ),
    )
    .data!;

Future<void> press(WidgetTester tester, String keys) async {
  for (final key in keys.split(' ')) {
    await tester.tap(find.byKey(ValueKey('key-$key')));
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows meters to feet by default', (tester) async {
    await pumpApp(tester);

    expect(resultText(tester), '3.280839895');
  });

  testWidgets('typing on the keypad updates the result', (tester) async {
    await pumpApp(tester);

    await press(tester, '0');

    expect(resultText(tester), '32.80839895');
  });

  testWidgets('a calculation is converted live', (tester) async {
    final state = await pumpApp(tester);

    await press(tester, 'C 2 + 3 × 4');

    expect(state.input, '2+3×4');
    expect(resultText(tester), '45.93175853');

    await press(tester, '=');
    expect(state.input, '14');
  });

  testWidgets('switching category resets to its default units', (tester) async {
    await pumpApp(tester);

    await tester.ensureVisible(find.text('Temperature'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Temperature'));
    await tester.pumpAndSettle();

    expect(resultText(tester), '33.8');
  });

  testWidgets('swap reverses the conversion', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byTooltip('Swap units'));
    await tester.pumpAndSettle();

    expect(resultText(tester), '0.3048');
  });

  testWidgets('clearing the value shows a dash', (tester) async {
    await pumpApp(tester);

    await press(tester, 'C');

    expect(resultText(tester), '—');
  });

  testWidgets('a unit pair can be saved as a favorite', (tester) async {
    final state = await pumpApp(tester);

    await tester.tap(find.byTooltip('Add to favorites'));
    await tester.pumpAndSettle();

    expect(state.favorites.single.to, 'Foot');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('favorites'), ['Length|Meter|Foot']);
  });

  testWidgets('finished conversions go to history and reopen', (tester) async {
    final state = await pumpApp(tester);

    await press(tester, '5');
    await tester.tap(find.text('Weight'));
    await tester.pumpAndSettle();

    expect(state.history.single.input, '15');

    await tester.tap(find.byTooltip('Favorites and history'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('History (1)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('15 m = 49.21259843 ft'));
    await tester.pumpAndSettle();

    expect(state.tabIndex, 0);
    expect(state.category.name, 'Length');
    expect(resultText(tester), '49.21259843');
  });

  testWidgets('the last conversion is restored on start', (tester) async {
    await pumpApp(tester, {
      'category': 'Area',
      'from': 'Kanal (20 marla)',
      'to': 'Marla (272.25 ft²)',
      'input': '2',
    });

    expect(resultText(tester), '40');
  });

  testWidgets('search opens a unit in its category', (tester) async {
    final state = await pumpApp(tester);

    await tester.tap(find.byTooltip('Search units'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'tola');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tola'));
    await tester.pumpAndSettle();

    expect(state.category.name, 'Weight');
    expect(state.from.name, 'Tola');
  });

  testWidgets('decimal places setting rounds results', (tester) async {
    final state = await pumpApp(tester);

    state.setDecimals(2);
    await tester.pumpAndSettle();

    expect(resultText(tester), '3.28');
  });

  testWidgets('percentage tool shows a live answer', (tester) async {
    final state = await pumpApp(tester);

    state.selectTab(HomeTab.tools);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Percentage'), 200);
    await tester.tap(find.text('Percentage'));
    await tester.pumpAndSettle();

    final headline = tester.widget<Text>(
      find.byKey(const ValueKey('tool-headline')),
    );
    expect(headline.data, '300');
  });

  testWidgets('a favorite shows on the converter strip', (tester) async {
    final state = await pumpApp(tester, {
      'favorites': ['Weight|Tola|Gram'],
    });

    await tester.tap(find.text('tola → g'));
    await tester.pumpAndSettle();

    expect(state.category.name, 'Weight');
    expect(state.to.name, 'Gram');
  });

  testWidgets('currency tab converts with downloaded rates', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Currency'));
    await tester.pumpAndSettle();

    final result = tester.widget<Text>(
      find.byKey(const ValueKey('currency-result')),
    );
    expect(result.data, '280');

    await tester.enterText(find.byKey(const ValueKey('currency-amount')), '10');
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('currency-result'))).data,
      '2,800',
    );
  });

  testWidgets('weather tab shows the forecast for the city', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Weather'));
    await tester.pumpAndSettle();

    expect(find.text('Lahore, Pakistan'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('weather-temp'))).data,
      '18°',
    );
    expect(find.text('Partly cloudy'), findsOneWidget);
  });

  testWidgets('offline currency explains the problem', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState(
      await SharedPreferences.getInstance(),
      fetcher: failingFetcher,
    );
    await tester.pumpWidget(UnitConverterApp(state: state));
    await tester.tap(find.text('Currency'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Couldn\'t load rates'), findsOneWidget);
  });
}
