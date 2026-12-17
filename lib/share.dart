import 'package:flutter/services.dart';

const _channel = MethodChannel('unit_converter/share');

/// Opens Android's share sheet with [text].
///
/// Returns false when sharing is not available (for example in tests), so the
/// caller can fall back to copying.
Future<bool> shareText(String text) async {
  try {
    await _channel.invokeMethod<void>('shareText', text);
    return true;
  } on MissingPluginException {
    return false;
  } on PlatformException {
    return false;
  }
}
