import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme.dart';
import '../services/brawl_api.dart';
import 'player_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _ctrl = TextEditingController();
  bool _loading = false;
  String _error = '';
  List<String> _recent = [];

  @override
  void initState() {
    super.initState();
    _loadR();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _loadR() async {
    try {
      final p = await SharedPreferences.getInstance();
      if (mounted) setState(() => _recent = p.getStringList('recent') ?? []);
    } catch (_) {}
  }

  Future<void> _saveR(String t) async {
    try {
      final p = await SharedPreferences.getInstance();
      _recent.remove(t);
      _recent.insert(0, t);
      if (_recent.length > 5) _recent = _recent.sublist(0, 5);
      await p.setStringList('recent', _recent);
      if (mounted) setState(() {});
    } catch (_) {}
  }

  Future<void> _search([String? tag]) async {
    final t = (tag ?? _ctrl.text.trim()).replaceAll('#', '').toUpperCase();
    if (t.isEmpty) return;
    setState(() {
      _loading = true;
      _error = '';
    });
    try {
      final d = await BrawlApi.getPlayer(t);
      await _saveR('#$t');
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => PlayerScreen(data: d)),
        );
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _removeR(String t) async {
    final p = await SharedPreferences.getInstance();
    _recent.remove(t);
    await p.setStringList('recent', _recent);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              const Text(
                'BS Tracker',
                style: TextStyle(
                  fontSize: 36,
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
                  hintText: '#TAG',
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
                  prefixIcon: const Icon(Icons.search, color: C.gold),
                ),
                onSubmitted: (_) => _search(),
              ),
              const SizedBox(height: 8),
              if (_error.isNotEmpty)
                Text(_error, style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _loading ? () {} : () => _search(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: C.gold,
                    disabledBackgroundColor: C.gold,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _loading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            color: Colors.black,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Найти',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                ),
              ),
              const Spacer(),
              if (_recent.isNotEmpty) ...[
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Недавние',
                    style: TextStyle(color: C.grey, fontSize: 14),
                  ),
                ),
                ..._recent.map(
                  (t) => Dismissible(
                    key: Key(t),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 16),
                      color: Colors.red.withOpacity(0.3),
                      child:
                          const Icon(Icons.delete, color: Colors.red, size: 20),
                    ),
                    onDismissed: (_) => _removeR(t),
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.history, color: C.gold),
                      title:
                          Text(t, style: const TextStyle(color: C.white)),
                      onTap: () => _search(t),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
}
