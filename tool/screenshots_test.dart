// Renders Play Store phone screenshots into store/.
// Run: flutter test tool/screenshots_test.dart --update-goldens
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unit_converter/app_state.dart';
import 'package:unit_converter/main.dart';

import '../test/fake_network.dart';

Future<void> loadFont(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final path in paths) {
    final bytes = File(path).readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

void main() {
  final fonts =
      '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';

  setUpAll(() async {
    await loadFont('Roboto', [
      '$fonts/roboto-regular.ttf',
      '$fonts/roboto-medium.ttf',
      '$fonts/roboto-bold.ttf',
    ]);
    await loadFont('MaterialIcons', ['$fonts/materialicons-regular.otf']);
  });

  Future<void> shoot(
    WidgetTester tester,
    String name,
    Future<void> Function(AppState state) setup, {
    Brightness brightness = Brightness.light,
    Map<String, Object> saved = const {},
  }) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    tester.platformDispatcher.platformBrightnessTestValue = brightness;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues(saved);
    final state = AppState(
      await SharedPreferences.getInstance(),
      fetcher: fakeFetcher,
    );
    debugDisableShadows = false;
    await tester.pumpWidget(UnitConverterApp(state: state));
    await setup(state);
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../store/screenshot-$name.png'),
    );
    debugDisableShadows = true;
  }

  testWidgets('1 length', (tester) async {
    await shoot(tester, '1-length', (state) async {
      state.input = '5';
      state.setFrom(state.from);
    });
  });

  testWidgets('2 land', (tester) async {
    await shoot(tester, '2-land', (state) async {
      state.open(
        'Area',
        fromName: 'Kanal (20 marla)',
        toName: 'Square foot',
        withInput: '2+10÷20',
      );
    });
  });


  testWidgets('4 weather', (tester) async {
    await shoot(tester, '4-weather', (state) async {
      state.selectTab(HomeTab.weather);
      await state.weather.refresh();
    });
  });

  testWidgets('5 tools', (tester) async {
    await shoot(tester, '5-tools', (state) async {
      state.selectTab(HomeTab.tools);
    });
  });

  testWidgets('6 dark gold', (tester) async {
    await shoot(tester, '6-dark', brightness: Brightness.dark, (state) async {
      state.open('Weight', fromName: 'Tola', toName: 'Gram', withInput: '2.5');
    });
  });
}
