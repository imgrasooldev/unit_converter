// Renders Play Store phone screenshots into store/.
// Run: flutter test tool/screenshots_test.dart --update-goldens
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:unit_converter/main.dart';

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
    Future<void> Function() setup, {
    Brightness brightness = Brightness.light,
  }) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    tester.platformDispatcher.platformBrightnessTestValue = brightness;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    debugDisableShadows = false;
    await tester.pumpWidget(const UnitConverterApp());
    await setup();
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../store/screenshot-$name.png'),
    );
    debugDisableShadows = true;
  }

  testWidgets('1 length', (tester) async {
    await shoot(tester, '1-length', () async {
      await tester.enterText(find.byKey(const ValueKey('value-input')), '5');
      FocusManager.instance.primaryFocus?.unfocus();
    });
  });

  testWidgets('2 temperature', (tester) async {
    await shoot(tester, '2-temperature', () async {
      await tester.tap(find.text('Temperature'));
      await tester.pump();
      await tester.enterText(find.byKey(const ValueKey('value-input')), '37');
      FocusManager.instance.primaryFocus?.unfocus();
    });
  });

  testWidgets('3 weight all units', (tester) async {
    await shoot(tester, '3-weight', () async {
      await tester.tap(find.text('Weight'));
      await tester.pump();
      await tester.enterText(find.byKey(const ValueKey('value-input')), '10');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump();
      await tester.drag(find.byType(ListView), const Offset(0, -500));
    });
  });

  testWidgets('4 dark area', (tester) async {
    await shoot(tester, '4-dark', brightness: Brightness.dark, () async {
      await tester.tap(find.text('Area'));
      await tester.pump();
      await tester.enterText(find.byKey(const ValueKey('value-input')), '2500');
      FocusManager.instance.primaryFocus?.unfocus();
    });
  });
}
