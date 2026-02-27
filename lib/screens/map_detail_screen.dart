import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/common_widgets.dart';
import '../config/map_meta_tips.dart';

// Purple for "picks" section
const _kPickColor = Color(0xFF43A047);
// Red for "bans"
const _kBanColor  = Color(0xFFE53935);
// Gold for "note"
const _kNoteColor = Color(0xFFFFD700);

const Map<String, String> _kModeRu = {
  'gem-grab':        'Захват кристаллов',
  'brawl-ball':      'Бравл-бол',
  'heist':           'Ограбление',
  'bounty':          'Награда',
  'knockout':        'Нокаут',
  'hot-zone':        'Горячая зона',
  'wipeout':         'Зачистка',
  'solo-showdown':   'Соло',
  'duo-showdown':    'Дуо',
  'trio-showdown':   'Трио',
  'duels':           'Дуэли',
  'paint-brawl':     'Покраска',
  'basket-brawl':    'Баскет-бравл',
  'volley-brawl':    'Волей-бравл',
  'brawl-hockey':    'Хоккей',
  'brawl-arena':     'Бравл Арена',
  'gem-grab-5v5':    'Захват кристаллов 5v5',
  'brawl-ball-5v5':  'Бравл-бол 5v5',
  'knockout-5v5':    'Нокаут 5v5',
  'wipeout-5v5':     'Зачистка 5v5',
  'present-plunder': 'Ограбление подарков',
  'trio-wipeout':    'Трио Зачистка',
  'trio-gem-grab':   'Трио Захват',
  'soul-collector':  'Сборщик душ',
  'dodgebrawl':      'Доджбравл',
  'spirit-wars':     'Войны духов',
  'subway-run':      'Побег в метро',
  'token-run':       'Забег за жетонами',
  'treasure-hunt':   'Охота за сокровищами',
  'love-bombing':    'Любовные бомбы',
  'hawkins-hunt':    'Охота Хокинса',
  'safe-blast':      'Взрыв сейфа',
  'upside-showdown': 'Перевёрнутое соло',
  'duo-mega-boss':   'Мегабосс дуо',
};

String _modeRu(String? hash) =>
    hash != null ? (_kModeRu[hash] ?? hash) : '—';

class MapDetailScreen extends StatelessWidget {
  final Map<String, dynamic> map;

  const MapDetailScreen({super.key, required this.map});

  @override
  Widget build(BuildContext context) {
    final mapId   = map['id'] as int? ?? 0;
    final rawName = (map['name'] as String? ?? '').replaceAll('-', ' ');
    final imgUrl  = map['imageUrl'] as String? ?? '';

    final gm        = map['gameMode'] as Map?;
    final modeHash  = gm?['hash']     as String? ?? '';
    final modeImgUrl= gm?['imageUrl'] as String? ?? '';

    final env       = map['environment'] as Map?;
    final envName   = env?['name']    as String? ?? '';

    final tips = getMapTips(mapId);

    return Scaffold(
      backgroundColor: C.bg,
      appBar: AppBar(
        backgroundColor: C.card,
        title: Text(
          rawName,
          style: const TextStyle(color: C.gold),
          overflow: TextOverflow.ellipsis,
        ),
        iconTheme: const IconThemeData(color: C.gold),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Map banner image ────────────────────────────────────────────
            if (imgUrl.isNotEmpty)
              CachedNetworkImage(
                imageUrl: imgUrl,
                fit: BoxFit.contain,
                placeholder: (_, __) => Container(height: 180, color: C.darkGrey),
                errorWidget: (_, __, ___) => Container(
                  height: 180,
                  color: C.darkGrey,
                  child: const Icon(Icons.map, color: C.grey, size: 60),
                ),
              )
            else
              Container(
                height: 180,
                color: C.darkGrey,
                child: const Icon(Icons.map, color: C.grey, size: 60),
              ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Mode + environment badges ─────────────────────────────
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (modeHash.isNotEmpty)
                        _badge(
                          _modeRu(modeHash),
                          C.gold,
                          iconUrl: modeImgUrl,
                        ),
                      if (envName.isNotEmpty && envName != 'Default')
                        _badge(envName, C.grey),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // ── Meta tips ────────────────────────────────────────────
                  if (tips != null) ...[
                    if (tips.picks.isNotEmpty) ...[
                      _sectionTitle('✅ Кого брать', _kPickColor),
                      const SizedBox(height: 8),
                      styledCard(
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: tips.picks
                              .map((b) => _brawlerChip(b, _kPickColor))
                              .toList(),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    if (tips.bans.isNotEmpty) ...[
                      _sectionTitle('🚫 Кого банить', _kBanColor),
                      const SizedBox(height: 8),
                      styledCard(
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: tips.bans
                              .map((b) => _brawlerChip(b, _kBanColor))
                              .toList(),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    if (tips.note.isNotEmpty) ...[
                      _sectionTitle('💡 Мета-заметка', _kNoteColor),
                      const SizedBox(height: 8),
                      styledCard(
                        child: Text(
                          tips.note,
                          style: const TextStyle(
                            color: C.white,
                            fontSize: 13,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ] else ...[
                    // No tips configured
                    styledCard(
                      child: Row(
                        children: const [
                          Icon(Icons.info_outline, color: C.grey, size: 20),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Мета-советы для этой карты пока не добавлены.',
                              style: TextStyle(
                                color: C.grey,
                                fontSize: 13,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String t, Color c) => Text(
        t,
        style: TextStyle(
          color: c,
          fontSize: 15,
          fontWeight: FontWeight.bold,
        ),
      );

  Widget _badge(String label, Color color, {String? iconUrl}) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (iconUrl != null && iconUrl.isNotEmpty) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: CachedNetworkImage(
                  imageUrl: iconUrl,
                  width: 16,
                  height: 16,
                  fit: BoxFit.contain,
                  placeholder: (_, __) => const SizedBox(width: 16, height: 16),
                  errorWidget: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );

  Widget _brawlerChip(String name, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Text(
          name,
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
}
