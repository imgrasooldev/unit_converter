import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'net.dart';

/// The version name shown in Settings. Keep it equal to pubspec.yaml.
const appVersion = '1.3.0';

/// The Play version code of this build. Keep it equal to the number after
/// the `+` in pubspec.yaml.
const appBuild = 4;

/// Published with the app's web pages on GitHub Pages. Edit
/// `store/app-update.json` and push to announce a new version.
final updateConfigUri = Uri.parse(
  'https://imgrasooldev.github.io/unit_converter/store/app-update.json',
);

/// What the update file says about the newest version.
class UpdateInfo {
  const UpdateInfo({
    required this.latestBuild,
    required this.latestVersion,
    required this.minimumBuild,
    required this.message,
  });

  /// Reads the update file. Missing fields mean "nothing to do".
  factory UpdateInfo.fromJson(Map<String, dynamic> json) => UpdateInfo(
    latestBuild: (json['latest_build'] as num?)?.toInt() ?? 0,
    latestVersion: json['latest_version'] as String? ?? '',
    minimumBuild: (json['minimum_build'] as num?)?.toInt() ?? 0,
    message: json['message'] as String? ?? '',
  );

  final int latestBuild;
  final String latestVersion;

  /// Builds below this must update before the app can be used.
  final int minimumBuild;

  /// Optional "what's new" text shown in the update box.
  final String message;
}

/// What the app should do for the installed [build].
enum UpdateNeed { none, optional, required }

/// Decides whether [build] must, may or need not update.
UpdateNeed updateNeedFor(UpdateInfo info, int build) {
  if (build < info.minimumBuild) {
    return UpdateNeed.required;
  }
  if (build < info.latestBuild) {
    return UpdateNeed.optional;
  }
  return UpdateNeed.none;
}

/// Checks the update file at most every few hours and remembers which
/// optional update the user chose to skip.
class UpdateChecker {
  UpdateChecker(this._prefs, this._fetch, {this.build = appBuild});

  static const checkEvery = Duration(hours: 6);
  static const _skippedKey = 'update.skipped';

  final SharedPreferences _prefs;
  final JsonFetcher _fetch;
  final int build;

  DateTime? _lastCheck;

  /// Whether the last check could not reach the update file.
  bool lastCheckFailed = false;

  /// The update to offer now, or null when there is none to show.
  ///
  /// A required update is always returned. An optional one is returned
  /// once per version unless [manual] is set (Settings → Check for updates).
  /// Failures (no internet) return null: the app keeps working.
  Future<UpdateInfo?> check({bool manual = false, DateTime? now}) async {
    final time = now ?? DateTime.now();
    if (!manual &&
        _lastCheck != null &&
        time.difference(_lastCheck!) < checkEvery) {
      return null;
    }
    _lastCheck = time;
    final UpdateInfo info;
    try {
      info = UpdateInfo.fromJson(await _fetch(updateConfigUri));
      lastCheckFailed = false;
    } on Object {
      lastCheckFailed = true;
      return null;
    }
    return switch (updateNeedFor(info, build)) {
      UpdateNeed.required => info,
      UpdateNeed.optional
          when manual || _prefs.getInt(_skippedKey) != info.latestBuild =>
        info,
      _ => null,
    };
  }

  /// Hides the optional update for [info]'s version until a newer one.
  Future<void> skip(UpdateInfo info) =>
      _prefs.setInt(_skippedKey, info.latestBuild);
}

const _channel = MethodChannel('unit_converter/share');

/// Opens this app's page in the Play Store. Returns false if it could not.
Future<bool> openStorePage() async {
  try {
    await _channel.invokeMethod<void>('openStore');
    return true;
  } on MissingPluginException {
    return false;
  } on PlatformException {
    return false;
  }
}
