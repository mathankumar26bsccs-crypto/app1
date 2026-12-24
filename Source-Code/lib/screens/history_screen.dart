import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/enums.dart';
import '../state/app_state.dart';
import '../widgets/empty_state.dart';
import '../widgets/product_card.dart';
import 'product_detail_screen.dart';

enum _HistorySort { newest, proteinDesc, pricePerKgAsc }

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _searchCtrl = TextEditingController();
  PetSpecies? _speciesFilter;
  bool _onlyConcerns = false;
  _HistorySort _sort = _HistorySort.newest;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final query = _searchCtrl.text.trim().toLowerCase();

    final items = state.products.where((p) {
      if (_speciesFilter != null && p.species != _speciesFilter) return false;
      if (query.isNotEmpty) {
        final hay =
            '${p.brand} ${p.name} ${p.ingredients.join(' ')}'.toLowerCase();
        if (!hay.contains(query)) return false;
      }
      if (_onlyConcerns) {
        if (state.assess(p).concerns.isEmpty) return false;
      }
      return true;
    }).toList();

    items.sort((a, b) {
      switch (_sort) {
        case _HistorySort.newest:
          return b.scannedAt.compareTo(a.scannedAt);
        case _HistorySort.proteinDesc:
          return (b.crudeProteinPercent ?? -1).compareTo(
            a.crudeProteinPercent ?? -1,
          );
        case _HistorySort.pricePerKgAsc:
          return (a.pricePerKg ?? double.infinity).compareTo(
            b.pricePerKg ?? double.infinity,
          );
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved History'),
        actions: [
          PopupMenuButton<_HistorySort>(
            tooltip: 'Sort products',
            initialValue: _sort,
            onSelected: (v) => setState(() => _sort = v),
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: _HistorySort.newest,
                child: Text('Newest first'),
              ),
              PopupMenuItem(
                value: _HistorySort.proteinDesc,
                child: Text('Highest protein %'),
              ),
              PopupMenuItem(
                value: _HistorySort.pricePerKgAsc,
                child: Text('Lowest price/kg'),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Column(
              children: [
                TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    hintText: 'Search brand, name, or ingredient...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: query.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() {});
                            },
                          ),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      FilterChip(
                        label: const Text('All'),
                        selected: _speciesFilter == null && !_onlyConcerns,
                        onSelected: (_) => setState(() {
                          _speciesFilter = null;
                          _onlyConcerns = false;
                        }),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: const Text('Dogs'),
                        selected: _speciesFilter == PetSpecies.dog,
                        onSelected: (sel) => setState(
                          () => _speciesFilter = sel ? PetSpecies.dog : null,
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: const Text('Cats'),
                        selected: _speciesFilter == PetSpecies.cat,
                        onSelected: (sel) => setState(
                          () => _speciesFilter = sel ? PetSpecies.cat : null,
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: const Text('Has flags'),
                        selected: _onlyConcerns,
                        onSelected: (sel) =>
                            setState(() => _onlyConcerns = sel),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? EmptyState(
                    icon: Icons.inventory_2_outlined,
                    title: state.products.isEmpty
                        ? 'No saved products yet'
                        : 'No matching products',
                    message: state.products.isEmpty
                        ? 'Scan a food label or enter one manually to build your comparison history.'
                        : 'Try clearing your search or filter chips.',
                    actionLabel:
                        state.products.isEmpty ? 'Scan Food' : null,
                    onAction: state.products.isEmpty
                        ? () => state.setTab(1)
                        : null,
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: items.length,
                    itemBuilder: (_, index) {
                      final product = items[index];
                      return ProductCard(
                        product: product,
                        assessment: state.assess(product),
                        isInCompare: state.isInCompare(product.id),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                ProductDetailScreen(productId: product.id),
                          ),
                        ),
                        onToggleCompare: () async {
                          final ok = await state.toggleCompare(product.id);
                          if (!ok && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Compare shortlist supports up to 3 products.',
                                ),
                              ),
                            );
                          }
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
