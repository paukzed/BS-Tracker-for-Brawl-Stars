import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../theme.dart';
import '../services/brawl_api.dart';
import 'map_detail_screen.dart';

// ─── Mode display config ──────────────────────────────────────────────────────

class _ModeInfo {
  final String ru;
  final Color color;
  const _ModeInfo(this.ru, this.color);
}

const Map<String, _ModeInfo> _kModeInfo = {
  'gem-grab':        _ModeInfo('Захват кристаллов', Color(0xFF8E44AD)),
  'brawl-ball':      _ModeInfo('Бравл-бол',         Color(0xFF3498DB)),
  'heist':           _ModeInfo('Ограбление',         Color(0xFFD35400)),
  'bounty':          _ModeInfo('Награда',            Color(0xFFE67E22)),
  'knockout':        _ModeInfo('Нокаут',             Color(0xFF9B59B6)),
  'hot-zone':        _ModeInfo('Горячая зона',       Color(0xFFF39C12)),
  'wipeout':         _ModeInfo('Зачистка',           Color(0xFF1ABC9C)),
  'solo-showdown':   _ModeInfo('Соло',               Color(0xFFE74C3C)),
  'duo-showdown':    _ModeInfo('Дуо',                Color(0xFFF39C12)),
  'trio-showdown':   _ModeInfo('Трио',               Color(0xFF9B59B6)),
  'duels':           _ModeInfo('Дуэли',              Color(0xFFE91E63)),
  'paint-brawl':     _ModeInfo('Покраска',           Color(0xFFFF5722)),
  'basket-brawl':    _ModeInfo('Баскет-бравл',       Color(0xFF2196F3)),
  'volley-brawl':    _ModeInfo('Волей-бравл',        Color(0xFF00BCD4)),
  'brawl-hockey':    _ModeInfo('Хоккей',             Color(0xFF00ACC1)),
  'brawl-arena':     _ModeInfo('Бравл Арена',        Color(0xFF607D8B)),
  'gem-grab-5v5':    _ModeInfo('Захват кристаллов 5v5', Color(0xFF6A1B9A)),
  'brawl-ball-5v5':  _ModeInfo('Бравл-бол 5v5',     Color(0xFF1565C0)),
  'knockout-5v5':    _ModeInfo('Нокаут 5v5',         Color(0xFF6A1B9A)),
  'wipeout-5v5':     _ModeInfo('Зачистка 5v5',       Color(0xFF00695C)),
  'present-plunder': _ModeInfo('Ограбление подарков',Color(0xFFE53935)),
  'trio-wipeout':    _ModeInfo('Трио Зачистка',      Color(0xFF009688)),
  'trio-gem-grab':   _ModeInfo('Трио Захват',        Color(0xFF7B1FA2)),
  'soul-collector':  _ModeInfo('Сборщик душ',        Color(0xFF424242)),
  'dodgebrawl':      _ModeInfo('Доджбравл',          Color(0xFF43A047)),
  'spirit-wars':     _ModeInfo('Войны духов',        Color(0xFF5C6BC0)),
  'subway-run':      _ModeInfo('Побег в метро',      Color(0xFFF57F17)),
  'token-run':       _ModeInfo('Забег за жетонами',  Color(0xFF558B2F)),
  'treasure-hunt':   _ModeInfo('Охота за сокровищами', Color(0xFFFF8F00)),
  'love-bombing':    _ModeInfo('Любовные бомбы',     Color(0xFFE91E63)),
  'hawkins-hunt':    _ModeInfo('Охота Хокинса',      Color(0xFF1A237E)),
  'safe-blast':      _ModeInfo('Взрыв сейфа',        Color(0xFFBF360C)),
  'upside-showdown': _ModeInfo('Перевёрнутое соло',  Color(0xFF4E342E)),
  'duo-mega-boss':   _ModeInfo('Мегабосс дуо',       Color(0xFF37474F)),
};

String _modeRu(String hash) => _kModeInfo[hash]?.ru ?? hash;
Color _modeColor(String hash) => _kModeInfo[hash]?.color ?? C.gold;

// ─── Screen ───────────────────────────────────────────────────────────────────

class MapsScreen extends StatefulWidget {
  const MapsScreen({super.key});
  @override
  State<MapsScreen> createState() => _MapsScreenState();
}

const int _kPageSize = 40;

class _MapsScreenState extends State<MapsScreen> {
  List<Map<String, dynamic>> _maps = [];
  bool _loading = false;
  bool _loadingMore = false;
  String? _error;

  // Pagination
  int _visibleCount = _kPageSize;
  final _scrollCtrl = ScrollController();

  // Filter state
  final _searchCtrl = TextEditingController();
  String _query = '';
  String? _selectedMode; // null = all

  @override
  void initState() {
    super.initState();
    _load();
    _searchCtrl.addListener(() {
      final q = _searchCtrl.text.trim().toLowerCase();
      if (q != _query) setState(() { _query = q; _visibleCount = _kPageSize; });
    });
    _scrollCtrl.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_loadingMore) return;
    if (_scrollCtrl.position.pixels >=
        _scrollCtrl.position.maxScrollExtent - 300) {
      final filtered = _filtered;
      if (_visibleCount < filtered.length) {
        setState(() => _visibleCount =
            (_visibleCount + _kPageSize).clamp(0, filtered.length));
      }
    }
  }

  Future<void> _load({bool forceRefresh = false}) async {
    setState(() {
      _loading = _maps.isEmpty; // only show spinner when nothing to show yet
      _error = null;
    });
    try {
      if (forceRefresh) BrawlifyApi.clearMapsCache();
      final maps = await BrawlifyApi.getAllMaps();
      if (mounted) {
        setState(() {
          _maps = maps;
          _visibleCount = _kPageSize;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // ── Derived data ────────────────────────────────────────────────────────────

  List<String> get _availableModes {
    final seen = <String>{};
    for (final m in _maps) {
      final hash = _gameMode(m)?['hash'] as String?;
      if (hash != null && hash.isNotEmpty) seen.add(hash);
    }
    // Sort by known order first, then alphabetically
    final order = _kModeInfo.keys.toList();
    return seen.toList()
      ..sort((a, b) {
        final ai = order.indexOf(a);
        final bi = order.indexOf(b);
        if (ai == -1 && bi == -1) return _modeRu(a).compareTo(_modeRu(b));
        if (ai == -1) return 1;
        if (bi == -1) return -1;
        return ai.compareTo(bi);
      });
  }

  Map? _gameMode(Map<String, dynamic> map) {
    final gm = map['gameMode'];
    return gm is Map ? gm : null;
  }

  List<Map<String, dynamic>> get _filtered {
    return _maps.where((m) {
      final name = (m['name'] as String? ?? '').toLowerCase().replaceAll('-', ' ');
      final hash = _gameMode(m)?['hash'] as String? ?? '';
      final matchQuery = _query.isEmpty || name.contains(_query);
      final matchMode = _selectedMode == null || hash == _selectedMode;
      return matchQuery && matchMode;
    }).toList();
  }

  bool get _hasActiveFilter => _selectedMode != null || _query.isNotEmpty;

  // ── Filter sheet ────────────────────────────────────────────────────────────

  List<Map<String, dynamic>> get _visibleMaps {
    final f = _filtered;
    return f.sublist(0, _visibleCount.clamp(0, f.length));
  }

  void _openFilterSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: C.card,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => _ModeFilterSheet(
        modes: _availableModes,
        selected: _selectedMode,
        onSelected: (m) {
          setState(() { _selectedMode = m; _visibleCount = _kPageSize; });
          Navigator.pop(context);
        },
      ),
    );
  }

  // ── Build ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) => SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 8, 0),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Карты',
                      style: TextStyle(
                        color: C.gold,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  // Filter button
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      IconButton(
                        icon: Icon(
                          Icons.tune,
                          color: _hasActiveFilter ? C.gold : C.grey,
                        ),
                        tooltip: 'Фильтр',
                        onPressed: _availableModes.isEmpty ? null : _openFilterSheet,
                      ),
                      if (_hasActiveFilter)
                        Positioned(
                          top: 6,
                          right: 6,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: C.gold,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh, color: C.gold),
                    tooltip: 'Обновить',
                    onPressed: _loading ? null : () => _load(forceRefresh: true),
                  ),
                ],
              ),
            ),

            // Search bar
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
              child: TextField(
                controller: _searchCtrl,
                style: const TextStyle(color: C.white, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Поиск карты...',
                  hintStyle: const TextStyle(color: C.grey, fontSize: 14),
                  prefixIcon: const Icon(Icons.search, color: C.grey, size: 20),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close, color: C.grey, size: 18),
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() => _query = '');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: C.darkGrey,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: C.gold, width: 1),
                  ),
                ),
              ),
            ),

            // Active mode chip
            if (_selectedMode != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => setState(() { _selectedMode = null; _visibleCount = _kPageSize; }),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _modeColor(_selectedMode!)
                              .withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _modeColor(_selectedMode!)
                                .withValues(alpha: 0.4),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.circle,
                              size: 8,
                              color: _modeColor(_selectedMode!),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _modeRu(_selectedMode!),
                              style: TextStyle(
                                color: _modeColor(_selectedMode!),
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(Icons.close, size: 14, color: C.grey),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Grid
            Expanded(
              child: _loading
                  ? const Center(
                      child: CircularProgressIndicator(color: C.gold),
                    )
                  : _error != null && _maps.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.error_outline,
                                  color: Colors.red, size: 40),
                              const SizedBox(height: 8),
                              const Text(
                                'Не удалось загрузить карты',
                                style: TextStyle(color: C.white, fontSize: 16),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _error!,
                                style: const TextStyle(
                                    color: C.grey, fontSize: 12),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              ElevatedButton(
                                onPressed: _load,
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: C.gold),
                                child: const Text('Повторить',
                                    style:
                                        TextStyle(color: Colors.black)),
                              ),
                            ],
                          ),
                        )
                      : _filtered.isEmpty
                          ? Center(
                              child: Text(
                                _maps.isEmpty
                                    ? 'Нет данных'
                                    : 'Ничего не найдено',
                                style: const TextStyle(
                                    color: C.grey, fontSize: 14),
                              ),
                            )
                          : RefreshIndicator(
                              color: C.gold,
                              onRefresh: () => _load(forceRefresh: true),
                              child: CustomScrollView(
                                controller: _scrollCtrl,
                                slivers: [
                                  SliverPadding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    sliver: SliverGrid(
                                      delegate: SliverChildBuilderDelegate(
                                        (_, i) => _MapCard(
                                            map: _visibleMaps[i]),
                                        childCount: _visibleMaps.length,
                                      ),
                                      gridDelegate:
                                          const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 2,
                                        childAspectRatio: 0.82,
                                        crossAxisSpacing: 10,
                                        mainAxisSpacing: 10,
                                      ),
                                    ),
                                  ),
                                  // Bottom loader / count
                                  SliverToBoxAdapter(
                                    child: Padding(
                                      padding: const EdgeInsets.only(
                                          bottom: 20, top: 4),
                                      child: Center(
                                        child: _visibleCount <
                                                _filtered.length
                                            ? const SizedBox(
                                                height: 24,
                                                width: 24,
                                                child:
                                                    CircularProgressIndicator(
                                                  color: C.gold,
                                                  strokeWidth: 2,
                                                ),
                                              )
                                            : Text(
                                                'Карт: ${_filtered.length}',
                                                style: const TextStyle(
                                                  color: C.grey,
                                                  fontSize: 12,
                                                ),
                                              ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
            ),
          ],
        ),
      );
}

// ─── Map card ─────────────────────────────────────────────────────────────────

class _MapCard extends StatelessWidget {
  final Map<String, dynamic> map;
  const _MapCard({required this.map});

  @override
  Widget build(BuildContext context) {
    final name = (map['name'] as String? ?? '').replaceAll('-', ' ');
    final imgUrl = map['imageUrl'] as String? ?? '';
    final gm = map['gameMode'] as Map?;
    final modeHash = (gm?['hash'] as String?) ?? '';
    final modeColor = _modeColor(modeHash);
    final modeRu = _modeRu(modeHash);
    final modeImgUrl = gm?['imageUrl'] as String? ?? '';

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => MapDetailScreen(map: map),
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: C.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: modeColor.withValues(alpha: 0.5),
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Map image
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(10)),
                child: imgUrl.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: imgUrl,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(color: C.darkGrey),
                        errorWidget: (_, __, ___) => Container(
                          color: C.darkGrey,
                          child: const Icon(Icons.map,
                              color: C.grey, size: 40),
                        ),
                      )
                    : Container(
                        color: C.darkGrey,
                        child: const Icon(Icons.map,
                            color: C.grey, size: 40),
                      ),
              ),
            ),
            // Info row
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      color: C.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (modeImgUrl.isNotEmpty)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: CachedNetworkImage(
                            imageUrl: modeImgUrl,
                            width: 16,
                            height: 16,
                            fit: BoxFit.contain,
                            placeholder: (_, __) => const SizedBox(width: 16, height: 16),
                            errorWidget: (_, __, ___) =>
                                Icon(Icons.sports_esports,
                                    color: modeColor, size: 14),
                          ),
                        )
                      else
                        Icon(Icons.sports_esports,
                            color: modeColor, size: 14),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          modeRu,
                          style: TextStyle(
                            color: modeColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Mode filter sheet ────────────────────────────────────────────────────────

class _ModeFilterSheet extends StatelessWidget {
  final List<String> modes;
  final String? selected;
  final ValueChanged<String?> onSelected;

  const _ModeFilterSheet({
    required this.modes,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.55,
      minChildSize: 0.35,
      maxChildSize: 0.9,
      expand: false,
      builder: (_, scrollCtrl) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: C.grey.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const Text(
              'Фильтр по режиму',
              style: TextStyle(
                color: C.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: SingleChildScrollView(
                controller: scrollCtrl,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _ModeChip(
                      label: 'Все',
                      color: C.grey,
                      selected: selected == null,
                      onTap: () => onSelected(null),
                    ),
                    ...modes.map(
                      (m) => _ModeChip(
                        label: _modeRu(m),
                        color: _modeColor(m),
                        selected: selected == m,
                        onTap: () => onSelected(m),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _ModeChip({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.25) : C.darkGrey,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected ? color : color.withValues(alpha: 0.35),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (label != 'Все') ...[
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                color: selected ? color : C.grey,
                fontSize: 13,
                fontWeight:
                    selected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            if (selected) ...[
              const SizedBox(width: 4),
              Icon(Icons.check, size: 14, color: color),
            ],
          ],
        ),
      ),
    );
  }
}
