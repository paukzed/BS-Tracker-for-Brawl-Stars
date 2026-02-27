import 'package:flutter/material.dart';

import '../theme.dart';
import '../services/brawler_cache_service.dart';
import '../widgets/common_widgets.dart';
import 'brawler_detail_screen.dart';

// ─── Rarity config ───────────────────────────────────────────────────────────

class _Rarity {
  final String name;
  final Color color;
  const _Rarity(this.name, this.color);
}

// Order: highest rarity first → lowest rarity last.
// Used both for grid sorting and for the filter sheet chip order.
const List<_Rarity> _kRarities = [
  _Rarity('Ultra Legendary', Color(0xFFFFD700)), // must be before 'Legendary'
  _Rarity('Legendary',       Color(0xFFFF8000)),
  _Rarity('Mythic',          Color(0xFFFF3030)),
  _Rarity('Epic',            Color(0xFFA335EE)),
  _Rarity('Super Rare',      Color(0xFF0070DD)),
  _Rarity('Rare',            Color(0xFF00D400)),
  _Rarity('Trophy Road',     Color(0xFF808080)),
  _Rarity('Starting',        Color(0xFF888888)),
];

Color _rarityColor(String? rarityName) {
  if (rarityName == null) return C.cardBorder;
  final lower = rarityName.toLowerCase();
  for (final r in _kRarities) {
    if (lower.contains(r.name.toLowerCase())) return r.color;
  }
  return C.cardBorder;
}

// ─────────────────────────────────────────────────────────────────────────────

class BrawlersScreen extends StatefulWidget {
  const BrawlersScreen({super.key});
  @override
  State<BrawlersScreen> createState() => _BrawlersScreenState();
}

class _BrawlersScreenState extends State<BrawlersScreen> {
  List<Map<String, dynamic>> _brawlers = [];
  bool _loading = false;
  String? _error;

  // Filter state
  final _searchCtrl = TextEditingController();
  String _query = '';
  String? _selectedRarity; // null = all

  @override
  void initState() {
    super.initState();
    _load();
    _searchCtrl.addListener(() {
      final q = _searchCtrl.text.trim().toLowerCase();
      if (q != _query) setState(() => _query = q);
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load({bool forceRefresh = false}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final cache = BrawlerCacheService.instance;
      if (forceRefresh) {
        await cache.refresh();
      } else {
        await cache.init();
      }
      if (mounted) {
        setState(() => _brawlers = cache.allBrawlers);
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  int _rarityOrder(String? rarityName) {
    if (rarityName == null) return 99;
    final lower = rarityName.toLowerCase();
    for (int i = 0; i < _kRarities.length; i++) {
      if (lower.contains(_kRarities[i].name.toLowerCase())) return i;
    }
    return 99;
  }

  List<Map<String, dynamic>> get _filtered {
    final list = _brawlers.where((b) {
      final name = (b['name']?.toString() ?? '').toLowerCase();
      final rarity = (b['rarity'] as Map?)?['name']?.toString() ?? '';
      final matchQuery = _query.isEmpty || name.contains(_query);
      final matchRarity =
          _selectedRarity == null || rarity == _selectedRarity;
      return matchQuery && matchRarity;
    }).toList();

    list.sort((a, b) {
      final ra = (a['rarity'] as Map?)?['name']?.toString();
      final rb = (b['rarity'] as Map?)?['name']?.toString();
      final diff = _rarityOrder(ra).compareTo(_rarityOrder(rb));
      if (diff != 0) return diff;
      // Within same rarity — alphabetical
      return (a['name']?.toString() ?? '').compareTo(b['name']?.toString() ?? '');
    });

    return list;
  }

  // Collect unique rarity names from loaded brawlers
  List<String> get _availableRarities {
    final seen = <String>{};
    for (final b in _brawlers) {
      final r = (b['rarity'] as Map?)?['name']?.toString();
      if (r != null && r.isNotEmpty) seen.add(r);
    }
    // Sort by known order
    final order = _kRarities.map((r) => r.name).toList();
    final sorted = seen.toList()
      ..sort((a, b) {
        final ai = order.indexWhere((r) => a.toLowerCase().contains(r.toLowerCase()));
        final bi = order.indexWhere((r) => b.toLowerCase().contains(r.toLowerCase()));
        return (ai == -1 ? 99 : ai).compareTo(bi == -1 ? 99 : bi);
      });
    return sorted;
  }

  bool get _hasActiveFilter => _selectedRarity != null || _query.isNotEmpty;

  void _openFilterSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: C.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => _FilterSheet(
        rarities: _availableRarities,
        selectedRarity: _selectedRarity,
        onRaritySelected: (r) {
          setState(() => _selectedRarity = r);
          Navigator.pop(context);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) => SafeArea(
        child: Column(
          children: [
            // ── Header ──────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 8, 0),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Бравлеры',
                      style: TextStyle(
                        color: C.gold,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  // Filter button with active indicator
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      IconButton(
                        icon: Icon(
                          Icons.tune,
                          color: _hasActiveFilter ? C.gold : C.grey,
                        ),
                        tooltip: 'Фильтр',
                        onPressed: _openFilterSheet,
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
                    tooltip: 'Обновить данные',
                    onPressed: _loading ? null : () => _load(forceRefresh: true),
                  ),
                ],
              ),
            ),

            // ── Search bar ──────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
              child: TextField(
                controller: _searchCtrl,
                style: const TextStyle(color: C.white, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Поиск бравлера...',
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

            // ── Active rarity chip ───────────────────────────────────────
            if (_selectedRarity != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => setState(() => _selectedRarity = null),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _rarityColor(_selectedRarity)
                              .withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _rarityColor(_selectedRarity)
                                .withValues(alpha: 0.4),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.circle,
                              size: 8,
                              color: _rarityColor(_selectedRarity),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _selectedRarity!,
                              style: TextStyle(
                                color: _rarityColor(_selectedRarity),
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.close,
                              size: 14,
                              color: C.grey,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // ── Grid ────────────────────────────────────────────────────
            Expanded(
              child: _loading
                  ? const Center(
                      child: CircularProgressIndicator(color: C.gold),
                    )
                  : _error != null
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.error_outline,
                                color: Colors.red,
                                size: 40,
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Ошибка загрузки',
                                style: TextStyle(color: C.white, fontSize: 16),
                              ),
                              const SizedBox(height: 12),
                              ElevatedButton(
                                onPressed: _load,
                                child: const Text('Повторить'),
                              ),
                            ],
                          ),
                        )
                      : _filtered.isEmpty
                          ? const Center(
                              child: Text(
                                'Ничего не найдено',
                                style: TextStyle(color: C.grey, fontSize: 14),
                              ),
                            )
                          : RefreshIndicator(
                              color: C.gold,
                              onRefresh: () => _load(forceRefresh: true),
                              child: GridView.builder(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3,
                                  childAspectRatio: 0.85,
                                  crossAxisSpacing: 8,
                                  mainAxisSpacing: 8,
                                ),
                                itemCount: _filtered.length,
                                itemBuilder: (_, i) {
                                  final b = _filtered[i];
                                  final id = b['id'] as int;
                                  final name = b['name']?.toString() ?? '';
                                  final rarityName =
                                      (b['rarity'] as Map?)?['name']?.toString();
                                  final borderColor = _rarityColor(rarityName);
                                  return GestureDetector(
                                    onTap: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            BrawlerDetailScreen(brawlerId: id),
                                      ),
                                    ),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: C.card,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: borderColor.withValues(alpha: 0.6),
                                          width: 1.5,
                                        ),
                                      ),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          brawlerImg(id, s: 55),
                                          const SizedBox(height: 4),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 4,
                                            ),
                                            child: Text(
                                              name,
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
                                        ],
                                      ),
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

// ─── Filter bottom sheet ──────────────────────────────────────────────────────

class _FilterSheet extends StatelessWidget {
  final List<String> rarities;
  final String? selectedRarity;
  final ValueChanged<String?> onRaritySelected;

  const _FilterSheet({
    required this.rarities,
    required this.selectedRarity,
    required this.onRaritySelected,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle bar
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
            'Фильтр по редкости',
            style: TextStyle(
              color: C.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),

          // "All" chip
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _RarityChip(
                label: 'Все',
                color: C.grey,
                selected: selectedRarity == null,
                onTap: () => onRaritySelected(null),
              ),
              ...rarities.map(
                (r) => _RarityChip(
                  label: r,
                  color: _rarityColor(r),
                  selected: selectedRarity == r,
                  onTap: () => onRaritySelected(r),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RarityChip extends StatelessWidget {
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _RarityChip({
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
          color: selected
              ? color.withValues(alpha: 0.25)
              : C.darkGrey,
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
