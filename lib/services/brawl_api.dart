import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_application_1/network/http_helper.dart';
import 'brawler_cache_service.dart';


class _CE {
  final dynamic d;
  final DateTime t;
  _CE(this.d, this.t);
}

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}

class BrawlApi {
  static const _b = 'http://138.124.66.231:3000/api'; // TODO: заменить на https перед релизом
  static final Map<String, _CE> _c = {};
  // In-flight request deduplication: same URL -> same Future
  static final Map<String, Future<Map<String, dynamic>>> _inflight = {};
  static String? _token;
  static const _tokenKey = 'brawl_token';
  static String? get token => _token;
  static String _cl(String t) => t.replaceAll('#', '').toUpperCase();

  static Future<void> initTokenFromPrefs() async {
    try {
      final sp = await SharedPreferences.getInstance();
      final val = sp.getString(_tokenKey);
      if (val != null && val.isNotEmpty) _token = val;
    } catch (_) {}
  }

  static Future<void> setToken(String? token, {bool persist = true}) async {
    _token = token;
    if (persist) {
      try {
        final sp = await SharedPreferences.getInstance();
        if (token == null) {
          await sp.remove(_tokenKey);
        } else {
          await sp.setString(_tokenKey, token);
        }
      } catch (_) {}
    }
  }

  static Future<Map<String, dynamic>> _get(
    String p, {
    bool cache = true,
  }) async {
    if (cache && _c.containsKey(p)) {
      final e = _c[p]!;
      if (DateTime.now().difference(e.t) < const Duration(minutes: 5)) {
        return e.d as Map<String, dynamic>;
      }
      _c.remove(p);
    }
    // If an identical request is already in-flight, reuse it instead of sending again.
    if (_inflight.containsKey(p)) return _inflight[p]!;

    final url = '$_b$p';
    debugPrint('API → $url');
    final headers = <String, String>{};
    if (_token != null && _token!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_token';
    }

    Future<Map<String, dynamic>> doRequest() async {
      // ThrottledClient handles 429/503 retries internally.
      // We only retry here for transient network/timeout errors.
      const int maxAttempts = 2;
      for (int attempt = 0; attempt < maxAttempts; attempt++) {
        try {
          final r = await fastGet(
            Uri.parse(url),
            headers: headers.isNotEmpty ? headers : null,
          ).timeout(const Duration(seconds: 20));
          debugPrint('API ← ${r.statusCode}');
          if (r.statusCode == 200) {
            final d = jsonDecode(r.body) as Map<String, dynamic>;
            if (cache) _c[p] = _CE(d, DateTime.now());
            return d;
          }
          if (r.statusCode == 404) throw ApiException('Не найдено');
          if (r.statusCode == 403) throw ApiException('Доступ запрещён (проверь токен и IP в dev-портале)');
          if (r.statusCode == 429) throw ApiException('Лимит запросов — попробуй чуть позже');
          if (r.statusCode == 503) throw ApiException('Сервера на обслуживании');
          throw ApiException('Ошибка: ${r.statusCode}');
        } on ApiException {
          rethrow;
        } on TimeoutException catch (_) {
          if (attempt == maxAttempts - 1) throw ApiException('Таймаут — проверь соединение');
          await Future.delayed(const Duration(seconds: 2));
          continue;
        } catch (e) {
          if (attempt == maxAttempts - 1) throw ApiException('Сеть: $e');
          await Future.delayed(const Duration(seconds: 1));
          continue;
        }
      }
      throw ApiException('Сеть: неизвестная ошибка');
    }

    final future = doRequest();
    _inflight[p] = future;
    try {
      return await future;
    } finally {
      _inflight.remove(p);
    }
  }

  static Future<Map<String, dynamic>> getPlayer(String t) =>
      _get('/players/%23${_cl(t)}', cache: false);

  static Future<int?> getPlayerTrophies(String t) async {
    try {
      return (await _get('/players/%23${_cl(t)}'))['trophies'] as int?;
    } catch (_) {
      return null;
    }
  }

  static Future<List> getBattleLog(String t) async =>
      (await _get('/players/%23${_cl(t)}/battlelog', cache: false))['items']
          as List? ??
      [];

  static Future<Map<String, dynamic>> getClub(String t) =>
      _get('/clubs/%23${_cl(t)}');

  static Future<List> getRankings(String c) async =>
      (await _get('/rankings/$c/players'))['items'] as List? ?? [];

  static Future<List> getBrawlers() async =>
      (await _get('/brawlers'))['items'] as List? ?? [];
}

class BrawlifyApi {
  static final Map<int, Map<String, dynamic>> _mapMetaCache = {};
  static List<dynamic>? _eventsList;      // active only
  static List<dynamic>? _eventsUpcoming;  // upcoming only
  static DateTime? _eventsTime;

  // All maps cache
  static List<Map<String, dynamic>>? _allMaps;
  static DateTime? _allMapsTime;

  static const _kMapsCacheKey     = 'brawlapi_maps_cache_v1';
  static const _kMapsCacheTimeKey = 'brawlapi_maps_cache_time_v1';
  static const _kMapsCacheTtl     = Duration(hours: 12);

  static void clearMapsCache() {
    _allMaps = null;
    _allMapsTime = null;
  }

  /// Returns all active maps from brawlapi.com.
  /// Cached on disk for 12 h; in-memory for the session.
  static Future<List<Map<String, dynamic>>> getAllMaps() async {
    // 1. In-memory hit
    if (_allMaps != null &&
        _allMapsTime != null &&
        DateTime.now().difference(_allMapsTime!) < const Duration(hours: 1)) {
      return _allMaps!;
    }

    // 2. Disk hit
    try {
      final sp = await SharedPreferences.getInstance();
      final savedMs = sp.getInt(_kMapsCacheTimeKey);
      if (savedMs != null) {
        final age = DateTime.now()
            .difference(DateTime.fromMillisecondsSinceEpoch(savedMs));
        if (age < _kMapsCacheTtl) {
          final raw = sp.getString(_kMapsCacheKey);
          if (raw != null && raw.isNotEmpty) {
            final list = jsonDecode(raw) as List<dynamic>;
            _allMaps = list
                .whereType<Map>()
                .map((m) =>
                    Map<String, dynamic>.from(m.cast<String, dynamic>()))
                .toList();
            _allMapsTime = DateTime.now();
            debugPrint('[MapsCache] loaded ${_allMaps!.length} maps from disk');
            return _allMaps!;
          }
        }
      }
    } catch (e) {
      debugPrint('[MapsCache] disk read error: $e');
    }

    // 3. Network fetch with retries — uses isolate to avoid blocking UI
    const attempts = 3;
    const _mapsUrl = 'http://138.124.66.231:3000/brawlapi/maps';
    for (int i = 0; i < attempts; i++) {
      try {
        debugPrint('[MapsCache] fetching from network (attempt ${i + 1})');
        final decoded = await fetchLargeJson(_mapsUrl);
        final list = (decoded is Map ? decoded['list'] : null) as List?;
        if (list != null) {
          final active = list
              .whereType<Map>()
              .where((m) => m['disabled'] != true)
              .map((m) =>
                  Map<String, dynamic>.from(m.cast<String, dynamic>()))
              .toList();
          // Persist to disk
          try {
            final sp = await SharedPreferences.getInstance();
            await sp.setString(_kMapsCacheKey, jsonEncode(active));
            await sp.setInt(_kMapsCacheTimeKey,
                DateTime.now().millisecondsSinceEpoch);
          } catch (_) {}
          _allMaps = active;
          _allMapsTime = DateTime.now();
          debugPrint('[MapsCache] fetched ${_allMaps!.length} maps');
          return _allMaps!;
        }
      } catch (e) {
        debugPrint('[MapsCache] attempt ${i + 1} failed: $e');
        if (i < attempts - 1) {
          await Future.delayed(Duration(seconds: 3 * (i + 1)));
        }
      }
    }

    return _allMaps ?? [];
  }

  /// Returns Brawlify data for a brawler strictly by its ID using the cache.
  /// Never falls back to name-based or index-based lookup.
  static Future<Map<String, dynamic>?> getBrawlerById(int id) async {
    await _cache.init();
    return _cache.byId(id);
  }

  static BrawlerCacheService get _cache => BrawlerCacheService.instance;

  static Future<Map<String, dynamic>?> getMapMeta(int id) async {
    if (_mapMetaCache.containsKey(id)) return _mapMetaCache[id];
    final urls = [
      'http://138.124.66.231:3000/brawlapi/maps/$id',
    ];
    for (final url in urls) {
      try {
        final r = await fastGet(Uri.parse(url)).timeout(const Duration(seconds: 10));
        if (r.statusCode == 200 && r.body.isNotEmpty) {
          final decoded = jsonDecode(r.body);
          if (decoded is Map) {
            Map<String, dynamic> candidate = decoded.cast<String, dynamic>();
            if (decoded.containsKey('map') && decoded['map'] is Map) {
              candidate = Map<String, dynamic>.from(
                (decoded['map'] as Map).cast<String, dynamic>(),
              );
            } else if (decoded.containsKey('data') && decoded['data'] is Map) {
              candidate = Map<String, dynamic>.from(
                (decoded['data'] as Map).cast<String, dynamic>(),
              );
            }
            _mapMetaCache[id] = candidate;
            return candidate;
          }
        }
      } catch (_) {}
    }
    return null;
  }

  /// Loads active and upcoming events exclusively from Brawlify API.
  /// No fallback to official Brawl Stars API — avoids 429 errors.
  static bool _isRankedSlot(dynamic ev) {
    if (ev is! Map) return false;
    final slotId = ev['slot'];
    final id = slotId is Map ? slotId['id'] : slotId;
    return id is int && id >= 30 && id <= 34;
  }

  /// Returns only currently ACTIVE events (no upcoming).
  static Future<List<dynamic>?> getEvents() async {
    if (_eventsList != null &&
        _eventsTime != null &&
        DateTime.now().difference(_eventsTime!) < const Duration(minutes: 3)) {
      return _eventsList;
    }

    const url = 'http://138.124.66.231:3000/brawlapi/events';
    try {
      final r = await fastGet(Uri.parse(url)).timeout(const Duration(seconds: 12));
      if (r.statusCode == 200 && r.body.isNotEmpty) {
        final decoded = jsonDecode(r.body);

        List<dynamic> active = [];
        List<dynamic> upcoming = [];

        if (decoded is Map) {
          active   = (decoded['active']   as List? ?? []);
          upcoming = (decoded['upcoming'] as List? ?? []);
        } else if (decoded is List) {
          // fallback: split by startTime
          final now = DateTime.now();
          for (final ev in decoded) {
            if (ev is! Map) continue;
            final st = ev['startTime'];
            if (st is String && st.isNotEmpty) {
              try {
                if (DateTime.parse(st).isAfter(now)) {
                  upcoming.add(ev);
                  continue;
                }
              } catch (_) {}
            }
            active.add(ev);
          }
        }

        // Remove ranked slots, completely empty events, and filtered modes
        bool _isEmpty(dynamic e) {
          if (e is! Map) return true;
          final hasMode = e['mode'] != null;
          final mapData = e['map'];
          final hasMap  = mapData is Map && (mapData['id'] != null || mapData['name'] != null);
          return !hasMode && !hasMap;
        }

        bool _isFiltered(dynamic e) {
          if (e is! Map) return false;
          final mode = e['mode'];
          if (mode is! Map) return false;
          final hash = (mode['hash'] as String? ?? '').toLowerCase();
          const blocked = {'duoshowdown', 'trioshowdown'};
          return blocked.contains(hash);
        }

        active   = active.where((e) => !_isRankedSlot(e) && !_isEmpty(e) && !_isFiltered(e)).toList();
        upcoming = upcoming.where((e) => !_isRankedSlot(e) && !_isEmpty(e) && !_isFiltered(e)).toList();


        if (active.isNotEmpty || upcoming.isNotEmpty) {
          _eventsList     = active;
          _eventsUpcoming = upcoming;
          _eventsTime     = DateTime.now();
          return _eventsList;
        }
      }
    } catch (_) {}
    return null;
  }

  /// Returns upcoming (not yet started) events, or empty list.
  static List<dynamic> getUpcomingEvents() => _eventsUpcoming ?? [];
}

