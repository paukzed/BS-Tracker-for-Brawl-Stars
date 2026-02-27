import 'package:flutter/material.dart';

import '../theme.dart';
import '../services/brawl_api.dart';
import 'player_screen.dart';

class PlayerLoadingScreen extends StatefulWidget {
  final String tag;

  const PlayerLoadingScreen({super.key, required this.tag});

  @override
  State<PlayerLoadingScreen> createState() => _PlayerLoadingScreenState();
}

class _PlayerLoadingScreenState extends State<PlayerLoadingScreen> {
  bool _loading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await BrawlApi.getPlayer(widget.tag);
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => PlayerScreen(data: data)),
        );
      }
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = e.message;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = '$e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: C.bg,
        appBar: AppBar(
          backgroundColor: C.card,
          title: const Text('Загрузка...',
              style: TextStyle(color: C.gold)),
          iconTheme: const IconThemeData(color: C.gold),
        ),
        body: Center(
          child: _loading
              ? const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: C.gold),
                    SizedBox(height: 16),
                    Text('Загрузка профиля...',
                        style: TextStyle(color: C.grey)),
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline,
                        color: Colors.red, size: 48),
                    const SizedBox(height: 12),
                    Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 32),
                      child: Text(
                        _error,
                        style:
                            const TextStyle(color: Colors.red),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _loading = true;
                          _error = '';
                        });
                        _load();
                      },
                      style: ElevatedButton.styleFrom(
                          backgroundColor: C.gold),
                      child: const Text(
                        'Повторить',
                        style: TextStyle(color: Colors.black),
                      ),
                    ),
                  ],
                ),
        ),
      );
}
