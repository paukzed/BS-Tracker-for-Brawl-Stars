import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../theme.dart';
import '../services/brawl_api.dart';
class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});
  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  List<dynamic> _active = [];
  List<dynamic> _upcoming = [];
  bool _l = false;
  String _e = '';

  // map id → full map data from brawlapi maps cache
  Map<int, Map<String, dynamic>> _mapsById = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _l = true;
      _e = '';
    });
    try {
      // Load maps cache in parallel — used to fill missing mode info
      final mapsCache = await BrawlifyApi.getAllMaps();
      _mapsById = { for (final m in mapsCache) if (m['id'] is int) m['id'] as int: m };

      final d = await BrawlifyApi.getEvents();
      if (mounted) {
        if (d != null) {
          setState(() {
            _active   = d;
            _upcoming = BrawlifyApi.getUpcomingEvents();
            _l = false;
          });
        } else {
          setState(() {
            _e = 'Не удалось загрузить события';
            _l = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _e = 'Ошибка: $e';
          _l = false;
        });
      }
    }
  }

  String _timeLeft(String? endTime) {
    if (endTime == null || endTime.isEmpty) return '';
    try {
      final end = DateTime.parse(endTime);
      final diff = end.difference(DateTime.now());
      if (diff.isNegative) return 'Завершено';
      final h = diff.inHours;
      final m = diff.inMinutes % 60;
      if (h > 24) return '${h ~/ 24}д ${h % 24}ч';
      return '${h}ч ${m}м';
    } catch (_) {
      return '';
    }
  }

  String _timeUntil(String? startTime) {
    if (startTime == null || startTime.isEmpty) return '';
    try {
      final start = DateTime.parse(startTime);
      final diff = start.difference(DateTime.now());
      if (diff.isNegative) return '';
      final h = diff.inHours;
      final m = diff.inMinutes % 60;
      if (h > 24) return 'через ${h ~/ 24}д ${h % 24}ч';
      return 'через ${h}ч ${m}м';
    } catch (_) {
      return '';
    }
  }

  // ── Exact-match first (longer keys before shorter to avoid partial hits).
  // Key must be lowercase, no leading/trailing spaces.
  static const Map<String, String> _modeRu = {
    // ── Solo ──────────────────────────────────────────────────────────────
    'solo showdown':           'Столкновение',
    'soloshowdown':            'Столкновение',
    'showdown plus':           'Столкновение+',
    'showdownplus':            'Столкновение+',
    'trophy escape':           'Побег с трофеем',
    'trophyescape':            'Побег с трофеем',
    'hunters showdown':        'Охотники',
    'huntersshowdown':         'Охотники',
    'hunters':                 'Охотники',
    'takedown':                'Ликвидация',
    'lone star':               'Одинокая звезда',
    'lonestar':                'Одинокая звезда',
    'duels':                   'Дуэли',
    'solo':                    'Столкновение',
    'showdown':                'Столкновение',
    // ── Duo ───────────────────────────────────────────────────────────────
    'duo showdown':            'Дуо',
    'duoshowdown':             'Дуо',
    // ── 3v3 ───────────────────────────────────────────────────────────────
    'gem grab':                'Захват кристаллов',
    'gemgrab':                 'Захват кристаллов',
    'brawl ball':              'Бравл-бол',
    'brawlball':               'Бравл-бол',
    'bounty':                  'Награда',
    'knockout':                'Нокаут',
    'heist':                   'Ограбление',
    'old heist':               'Старое ограбление',
    'oldheist':                'Старое ограбление',
    'hot zone':                'Горячая зона',
    'hotzone':                 'Горячая зона',
    'wipeout':                 'Зачистка',
    'siege':                   'Осада',
    'basket brawl':            'Баскет-бравл',
    'basketbrawl':             'Баскет-бравл',
    'volley brawl':            'Волей-бравл',
    'volleybrawl':             'Волей-бравл',
    'payload':                 'Payload',
    'bot drop':                'Бот Дроп',
    'botdrop':                 'Бот Дроп',
    'hold the trophy':         'Удержи трофей',
    'holdthetrophy':           'Удержи трофей',
    'present plunder':         'Ограбление подарков',
    'presentplunder':          'Ограбление подарков',
    'trophy thieves':          'Воры трофеев',
    'trophythieves':           'Воры трофеев',
    'snowtel thieves':         'Снежные воры',
    'snowtelthieves':          'Снежные воры',
    'pumpkin plunder':         'Тыквенный грабёж',
    'pumpkinplunder':          'Тыквенный грабёж',
    'paint brawl':             'Покраска',
    'paintbrawl':              'Покраска',
    'trio showdown':           'Трио',
    'trioshowdown':            'Трио',
    // ── 5v5 ───────────────────────────────────────────────────────────────
    'brawl ball 5v5':          'Бравл-бол 5v5',
    'brawlball5v5':            'Бравл-бол 5v5',
    'wipeout 5v5':             'Зачистка 5v5',
    'wipeout5v5':              'Зачистка 5v5',
    'gem grab 5v5':            'Захват кристаллов 5v5',
    'gemgrab5v5':              'Захват кристаллов 5v5',
    'knockout 5v5':            'Нокаут 5v5',
    'knockout5v5':             'Нокаут 5v5',
    // ── Special ───────────────────────────────────────────────────────────
    'big game':                'Большая охота',
    'biggame':                 'Большая охота',
    'boss fight':              'Бой с боссом',
    'bossfight':               'Бой с боссом',
    'robo rumble':             'Робо-рамбл',
    'roborumble':              'Робо-рамбл',
    'super city rampage':      'Рэмпейдж',
    'supercityrampage':        'Рэмпейдж',
    'last stand':              'Последний рубеж',
    'laststand':               'Последний рубеж',
    'brawl hockey':            'Хоккей',
    'brawlhockey':             'Хоккей',
    'brawl arena':             'Бравл Арена',
    'brawlarena':              'Бравл Арена',
    'godzilla city smash':     'Годзилла',
    'godzillacitysmash':       'Годзилла',
    'godzilla':                'Годзилла',
    'jellyfishing':            'Ловля медуз',
    'hypercharge unleashed':   'Гиперзаряд',
    'hyperchargeunleashed':    'Гиперзаряд',
    // ── Map Maker ─────────────────────────────────────────────────────────
    'candidates of the day':   'Претенденты дня',
    'candidatesoftheday':      'Претенденты дня',
    'winner of the day':       'Победитель дня',
    'winneroftheday':          'Победитель дня',
    'map maker':               'Мастерская карт',
    'mapmaker':                'Мастерская карт',
    // ── Creative / Trial ──────────────────────────────────────────────────
    'friendly battles':        'Дружеский бой',
    'friendlybattles':         'Дружеский бой',
    'training cave':           'Пещера тренировок',
    'trainingcave':            'Пещера тренировок',
    'practice match':          'Тренировочный бой',
    'practicematch':           'Тренировочный бой',
    'tutorial':                'Обучение',
    // ── Other ─────────────────────────────────────────────────────────────
    'mystery mode':            'Таинственный режим',
    'mysterymode':             'Таинственный режим',
    'challenges':              'Испытания',
    'club games':              'Клубные игры',
    'clubgames':               'Клубные игры',
    'power match':             'Силовой матч',
    'powermatch':              'Силовой матч',
    'mega pig':                'Мега-свинья',
    'megapig':                 'Мега-свинья',
  };

  // Brawlify gamemode name (normalized: lowercase, no spaces/dashes) → scId
  // Source: https://api.brawlapi.com/v1/gamemodes
  static const Map<String, int> _modeNameToScId = {
    'gemgrab':              48000000,
    'heist':                48000002,
    'bounty':               48000003,
    'brawlball':            48000005,
    'soloshowdown':         48000006,
    'biggame':              48000007,
    'roborumble':           48000008,
    'duoshowdown':          48000009,
    'bossfight':            48000010,
    'takedown':             48000014,
    'presentplunder':       48000016,
    'hotzone':              48000017,
    'knockout':             48000020,
    'basketbrawl':          48000022,
    'volleybrawl':          48000023,
    'duels':                48000024,
    'wipeout':              48000025,
    'payload':              48000026,
    'botdrop':              48000027,
    'hunters':              48000028,
    'wipeout5v5':           48000031,
    'brawlball5v5':         48000032,
    'gemgrab5v5':           48000033,
    'trophyescape':         48000034,
    'knockout5v5':          48000035,
    'paintbrawl':           48000037,
    'trioshowdown':         48000038,
    'brawlhockey':          48000045,
    'brawlarena':           48000048,
    'showdown':             48000006, // solo showdown fallback
    'lonestar':             48000014,
    'laststand':            48000008,
    'supercityrampage':     48000007,
    'showdownplus':         48000006,
    'huntersshowdown':      48000028,
    'trophythieves':        48000034,
    'snowtelthieves':       48000016,
    'pumpkinplunder':       48000016,
    'holdthetrophy':        48000022,
    'siege':                48000011,
    'oldheist':             48000002,
    'mapmaker':             48000041,
    'candidatesoftheday':   48000041,
    'winneroftheday':       48000041,
  };

  String _toRu(String modeName) {
    if (modeName.isEmpty) return '';
    // Normalize: lowercase, replace dashes with spaces
    final lower = modeName.toLowerCase().trim().replaceAll('-', ' ');
    if (_modeRu.containsKey(lower)) return _modeRu[lower]!;
    // Also try without spaces
    final nosp = lower.replaceAll(' ', '');
    for (final e in _modeRu.entries) {
      final ek = e.key.replaceAll(' ', '');
      if (nosp == ek || lower.contains(e.key)) return e.value;
    }
    return modeName;
  }

  // ── Card data extraction ───────────────────────────────────────────────────

  _EventInfo _parse(Map ev) {
    final mapData  = ev['map']  is Map ? ev['map']  as Map : const {};

    // ── Map name ─────────────────────────────────────────────────────────
    final mapName = (mapData['name'] as String?) ?? '';
    final mapId   = mapData['id'] as int?;

    // ── Map image ─────────────────────────────────────────────────────────
    String mapImg = (mapData['imageUrl'] as String?) ?? '';
    if (mapImg.isEmpty && mapId != null) {
      mapImg = 'https://cdn.brawlify.com/maps/regular/$mapId.png';
    }

    // ── Resolve gameMode: event → map inline → maps cache ────────────────
    Map? gm;

    // 1. Direct from event mode field
    final evMode = ev['mode'];
    if (evMode is Map) gm = evMode;

    // 2. Inline gameMode inside map object
    if (gm == null && mapData['gameMode'] is Map) {
      gm = mapData['gameMode'] as Map;
    }

    // 3. Look up full map from the maps cache by map id
    if (gm == null && mapId != null) {
      final cached = _mapsById[mapId];
      if (cached != null && cached['gameMode'] is Map) {
        gm = cached['gameMode'] as Map;
      }
    }

    // ── Mode name ─────────────────────────────────────────────────────────
    String modeEn = '';
    if (gm != null) {
      modeEn = (gm['name'] as String?)
            ?? (gm['hash'] as String?)
            ?? '';
    } else if (evMode is String) {
      modeEn = evMode;
    }

    // ── Mode image ────────────────────────────────────────────────────────
    String modeImg = (gm?['imageUrl'] as String?) ?? '';
    if (modeImg.isEmpty) {
      final scId = gm?['id'] ?? gm?['scId'];
      if (scId != null) {
        modeImg = 'https://cdn.brawlify.com/game-modes/regular/$scId.png';
      }
    }
    if (modeImg.isEmpty && modeEn.isNotEmpty) {
      final norm = modeEn.toLowerCase().replaceAll(RegExp(r'[\s\-_]+'), '');
      final scId = _modeNameToScId[norm];
      if (scId != null) {
        modeImg = 'https://cdn.brawlify.com/game-modes/regular/$scId.png';
      }
    }

    // ── Mode color ────────────────────────────────────────────────────────
    Color modeColor = C.gold;
    try {
      final hex = (gm?['color'] as String?) ?? (gm?['bgColor'] as String?);
      if (hex != null && hex.startsWith('#') && hex.length >= 7) {
        modeColor = Color(int.parse('FF${hex.substring(1, 7)}', radix: 16));
      } else {
        const cmap = {
          'gem':       '#8E44AD',
          'brawl bal': '#3498DB',
          'heist':     '#D35400',
          'bounty':    '#E67E22',
          'showdown':  '#E74C3C',
          'solo':      '#E74C3C',
          'duo':       '#F39C12',
          'trio':      '#9B59B6',
          'hot zone':  '#F39C12',
          'hotzone':   '#F39C12',
          'knockout':  '#9B59B6',
          'wipeout':   '#1ABC9C',
          'duels':     '#E91E63',
          'paint':     '#FF5722',
          'siege':     '#16A085',
        };
        final norm = modeEn.toLowerCase();
        for (final e in cmap.entries) {
          if (norm.contains(e.key)) {
            modeColor = Color(int.parse('FF${e.value.substring(1)}', radix: 16));
            break;
          }
        }
      }
    } catch (_) {}

    // ── Times ─────────────────────────────────────────────────────────────
    final endTime   = (ev['endTime']   as String?) ?? '';
    final startTime = (ev['startTime'] as String?) ?? '';

    return _EventInfo(
      modeEn:    modeEn,
      modeRu:    _toRu(modeEn),
      mapName:   mapName,
      modeImg:   modeImg,
      mapImg:    mapImg,
      modeColor: modeColor,
      endTime:   endTime,
      startTime: startTime,
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 8, 0),
            child: Row(
              children: [
                const Text(
                  'События',
                  style: TextStyle(
                    color: C.gold,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                if (!_l)
                  IconButton(
                    icon: const Icon(Icons.refresh, color: C.gold),
                    onPressed: _load,
                  ),
              ],
            ),
          ),
          if (_e.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Text(_e, style: const TextStyle(color: Colors.red)),
            ),
          Expanded(
            child: _l
                ? const Center(child: CircularProgressIndicator(color: C.gold))
                : (_active.isEmpty && _upcoming.isEmpty)
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('Нет данных',
                                style: TextStyle(color: C.grey)),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _load,
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: C.gold),
                              child: const Text('Повторить',
                                  style: TextStyle(color: Colors.black)),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        color: C.gold,
                        onRefresh: _load,
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
                          children: [
                            // Active events
                            if (_active.isNotEmpty) ...[
                              _sectionHeader('⚡ Активные', Colors.green),
                              const SizedBox(height: 8),
                              ..._active.map((e) =>
                                  _buildCard(_parse(e as Map), active: true)),
                            ],
                            // Upcoming events
                            if (_upcoming.isNotEmpty) ...[
                              const SizedBox(height: 16),
                              _sectionHeader('🕐 Следующие', C.grey),
                              const SizedBox(height: 8),
                              ..._upcoming.map((e) =>
                                  _buildCard(_parse(e as Map), active: false)),
                            ],
                          ],
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title, Color color) => Text(
        title,
        style: TextStyle(
          color: color,
          fontSize: 14,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      );

  Widget _buildCard(_EventInfo info, {required bool active}) {
    final tl = active
        ? _timeLeft(info.endTime.isNotEmpty ? info.endTime : null)
        : _timeUntil(info.startTime.isNotEmpty ? info.startTime : null);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: C.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: active
              ? info.modeColor.withValues(alpha: 0.45)
              : C.cardBorder,
          width: active ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Map image banner
          if (info.mapImg.isNotEmpty)
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(11)),
              child: CachedNetworkImage(
                imageUrl: info.mapImg,
                height: 120,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (_, __) => const SizedBox.shrink(),
                errorWidget: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Mode avatar
                if (info.modeImg.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: CachedNetworkImage(
                      imageUrl: info.modeImg,
                      width: 44,
                      height: 44,
                      fit: BoxFit.contain,
                      placeholder: (_, __) => const SizedBox(width: 44, height: 44),
                      errorWidget: (_, __, ___) => Icon(
                        Icons.sports_esports,
                        color: info.modeColor,
                        size: 44,
                      ),
                    ),
                  )
                else
                  Icon(Icons.sports_esports,
                      color: info.modeColor, size: 44),
                const SizedBox(width: 10),
                // Mode name + map name
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Russian name — big
                      Text(
                        info.modeRu.isNotEmpty
                            ? info.modeRu
                            : info.modeEn,
                        style: TextStyle(
                          color: info.modeColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      // English name — small subtitle
                      if (info.modeEn.isNotEmpty &&
                          info.modeEn.toLowerCase() !=
                              info.modeRu.toLowerCase())
                        Text(
                          info.modeEn,
                          style: TextStyle(
                            color: info.modeColor.withValues(alpha: 0.55),
                            fontSize: 11,
                          ),
                        ),
                      // Map name
                      if (info.mapName.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          info.mapName,
                          style: const TextStyle(
                            color: C.white,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                // Time badge
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (active)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 3),
                        margin: const EdgeInsets.only(bottom: 4),
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                              color: Colors.green.withValues(alpha: 0.4)),
                        ),
                        child: const Text(
                          'Активно',
                          style: TextStyle(
                            color: Colors.green,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    if (tl.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: (active ? C.gold : C.grey)
                              .withValues(alpha: 0.13),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          tl,
                          style: TextStyle(
                            color: active ? C.gold : C.grey,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Data class ────────────────────────────────────────────────────────────────

class _EventInfo {
  final String modeEn;
  final String modeRu;
  final String mapName;
  final String modeImg;
  final String mapImg;
  final Color  modeColor;
  final String endTime;
  final String startTime;

  const _EventInfo({
    required this.modeEn,
    required this.modeRu,
    required this.mapName,
    required this.modeImg,
    required this.mapImg,
    required this.modeColor,
    required this.endTime,
    required this.startTime,
  });
}
