import 'dart:convert';
import 'dart:io';

/// Downloads a JSON object from [uri].
typedef JsonFetcher = Future<Map<String, dynamic>> Function(Uri uri);

/// Fetches public JSON over HTTPS. Nothing about the user is sent.
Future<Map<String, dynamic>> fetchJson(Uri uri) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
  try {
    final request = await client.getUrl(uri);
    final response = await request.close().timeout(const Duration(seconds: 15));
    final body = await response.transform(utf8.decoder).join();
    if (response.statusCode != 200) {
      throw HttpException('HTTP ${response.statusCode}', uri: uri);
    }
    return jsonDecode(body) as Map<String, dynamic>;
  } finally {
    client.close();
  }
}

/// A short "5 min ago" style label for [time].
String timeAgo(DateTime time, {DateTime? now}) {
  final minutes = (now ?? DateTime.now()).difference(time).inMinutes;
  if (minutes < 1) {
    return 'just now';
  }
  if (minutes < 60) {
    return '$minutes min ago';
  }
  if (minutes < 1440) {
    return '${minutes ~/ 60} h ago';
  }
  return '${minutes ~/ 1440} d ago';
}
