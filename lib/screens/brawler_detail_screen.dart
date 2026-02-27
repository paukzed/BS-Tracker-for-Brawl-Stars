import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../theme.dart';
import '../services/brawler_cache_service.dart';
import '../widgets/common_widgets.dart';
import '../utils/format.dart';
import '../models/brawler_stats.dart';
import '../config/brawler_descriptions_patch.dart';

class BrawlerDetailScreen extends StatefulWidget {
  final int brawlerId;
  const BrawlerDetailScreen({super.key, required this.brawlerId});
  @override
  State<BrawlerDetailScreen> createState() => _BDState();
}

class _BDState extends State<BrawlerDetailScreen> {
  Map<String, dynamic>? _data;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final cache = BrawlerCacheService.instance;
      await cache.init();
      final found = cache.byId(widget.brawlerId);
      if (mounted) {
        setState(() {
          _data = found;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  BrawlerStats get _stats => getBrawlerStats(widget.brawlerId);

  List<Map<String, dynamic>> _abilityList(String key) {
    final raw = _data?[key];
    if (raw is! List) return [];
    return raw
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e.cast<String, dynamic>()))
        .toList();
  }

  String _desc(Map<String, dynamic> item) {
    final id = item['id'] as int?;
    final apiDesc = item['description']?.toString() ?? '';
    return resolveAbilityDescription(id, apiDesc);
  }

  @override
  Widget build(BuildContext context) {
    final name = _data?['name']?.toString() ?? 'Бравлер';

    if (_loading) {
      return Scaffold(
        backgroundColor: C.bg,
        appBar: AppBar(
          backgroundColor: C.card,
          title: Text(name, style: const TextStyle(color: C.gold)),
          iconTheme: const IconThemeData(color: C.gold),
        ),
        body: const Center(
          child: CircularProgressIndicator(color: C.gold),
        ),
      );
    }

    final rarity = _data?['rarity'] as Map?;
    final rName = rarity?['name'] as String? ?? '';
    Color rColor = C.gold;
    try {
      final h = rarity?['color'] as String?;
      if (h != null && h.startsWith('#')) {
        rColor = Color(int.parse('FF${h.substring(1)}', radix: 16));
      }
    } catch (_) {}

    final bClass = (_data?['class'] as Map?)?['name'] as String? ?? '';
    final rawDesc = _data?['description']?.toString() ?? '';
    final bDescription = rawDesc.isNotEmpty ? rawDesc : 'Описание временно недоступно';
    final isNew = widget.brawlerId >= 16000093;

    final gadgets = _abilityList('gadgets');
    final starPowers = _abilityList('starPowers');
    final hyperchargeInfo = resolveHypercharge(name);

    return Scaffold(
      backgroundColor: C.bg,
      appBar: AppBar(
        backgroundColor: C.card,
        title: Text(name, style: const TextStyle(color: C.gold)),
        iconTheme: const IconThemeData(color: C.gold),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Hero image + NEW badge
            Stack(
              alignment: Alignment.topRight,
              children: [
                Center(child: brawlerImg(widget.brawlerId, s: 120)),
                if (isNew)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'NEW',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),

            // Rarity + class badges
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (rName.isNotEmpty) _badge(rName, rColor),
                if (bClass.isNotEmpty && bClass != 'Unknown') ...[
                  const SizedBox(width: 8),
                  _badge(bClass, Colors.blueGrey),
                ],
              ],
            ),

            // Description
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: C.card,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: C.cardBorder),
              ),
              child: Text(
                bDescription,
                style: TextStyle(
                  color: bDescription == 'Описание временно недоступно'
                      ? C.grey.withValues(alpha: 0.5)
                      : C.grey,
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.center,
              ),
            ),

            const SizedBox(height: 16),

            // Stats card
            styledCard(
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Power Level 11',
                        style: TextStyle(color: C.grey, fontSize: 14),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: C.gold.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          '11',
                          style: TextStyle(
                            color: C.gold,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _statCard('❤️', 'HP', fmtNum(_stats.hp), Colors.red),
                  const SizedBox(height: 8),
                  _statCardFull(
                    '⚔️',
                    _stats.atkLabel,
                    fmtNum(_stats.atk),
                    Colors.orange,
                    projectiles: _stats.atkProjectiles,
                    total: _stats.atkProjectiles > 1
                        ? fmtNum(_stats.atk * _stats.atkProjectiles)
                        : null,
                  ),
                  const SizedBox(height: 8),
                  _statCardFull(
                    '💥',
                    _stats.superLabel,
                    fmtNum(_stats.superDmg),
                    Colors.purple,
                    projectiles: _stats.superProjectiles,
                    total: _stats.superProjectiles > 1 && _stats.superDmg > 0
                        ? fmtNum(_stats.superDmg * _stats.superProjectiles)
                        : null,
                  ),
                  if (_stats.range.isNotEmpty && _stats.range != '?') ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(child: _infoTile('🎯 Дальность', _stats.range)),
                        if (_stats.superRange.isNotEmpty &&
                            _stats.superRange != '?') ...[
                          const SizedBox(width: 8),
                          Expanded(
                            child: _infoTile(
                              '💥 Дальность супера',
                              _stats.superRange,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
            ),

            // Gadgets — strict ID-based matching from cache
            if (gadgets.isNotEmpty) ...[
              const SizedBox(height: 20),
              _sec('⚙️ Гаджеты'),
              const SizedBox(height: 8),
              ...gadgets.map(
                (g) => _abilityCard(
                  g['name']?.toString() ?? '',
                  _desc(g),
                  g['imageUrl'] as String?,
                  Colors.green,
                ),
              ),
            ],

            // Star powers — strict ID-based matching from cache
            if (starPowers.isNotEmpty) ...[
              const SizedBox(height: 20),
              _sec('⭐ Звёздные силы'),
              const SizedBox(height: 8),
              ...starPowers.map(
                (sp) => _abilityCard(
                  sp['name']?.toString() ?? '',
                  _desc(sp),
                  sp['imageUrl'] as String?,
                  C.gold,
                ),
              ),
            ],

            // Hypercharge section
            if (hyperchargeInfo != null) ...[
              const SizedBox(height: 20),
              _sec('⚡ Гиперзаряд'),
              const SizedBox(height: 8),
              _hyperchargeCard(hyperchargeInfo.name, hyperchargeInfo.desc),
            ],

            if (_data == null) ...[
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: C.card,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: C.cardBorder),
                ),
                child: const Text(
                  'Данные о способностях временно недоступны',
                  style: TextStyle(color: C.grey, fontSize: 13),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _badge(String t, Color c) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: c.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: c.withValues(alpha: 0.5)),
        ),
        child: Text(
          t,
          style: TextStyle(color: c, fontSize: 12, fontWeight: FontWeight.bold),
        ),
      );

  Widget _statCard(String e, String l, String v, Color a) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: a.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: a.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Text(e, style: const TextStyle(fontSize: 24)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l, style: const TextStyle(color: C.grey, fontSize: 11)),
                  Text(
                    v,
                    style: TextStyle(
                      color: a,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _statCardFull(
    String e,
    String l,
    String v,
    Color a, {
    int projectiles = 1,
    String? total,
  }) =>
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: a.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: a.withValues(alpha: 0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(e, style: const TextStyle(fontSize: 24)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l,
                        style: const TextStyle(color: C.grey, fontSize: 11),
                      ),
                      Text(
                        v,
                        style: TextStyle(
                          color: a,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (projectiles > 1) ...[
              const SizedBox(height: 6),
              Text(
                'Снарядов: $projectiles',
                style: const TextStyle(color: C.grey, fontSize: 11),
              ),
            ],
            if (total != null) ...[
              const SizedBox(height: 2),
              Text(
                'Суммарный урон: $total',
                style: TextStyle(
                  color: a.withValues(alpha: 0.8),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      );

  Widget _infoTile(String label, String value) => Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.blue.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: C.grey, fontSize: 10)),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(
                color: Colors.lightBlueAccent,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );

  Widget _sec(String t) => Text(
        t,
        style: const TextStyle(
          color: C.white,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      );

  static const _kHyperPurple = Color(0xFF9B30FF);
  static const _kHyperPurpleDark = Color(0xFF5A0DAD);

  Widget _hyperchargeCard(String hyperName, String desc) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: const LinearGradient(
          colors: [Color(0xFF2A0A4A), Color(0xFF3D1270)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: _kHyperPurple.withValues(alpha: 0.7), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: _kHyperPurple.withValues(alpha: 0.35),
            blurRadius: 12,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Stack(
        children: [
          // Decorative glowing circles in the background
          Positioned(
            right: -18,
            top: -18,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _kHyperPurple.withValues(alpha: 0.15),
              ),
            ),
          ),
          Positioned(
            right: 20,
            bottom: -12,
            child: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _kHyperPurpleDark.withValues(alpha: 0.2),
              ),
            ),
          ),
          // Content
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Lightning bolt icon
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _kHyperPurple.withValues(alpha: 0.25),
                    border: Border.all(
                      color: _kHyperPurple.withValues(alpha: 0.6),
                      width: 1.5,
                    ),
                  ),
                  child: const Icon(
                    Icons.bolt,
                    color: _kHyperPurple,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hyperName.isNotEmpty ? hyperName.toUpperCase() : 'ГИПЕРЗАРЯД',
                        style: const TextStyle(
                          color: _kHyperPurple,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        desc,
                        style: const TextStyle(
                          color: Color(0xFFD4AAFF),
                          fontSize: 12.5,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _abilityCard(
    String name,
    String desc,
    String? iconUrl,
    Color nameColor,
  ) {
    final isFallback = desc == 'Описание временно недоступно';
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: C.card,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: C.cardBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (iconUrl != null && iconUrl.isNotEmpty) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: CachedNetworkImage(
                imageUrl: iconUrl,
                width: 40,
                height: 40,
                fit: BoxFit.contain,
                placeholder: (_, __) => const SizedBox(width: 40, height: 40),
                errorWidget: (_, __, ___) =>
                    const SizedBox(width: 40, height: 40),
              ),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    color: nameColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  desc,
                  style: TextStyle(
                    color: isFallback
                        ? C.grey.withValues(alpha: 0.5)
                        : C.grey,
                    fontSize: 12,
                    fontStyle: isFallback ? FontStyle.italic : FontStyle.normal,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
