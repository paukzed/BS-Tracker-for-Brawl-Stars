import 'package:flutter/material.dart';

import '../theme.dart';
import '../services/brawl_api.dart';
import '../widgets/common_widgets.dart';
import '../utils/format.dart';
import 'player_loading_screen.dart';

class ClubScreen extends StatefulWidget {
  const ClubScreen({super.key});

  @override
  State<ClubScreen> createState() => _ClubScreenState();
}

class _ClubScreenState extends State<ClubScreen> {
  final _ctrl = TextEditingController();
  bool _l = false;
  String _e = '';

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final t = _ctrl.text.trim().replaceAll('#', '');
    if (t.isEmpty) return;
    setState(() {
      _l = true;
      _e = '';
    });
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
      if (mounted) setState(() => _e = e.message);
    } catch (e) {
      if (mounted) setState(() => _e = 'Ошибка: $e');
    }
    if (mounted) setState(() => _l = false);
  }

  @override
  Widget build(BuildContext c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Клубы',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: C.gold,
                ),
              ),
              const SizedBox(height: 40),
              TextField(
                controller: _ctrl,
                style: const TextStyle(color: C.white),
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  hintText: '#TAG клуба',
                  hintStyle: const TextStyle(color: C.grey),
                  filled: true,
                  fillColor: C.card,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: C.cardBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: C.gold),
                  ),
                  prefixIcon: const Icon(Icons.group, color: C.gold),
                ),
                onSubmitted: (_) => _search(),
              ),
              const SizedBox(height: 8),
              if (_e.isNotEmpty)
                Text(_e, style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _l ? null : _search,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: C.gold,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _l
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            color: Colors.black,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Найти клуб',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      );
}

class ClubDetailScreen extends StatelessWidget {
  final Map<String, dynamic> data;

  const ClubDetailScreen({super.key, required this.data});

  @override
  Widget build(BuildContext c) {
    final m = List.from(data['members'] ?? [])
      ..sort(
        (a, b) =>
            (b['trophies'] as int).compareTo(a['trophies'] as int),
      );
    const rr = {
      'president': 'Президент',
      'vicePresident': 'Вице',
      'senior': 'Старейшина',
      'member': 'Участник',
    };
    return Scaffold(
      backgroundColor: C.bg,
      appBar: AppBar(
        backgroundColor: C.card,
        title: Text(
          data['name'] ?? '',
          style: const TextStyle(color: C.gold),
        ),
        iconTheme: const IconThemeData(color: C.gold),
      ),
      body: Column(
        children: [
          styledCard(
            margin: const EdgeInsets.all(16),
            child: Column(
              children: [
                if (data['description'] != null &&
                    data['description'].toString().isNotEmpty)
                  Text(
                    data['description'],
                    style: const TextStyle(
                        color: C.grey, fontSize: 13),
                  ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    statCol('🏆', fmtNum(data['trophies'])),
                    statCol('👥', '${m.length}'),
                    statCol('🔒', data['type'] ?? ''),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16),
              itemCount: m.length,
              itemBuilder: (_, i) => ListTile(
                leading: CircleAvatar(
                  backgroundColor: C.card,
                  child: Text(
                    '${i + 1}',
                    style: const TextStyle(color: C.gold),
                  ),
                ),
                title: Text(
                  m[i]['name'] ?? '',
                  style: const TextStyle(color: C.white),
                ),
                subtitle: Text(
                  rr[m[i]['role']] ?? '',
                  style: const TextStyle(
                      color: C.grey, fontSize: 12),
                ),
                trailing: Text(
                  '${fmtNum(m[i]['trophies'])} 🏆',
                  style: const TextStyle(color: C.gold),
                ),
                onTap: () => Navigator.push(
                  c,
                  MaterialPageRoute(
                    builder: (_) =>
                        PlayerLoadingScreen(tag: m[i]['tag']),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

