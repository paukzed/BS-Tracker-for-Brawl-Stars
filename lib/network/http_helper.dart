import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'throttled_client.dart';

/// Fetches a large JSON response in a background isolate to avoid blocking
/// the UI thread. Returns the decoded object (Map or List).
Future<dynamic> fetchLargeJson(String url, {Duration? timeout}) async {
  final uri = Uri.parse(url);
  final req = http.Request('GET', uri);
  final streamed = await fastClient.send(req);
  if (streamed.statusCode != 200) {
    throw Exception('HTTP ${streamed.statusCode}');
  }
  // Collect bytes from stream
  final chunks = <Uint8List>[];
  await for (final chunk in streamed.stream) {
    chunks.add(Uint8List.fromList(chunk));
  }
  final total = chunks.fold<int>(0, (s, c) => s + c.length);
  final bytes = Uint8List(total);
  var offset = 0;
  for (final c in chunks) {
    bytes.setRange(offset, offset + c.length, c);
    offset += c.length;
  }
  // Parse JSON in a separate isolate so the UI stays responsive
  final decoded = await compute(_decodeJson, bytes);
  return decoded;
}

dynamic _decodeJson(Uint8List bytes) {
  return jsonDecode(utf8.decode(bytes));
}

// Throttled client for official Brawl Stars API (api.brawlstars.com).
// 150 ms between requests keeps us well under the rate limit.
final http.Client throttledClient = ThrottledClient(
  minInterval: const Duration(milliseconds: 150),
  maxRetries: 3,
);

// Separate unthrottled client for Brawlify / CDN — no rate-limit issues there.
final http.Client fastClient = http.Client();

Future<http.Response> fastGet(
  Uri uri, {
  Map<String, String>? headers,
}) async {
  final req = http.Request('GET', uri);
  if (headers != null) req.headers.addAll(headers);
  final streamed = await fastClient.send(req);
  return http.Response.fromStream(streamed);
}

Future<http.Response> throttledGet(
  Uri uri, {
  Map<String, String>? headers,
}) async {
  final req = http.Request('GET', uri);
  if (headers != null) req.headers.addAll(headers);
  final streamed = await throttledClient.send(req);
  return http.Response.fromStream(streamed);
}

Future<http.Response> throttledPost(
  Uri uri, {
  Map<String, String>? headers,
  Object? body,
  Encoding? encoding,
}) async {
  final req = http.Request('POST', uri);
  if (headers != null) req.headers.addAll(headers);
  if (body != null) {
    if (body is String)
      req.body = body;
    else if (body is List<int>)
      req.bodyBytes = body;
    else if (body is Map)
      req.body = body.toString();
  }
  if (encoding != null) req.encoding = encoding;
  final streamed = await throttledClient.send(req);
  return http.Response.fromStream(streamed);
}

Future<http.Response> throttledPut(
  Uri uri, {
  Map<String, String>? headers,
  Object? body,
  Encoding? encoding,
}) async {
  final req = http.Request('PUT', uri);
  if (headers != null) req.headers.addAll(headers);
  if (body != null) {
    if (body is String)
      req.body = body;
    else if (body is List<int>)
      req.bodyBytes = body;
    else if (body is Map)
      req.body = body.toString();
  }
  if (encoding != null) req.encoding = encoding;
  final streamed = await throttledClient.send(req);
  return http.Response.fromStream(streamed);
}

Future<http.Response> throttledDelete(
  Uri uri, {
  Map<String, String>? headers,
}) async {
  final req = http.Request('DELETE', uri);
  if (headers != null) req.headers.addAll(headers);
  final streamed = await throttledClient.send(req);
  return http.Response.fromStream(streamed);
}
