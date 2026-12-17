import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unit_converter/app_state.dart';
import 'package:unit_converter/main.dart';
import 'package:unit_converter/net.dart';
import 'package:unit_converter/update.dart';

import 'fake_network.dart';

/// Serves [update] as the update file and the usual fakes for everything else.
JsonFetcher fetcherWith(Map<String, dynamic> update) =>
    (uri) async => uri.host == updateConfigUri.host ? update : fakeFetcher(uri);

Future<UpdateChecker> checker(
  Map<String, dynamic> update, {
  int build = 4,
}) async {
  SharedPreferences.setMockInitialValues({});
  return UpdateChecker(
    await SharedPreferences.getInstance(),
    fetcherWith(update),
    build: build,
  );
}

Future<void> pumpAppWith(
  WidgetTester tester,
  Map<String, dynamic> update,
) async {
  SharedPreferences.setMockInitialValues({});
  final state = AppState(
    await SharedPreferences.getInstance(),
    fetcher: fetcherWith(update),
  );
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(UnitConverterApp(state: state));
  await tester.pumpAndSettle();
}

void main() {
  test('app version matches pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('version: $appVersion+$appBuild\n'));
  });

  test('update file in store/ is valid', () {
    final json = File('store/app-update.json').readAsStringSync();
    expect(json, contains('"latest_build"'));
    expect(json, contains('"minimum_build"'));
  });

  group('updateNeedFor', () {
    const info = UpdateInfo(
      latestBuild: 6,
      latestVersion: '1.5.0',
      minimumBuild: 4,
      message: '',
    );

    test('below the minimum must update', () {
      expect(updateNeedFor(info, 3), UpdateNeed.required);
    });

    test('between minimum and latest may update', () {
      expect(updateNeedFor(info, 4), UpdateNeed.optional);
    });

    test('latest needs nothing', () {
      expect(updateNeedFor(info, 6), UpdateNeed.none);
      expect(updateNeedFor(info, 7), UpdateNeed.none);
    });
  });

  group('UpdateChecker', () {
    test('skipped optional update is not shown again', () async {
      final updates = await checker({
        'latest_build': 5,
        'latest_version': '1.4.0',
      });
      final now = DateTime(2026, 12, 17, 10);
      final info = await updates.check(now: now);
      expect(info?.latestVersion, '1.4.0');

      await updates.skip(info!);
      expect(
        await updates.check(now: now.add(const Duration(days: 1))),
        isNull,
      );
      expect(await updates.check(manual: true), isNotNull);
    });

    test('required update is shown even after skipping', () async {
      final updates = await checker({
        'latest_build': 5,
        'latest_version': '1.4.0',
        'minimum_build': 5,
      });
      final now = DateTime(2026, 12, 17, 10);
      await updates.skip((await updates.check(now: now))!);
      expect(
        await updates.check(now: now.add(const Duration(days: 1))),
        isNotNull,
      );
    });

    test('checks at most every few hours', () async {
      final updates = await checker({'latest_build': 5});
      final now = DateTime(2026, 12, 17, 10);
      expect(await updates.check(now: now), isNotNull);
      expect(
        await updates.check(now: now.add(const Duration(hours: 1))),
        isNull,
      );
    });

    test('no internet keeps the app working', () async {
      SharedPreferences.setMockInitialValues({});
      final updates = UpdateChecker(
        await SharedPreferences.getInstance(),
        failingFetcher,
      );
      expect(await updates.check(), isNull);
      expect(updates.lastCheckFailed, isTrue);
    });
  });

  testWidgets('optional update can be put off', (tester) async {
    await pumpAppWith(tester, {
      'latest_build': appBuild + 1,
      'latest_version': '9.0.0',
      'message': 'Faster tools.',
    });

    expect(find.text('Update available'), findsOneWidget);
    expect(find.text('Faster tools.'), findsOneWidget);
    await tester.tap(find.text('Later'));
    await tester.pumpAndSettle();
    expect(find.text('Update available'), findsNothing);
  });

  testWidgets('required update cannot be closed', (tester) async {
    await pumpAppWith(tester, {
      'latest_build': appBuild + 1,
      'latest_version': '9.0.0',
      'minimum_build': appBuild + 1,
    });

    expect(find.text('Update required'), findsOneWidget);
    expect(find.text('Later'), findsNothing);

    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    await navigator.maybePop();
    await tester.pumpAndSettle();
    expect(find.text('Update required'), findsOneWidget);
  });

  testWidgets('no dialog when the app is up to date', (tester) async {
    await pumpAppWith(tester, {
      'latest_build': appBuild,
      'latest_version': appVersion,
    });
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('Settings says when the app is up to date', (tester) async {
    await pumpAppWith(tester, {
      'latest_build': appBuild,
      'latest_version': appVersion,
    });
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Check for updates'), 200);
    await tester.tap(find.text('Check for updates'));
    await tester.pumpAndSettle();
    expect(find.textContaining('You have the latest version'), findsOneWidget);
  });
}
