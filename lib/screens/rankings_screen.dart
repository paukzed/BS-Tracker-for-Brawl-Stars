import 'package:flutter/material.dart';

import '../theme.dart';
import '../services/brawl_api.dart';
import '../utils/format.dart';
import 'player_loading_screen.dart';

const int _kRankingLimit = 50;

class RankingsScreen extends StatefulWidget {
  const RankingsScreen({super.key});

  @override
  State<RankingsScreen> createState() => _RankingsScreenState();
}

class _RankingsScreenState extends State<RankingsScreen> {
  List<Map<String, dynamic>> _p = [];
  bool _l = false;
  String _e = '', _c = 'global';
  bool _nav = false;
  final _cc = const [
    {'c': 'global', 'n': '🌍 Глобальный'},
    {'c': 'RU', 'n': '🇷🇺 Россия'},
    {'c': 'US', 'n': '🇺🇸 США'},
    {'c': 'TR', 'n': '🇹🇷 Турция'},
    {'c': 'DE', 'n': '🇩🇪 Германия'},
    {'c': 'BR', 'n': '🇧🇷 Бразилия'},
    {'c': 'KR', 'n': '🇰🇷 Корея'},
    {'c': 'JP', 'n': '🇯🇵 Япония'},
  ];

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
      final list = await BrawlApi.getRankings(_c);
      final en = List<Map<String, dynamic>>.from(
        list.take(_kRankingLimit).map((e) => Map<String, dynamic>.from(e as Map)),
      );

      for (final item in en) {
        item['trophies'] = _resolveTrophies(item);
      }

      if (mounted) {
        setState(() {
          _p = en;
          _l = false;
        });
      }
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _e = e.message;
          _l = false;
        });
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

  int _resolveTrophies(Map<String, dynamic> m) {
    int tryParse(dynamic v) {
      if (v is int) return v;
      if (v is String) return int.tryParse(v) ?? 0;
      return 0;
    }

    final t = tryParse(m['trophies']);
    if (t > 0) return t;
    if (m['player'] is Map) {
      final pt = tryParse((m['player'] as Map)['trophies']);
      if (pt > 0) return pt;
    }
    final s = tryParse(m['score']);
    if (s > 0) return s;
    return tryParse(m['points']);
  }

  void _open(String? t) {
    if (t == null || _nav) return;
    _nav = true;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PlayerLoadingScreen(tag: t)),
    ).then((_) => _nav = false);
  }

  @override
  Widget build(BuildContext c) => SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Text(
                    'Рейтинг',
                    style: TextStyle(
                      color: C.gold,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: C.card,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: C.cardBorder),
                    ),
                    child: DropdownButton<String>(
                      value: _c,
                      dropdownColor: C.card,
                      style: const TextStyle(color: C.white),
                      underline: const SizedBox(),
                      onChanged: (v) {
                        setState(() => _c = v!);
                        _load();
                      },
                      items: _cc
                          .map(
                            (x) => DropdownMenuItem(
                              value: x['c'],
                              child: Text(x['n']!),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _l
                  ? const Center(
                      child: CircularProgressIndicator(
                          color: C.gold),
                    )
                  : _p.isEmpty
                      ? Center(
                          child: _e.isNotEmpty
                              ? Text(
                                  _e,
                                  style: const TextStyle(
                                      color: Colors.red),
                                )
                              : const Text(
                                  'Нет данных',
                                  style: TextStyle(
                                      color: C.grey),
                                ),
                        )
                      : RefreshIndicator(
                          color: C.gold,
                          onRefresh: _load,
                          child: ListView.builder(
                            padding:
                                const EdgeInsets.symmetric(
                              horizontal: 12,
                            ),
                            itemCount: _p.length,
                            itemBuilder: (_, i) {
                              final p = _p[i];
                              final t = (p['trophies'] is int)
                                  ? p['trophies'] as int
                                  : (p['trophies'] is String
                                      ? int.tryParse(
                                              p['trophies']
                                                  as String) ??
                                          0
                                      : 0);
                              final cn =
                                  (p['club'] as Map?)?['name'];
                              Color rc = C.white;
                              if (i == 0) rc = C.gold;
                              if (i == 1) {
                                rc = const Color(0xFFC0C0C0);
                              }
                              if (i == 2) {
                                rc = const Color(0xFFCD7F32);
                              }
                              return Container(
                                margin:
                                    const EdgeInsets.only(
                                  bottom: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: C.card,
                                  borderRadius:
                                      BorderRadius.circular(
                                    10,
                                  ),
                                  border: Border.all(
                                      color: C.cardBorder),
                                ),
                                child: ListTile(
                                  leading: SizedBox(
                                    width: 36,
                                    child: Center(
                                      child: Text(
                                        '${p['rank'] ?? i + 1}',
                                        style: TextStyle(
                                          color: rc,
                                          fontWeight:
                                              FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                  ),
                                  title: Text(
                                    p['name'] ?? '???',
                                    style: const TextStyle(
                                      color: C.white,
                                      fontWeight:
                                          FontWeight.w500,
                                    ),
                                  ),
                                  subtitle: cn != null
                                      ? Text(
                                          cn,
                                          style: const TextStyle(
                                            color: C.grey,
                                            fontSize: 12,
                                          ),
                                        )
                                      : null,
                                  trailing: Text(
                                          '${fmtNum(t)} 🏆',
                                          style:
                                              const TextStyle(
                                            color: C.gold,
                                            fontWeight:
                                                FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                  onTap: () =>
                                      _open(p['tag'] as String?),
                                ),
                              );
                            },
                          ),
                        ),
            ),
          ],
        ),
      );
}
