import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../network/http_helper.dart';
import '../utils/format.dart';

/// Brawlify JSON schema helpers
///
/// Top-level response: { "list": [ <BrawlerItem>, ... ] }
///
/// BrawlerItem relevant fields:
///   id           : int
///   name         : String
///   description  : String   (may contain HTML tags)
///   imageUrl2    : String?  (portrait / avatar)
///   imageUrl3    : String?  (model image)
///   rarity       : { id, name, color }
///   class        : { id, name }
///   gadgets      : [ { id, name, description, imageUrl } ]
///   starPowers   : [ { id, name, description, imageUrl } ]

const String _kCacheKey = 'brawlify_brawlers_cache_v1';
const String _kCacheTimeKey = 'brawlify_brawlers_cache_time_v1';
const Duration _kCacheTtl = Duration(hours: 24);
const String _kBrawlifyUrl = 'http://138.124.66.231:3000/brawlapi/brawlers';

class BrawlerCacheService {
  BrawlerCacheService._();
  static final BrawlerCacheService instance = BrawlerCacheService._();

  /// Map of brawlerId to brawlerData — built once and reused.
  Map<int, Map<String, dynamic>> _byId = {};
  bool _initialized = false;

  /// Returns true if cache was successfully populated (from disk or network).
  bool get isReady => _initialized && _byId.isNotEmpty;

  /// All brawlers in insertion order (same order as Brawlify list).
  List<Map<String, dynamic>> get allBrawlers => _byId.values.toList();

  /// Look up a single brawler by its Brawlify/official ID.
  Map<String, dynamic>? byId(int id) => _byId[id];

  /// Initialises the service. Safe to call multiple times — idempotent after
  /// the first successful load.
  Future<void> init({bool forceRefresh = false}) async {
    if (_initialized && !forceRefresh) return;

    // 1. Try to load from disk
    if (!forceRefresh) {
      final fromDisk = await _loadFromDisk();
      if (fromDisk != null) {
        _byId = fromDisk;
        _initialized = true;
        debugPrint('[BrawlerCache] loaded ${_byId.length} brawlers from disk');
        return;
      }
    }

    // 2. Fetch from network
    await _fetchAndCache();
  }

  /// Call this to force a network refresh (e.g. from a "Refresh" button).
  Future<void> refresh() => init(forceRefresh: true);

  // ---------------------------------------------------------------------------
  // Disk helpers
  // ---------------------------------------------------------------------------

  Future<Map<int, Map<String, dynamic>>?> _loadFromDisk() async {
    try {
      final sp = await SharedPreferences.getInstance();

      // Check TTL
      final savedMs = sp.getInt(_kCacheTimeKey);
      if (savedMs == null) return null;
      final savedAt = DateTime.fromMillisecondsSinceEpoch(savedMs);
      if (DateTime.now().difference(savedAt) > _kCacheTtl) {
        debugPrint('[BrawlerCache] cache expired, will refetch');
        return null;
      }

      final raw = sp.getString(_kCacheKey);
      if (raw == null || raw.isEmpty) return null;

      final list = jsonDecode(raw) as List<dynamic>;
      return _buildMap(list);
    } catch (e) {
      debugPrint('[BrawlerCache] _loadFromDisk error: $e');
      return null;
    }
  }

  Future<void> _fetchAndCache() async {
    try {
      debugPrint('[BrawlerCache] fetching from $_kBrawlifyUrl');
      final r = await fastGet(Uri.parse(_kBrawlifyUrl))
          .timeout(const Duration(seconds: 20));

      if (r.statusCode != 200) {
        debugPrint('[BrawlerCache] fetch failed: ${r.statusCode}');
        return;
      }

      final decoded = jsonDecode(r.body);
      final list = (decoded is Map ? decoded['list'] : null) as List?;
      if (list == null || list.isEmpty) {
        debugPrint('[BrawlerCache] unexpected response shape');
        return;
      }

      // Persist to disk
      final sp = await SharedPreferences.getInstance();
      await sp.setString(_kCacheKey, jsonEncode(list));
      await sp.setInt(_kCacheTimeKey, DateTime.now().millisecondsSinceEpoch);

      _byId = _buildMap(list);
      _initialized = true;
      debugPrint('[BrawlerCache] fetched & cached ${_byId.length} brawlers');
    } catch (e) {
      debugPrint('[BrawlerCache] _fetchAndCache error: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // Mapping helpers
  // ---------------------------------------------------------------------------

  static Map<int, Map<String, dynamic>> _buildMap(List<dynamic> list) {
    final result = <int, Map<String, dynamic>>{};
    for (final item in list) {
      if (item is! Map) continue;
      final id = item['id'];
      if (id is! int) continue;
      result[id] = _normalise(Map<String, dynamic>.from(item.cast<String, dynamic>()));
    }
    return result;
  }

  /// Cleans descriptions inside a brawler record (in-place mutations on a copy).
  static Map<String, dynamic> _normalise(Map<String, dynamic> b) {
    b['description'] = cleanDesc(b['description']?.toString() ?? '');

    for (final key in ['gadgets', 'starPowers']) {
      final list = b[key];
      if (list is! List) continue;
      for (final item in list) {
        if (item is! Map) continue;
        item['description'] = cleanDesc(item['description']?.toString() ?? '');
      }
    }
    return b;
  }
}
