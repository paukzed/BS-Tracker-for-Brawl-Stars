import 'dart:async';
import 'dart:collection';
import 'package:http/http.dart' as http;

/// A simple throttled HTTP client that spaces requests and applies
/// exponential backoff retries on failures (including 429/503).
class ThrottledClient extends http.BaseClient {
  final http.Client _inner;
  final Duration minInterval; // minimal time between requests
  final int maxRetries;

  DateTime _lastRequest = DateTime.fromMillisecondsSinceEpoch(0);
  final Queue<_QueuedRequest> _queue = Queue();
  bool _processing = false;

  ThrottledClient({
    http.Client? inner,
    this.minInterval = const Duration(seconds: 1),
    this.maxRetries = 2,
  }) : _inner = inner ?? http.Client();

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final completer = Completer<http.StreamedResponse>();
    _queue.add(_QueuedRequest(request, completer));
    _processQueue();
    return completer.future;
  }

  void _processQueue() {
    if (_processing) return;
    _processing = true;

    () async {
      while (_queue.isNotEmpty) {
        final now = DateTime.now();
        final elapsed = now.difference(_lastRequest);
        if (elapsed < minInterval) {
          await Future.delayed(minInterval - elapsed);
        }

        final item = _queue.removeFirst();
        _lastRequest = DateTime.now();
        // Await so the next queue item only starts after this one finishes
        // (including any retries). This is the key fix for request flooding.
        await _executeWithRetries(item.request, item.completer);
      }
      _processing = false;
    }();
  }

  Future<void> _executeWithRetries(
    http.BaseRequest request,
    Completer<http.StreamedResponse> completer,
  ) async {
    int attempt = 0;
    while (true) {
      try {
        final streamed = await _inner.send(request);
        if (streamed.statusCode == 429 || streamed.statusCode == 503) {
          if (attempt < maxRetries) {
            // Respect Retry-After header; fall back to exponential backoff.
            final retryAfter = _parseRetryAfter(streamed);
            final delay = retryAfter ??
                Duration(milliseconds: 1000 * (1 << attempt));
            await Future.delayed(delay);
            attempt++;
            request = _cloneRequest(request);
            continue;
          }
        }
        completer.complete(streamed);
        return;
      } catch (e) {
        if (attempt < maxRetries) {
          await Future.delayed(Duration(milliseconds: 500 * (1 << attempt)));
          attempt++;
          request = _cloneRequest(request);
          continue;
        }
        completer.completeError(e);
        return;
      }
    }
  }

  Duration? _parseRetryAfter(http.StreamedResponse streamed) {
    try {
      final header = streamed.headers['retry-after'];
      if (header == null) return null;
      final secs = int.tryParse(header);
      if (secs != null) return Duration(seconds: secs);
      final dt = DateTime.tryParse(header);
      if (dt != null) {
        final diff = dt.toUtc().difference(DateTime.now().toUtc());
        return diff.isNegative ? Duration.zero : diff;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  http.BaseRequest _cloneRequest(http.BaseRequest request) {
    final newReq = http.Request(request.method, request.url);
    newReq.headers.addAll(request.headers);
    if (request is http.Request) {
      newReq.bodyBytes = request.bodyBytes;
    }
    return newReq;
  }

  @override
  void close() {
    _inner.close();
  }
}

class _QueuedRequest {
  final http.BaseRequest request;
  final Completer<http.StreamedResponse> completer;
  _QueuedRequest(this.request, this.completer);
}
