import 'package:flutter/material.dart';

import '../theme.dart';
import '../services/brawl_api.dart';
import '../widgets/common_widgets.dart';
import '../utils/format.dart';
import 'club_screen.dart';
import 'brawler_detail_screen.dart';

// Trophy threshold above which a brawler is considered "prime".
const int _kPrimeThreshold = 1000;

class PlayerScreen extends StatefulWidget {
  final Map<String, dynamic> data;

  const PlayerScreen({super.key, required this.data});

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  List _battles = [];
  bool _lb = false;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
    _loadB();
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  Future<void> _loadB() async {
    setState(() => _lb = true);
    try {
      final l = await BrawlApi.getBattleLog(widget.data['tag']);
      if (mounted) setState(() => _battles = l);
    } catch (_) {}
    if (mounted) setState(() => _lb = false);
  }

  String _myBrawler(Map<String, dynamic> item) {
    final b = item['battle'] as Map? ?? {};
    final tag = widget.data['tag'];
    for (final t in (b['teams'] as List? ?? [])) {
      for (final p in (t as List)) {
        if (p['tag'] == tag) return p['brawler']?['name'] ?? '';
      }
    }
    for (final p in (b['players'] as List? ?? [])) {
      if (p['tag'] == tag) return p['brawler']?['name'] ?? '';
    }
    return '';
  }

  String _rText(Map b) {
    final r = b['result'];
    if (r == 'victory') return 'Победа';
    if (r == 'defeat') return 'Поражение';
    if (r == 'draw') return 'Ничья';
    final rk = b['rank'];
    if (rk != null) return '#$rk';
    return '—';
  }

  Color _rColor(Map b) {
    final r = b['result'];
    if (r == 'victory') return Colors.green;
    if (r == 'defeat') return Colors.red;
    final rk = b['rank'] as int?;
    if (rk != null) {
      if (rk <= 4) return Colors.green;
      if (rk <= 6) return Colors.orange;
      return Colors.red;
    }
    return C.grey;
  }

  @override
  Widget build(BuildContext c) {
    final d = widget.data;
    final brawlers = List.from(d['brawlers'] ?? [])
      ..sort((a, b) => ((b['trophies'] as int?) ?? 0).compareTo((a['trophies'] as int?) ?? 0));
    final iconId = (d['icon'] as Map?)?['id'] ?? 28000000;
    return Scaffold(
      backgroundColor: C.bg,
      appBar: AppBar(
        backgroundColor: C.card,
        title: Row(
          children: [
            profileIcon(iconId, s: 32),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                d['name'] ?? '',
                style: const TextStyle(color: C.gold),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        iconTheme: const IconThemeData(color: C.gold),
        bottom: TabBar(
          controller: _tab,
          indicatorColor: C.gold,
          labelColor: C.gold,
          unselectedLabelColor: C.white,
          tabs: const [
            Tab(text: 'Профиль'),
            Tab(text: 'Бои'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: [_profile(d, brawlers, iconId), _battlesTab()],
      ),
    );
  }

  Map<String, int> _calcWinRate() {
    final recent = _battles.take(25).toList();
    int wins = 0, losses = 0, draws = 0;
    for (final item in recent) {
      final bt = (item as Map)['battle'] as Map? ?? {};
      final result = bt['result']?.toString();
      final rank = bt['rank'] as int?;
      if (result == 'victory') {
        wins++;
      } else if (result == 'defeat') {
        losses++;
      } else if (result == 'draw') {
        draws++;
      } else if (rank != null) {
        if (rank <= 4) wins++;
        else losses++;
      }
    }
    return {'wins': wins, 'losses': losses, 'draws': draws, 'total': recent.length};
  }

  Widget _profile(Map<String, dynamic> d, List brawlers, int iconId) {
    final club = d['club'] as Map<String, dynamic>?;
    final wr = _calcWinRate();
    final total = wr['total'] ?? 0;
    final wins = wr['wins'] ?? 0;
    final losses = wr['losses'] ?? 0;
    final draws = wr['draws'] ?? 0;
    final winPct = total > 0 ? (wins / total * 100).round() : 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Center(child: profileIcon(iconId, s: 80)),
          const SizedBox(height: 8),
          Text(
            d['tag'] ?? '',
            style: const TextStyle(color: C.grey, fontSize: 12),
          ),
          const SizedBox(height: 12),
          styledCard(
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    statCol('🏆 Трофеи', fmtNum(d['trophies'])),
                    statCol('🔝 Макс', fmtNum(d['highestTrophies'])),
                    statCol('⭐ Уровень', '${d['expLevel']}'),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    statCol('🥊 3v3', '${d['3vs3Victories'] ?? 0}'),
                    statCol('🎯 Соло', '${d['soloVictories'] ?? 0}'),
                    statCol('👥 Дуо', '${d['duoVictories'] ?? 0}'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (total > 0)
            styledCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'W/R — последние $total игр',
                    style: const TextStyle(
                      color: C.grey,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      statCol('✅ Победы', '$wins'),
                      statCol('❌ Поражения', '$losses'),
                      if (draws > 0) statCol('🤝 Ничьи', '$draws'),
                      statCol('📊 W/R', '$winPct%'),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: total > 0 ? wins / total : 0,
                      minHeight: 8,
                      backgroundColor: Colors.red.withOpacity(0.3),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        winPct >= 50 ? Colors.green : Colors.orange,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else if (_lb)
            styledCard(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: C.gold),
                  ),
                  SizedBox(width: 8),
                  Text('Загрузка W/R...', style: TextStyle(color: C.grey)),
                ],
              ),
            ),
          const SizedBox(height: 12),
          if (club != null && club['name'] != null)
            GestureDetector(
              onTap: () => _openClub(club['tag']),
              child: styledCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: C.gold.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: C.gold.withOpacity(0.4)),
                      ),
                      child: const Icon(Icons.shield,
                          color: C.gold, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Клуб',
                            style: TextStyle(color: C.grey, fontSize: 11),
                          ),
                          Text(
                            club['name'],
                            style: const TextStyle(
                              color: C.white,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right,
                        color: C.gold, size: 24),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Бравлеры',
              style: TextStyle(
                color: C.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 0.82,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: brawlers.length,
            itemBuilder: (_, i) {
              final b = brawlers[i];
              return GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BrawlerDetailScreen(brawlerId: b['id'] as int),
                  ),
                ),
                child: Builder(builder: (_) {
                  final trophies = (b['trophies'] as int? ?? 0);
                  final isPrime = trophies >= _kPrimeThreshold;
                  final tc = trophyColor(trophies);
                  return Container(
                    decoration: BoxDecoration(
                      color: C.card,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isPrime
                            ? C.prime.withValues(alpha: 0.7)
                            : C.cardBorder,
                        width: isPrime ? 1.5 : 1.0,
                      ),
                      boxShadow: isPrime
                          ? [
                              BoxShadow(
                                color: C.prime.withValues(alpha: 0.2),
                                blurRadius: 6,
                                spreadRadius: 1,
                              ),
                            ]
                          : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        brawlerImg(b['id']),
                        const SizedBox(height: 4),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Text(
                            b['name'],
                            style: const TextStyle(
                              color: C.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          '$trophies 🏆',
                          style: TextStyle(color: tc, fontSize: 11),
                        ),
                        Text(
                          'Pw ${b['power']}',
                          style: const TextStyle(
                            color: C.grey,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _battlesTab() {
    if (_lb) {
      return const Center(
        child: CircularProgressIndicator(color: C.gold),
      );
    }
    if (_battles.isEmpty) {
      return const Center(
        child: Text('Нет данных', style: TextStyle(color: C.grey)),
      );
    }
    return RefreshIndicator(
      color: C.gold,
      onRefresh: _loadB,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _battles.length,
        itemBuilder: (_, i) {
          final item = _battles[i] as Map<String, dynamic>;
          final ev = item['event'] as Map? ?? {};
          final bt = item['battle'] as Map? ?? {};
          final mode =
              (ev['mode'] ?? bt['mode'] ?? 'unknown').toString();
          final map = (ev['map'] ?? '').toString();
          final bName = _myBrawler(item);
          final tc = bt['trophyChange'] as int? ?? 0;
          final rc = _rColor(bt);
          final rt = _rText(bt);
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: C.card,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: C.cardBorder),
            ),
            child: Row(
              children: [
                Container(
                  width: 3,
                  height: 52,
                  decoration: BoxDecoration(
                    color: rc,
                    borderRadius: BorderRadius.circular(2),
                  ),
                  margin: const EdgeInsets.only(right: 10),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        rt,
                        style: TextStyle(
                          color: rc,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        modeName(mode),
                        style: const TextStyle(
                            color: C.white, fontSize: 13),
                      ),
                      if (map.isNotEmpty)
                        Text(
                          map,
                          style: const TextStyle(
                              color: C.grey, fontSize: 11),
                        ),
                      if (bName.isNotEmpty)
                        Text(
                          bName,
                          style: const TextStyle(
                              color: C.gold, fontSize: 12),
                        ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    modeIconNet(_modeIconUrl(mode), s: 36),
                    if (tc != 0) ...[
                      const SizedBox(height: 6),
                      Text(
                        '${tc > 0 ? '+' : ''}$tc 🏆',
                        style: TextStyle(
                          color:
                              tc > 0 ? Colors.green : Colors.red,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String? _modeIconUrl(String mode) {
    final map = {
      'gemGrab': 'Gem-Grab',
      'brawlBall': 'Brawl-Ball',
      'heist': 'Heist',
      'bounty': 'Bounty',
      'soloShowdown': 'Showdown',
      'duoShowdown': 'Duo-Showdown',
      'hotZone': 'Hot-Zone',
      'knockout': 'Knockout',
      'wipeout': 'Wipeout',
      'duels': 'Duels',
      'paintBrawl': 'Paint-Brawl',
      'trophyThieves': 'Trophy-Thieves',
      'basketBrawl': 'Basket-Brawl',
      'volleyBrawl': 'Volley-Brawl',
      'payload': 'Payload',
      'siege': 'Siege',
      'roboRumble': 'Robo-Rumble',
      'bossFight': 'Boss-Fight',
      'bigGame': 'Big-Game',
    };
    final n = map[mode];
    return n != null
        ? 'https://cdn-old.brawlify.com/gamemode/$n.png'
        : null;
  }

  Future<void> _openClub(String? t) async {
    if (t == null) return;
    try {
      final d = await BrawlApi.getClub(t);
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ClubDetailScreen(data: d),
          ),
        );
      }
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка: $e')),
        );
      }
    }
  }
}

