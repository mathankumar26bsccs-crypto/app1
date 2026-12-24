import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/education_content.dart';
import '../models/enums.dart';
import '../state/app_state.dart';
import '../widgets/product_card.dart';
import 'pet_editor_sheet.dart';
import 'product_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final activePet = state.activePet;
    final recent = state.recentProducts;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('PetFood Scanner'),
        actions: [
          IconButton(
            tooltip: 'Add pet profile',
            icon: const Icon(Icons.pets_outlined),
            onPressed: () => showPetEditorSheet(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          // Active pet banner
          Card(
            color: scheme.primaryContainer.withValues(alpha: 0.55),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: scheme.primary,
                    foregroundColor: scheme.onPrimary,
                    child: Icon(
                      activePet?.species == PetSpecies.cat
                          ? Icons.pets
                          : Icons.pets_outlined,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          activePet == null
                              ? 'No pet profile selected'
                              : activePet.name,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          activePet == null
                              ? 'Create a dog or cat profile to check life-stage fit & sensitivities.'
                              : '${activePet.species.label} • ${activePet.ageSummary}'
                                    '${activePet.ownerSensitivities.isEmpty ? '' : '\nSensitivities: ${activePet.ownerSensitivities.join(', ')}'}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.tonal(
                    onPressed: () => showPetEditorSheet(
                      context,
                      existing: activePet,
                    ),
                    child: Text(activePet == null ? 'Add' : 'Edit'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Primary CTA card
          Card(
            color: scheme.surfaceContainerHigh,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Scan a pet food label',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Capture the ingredients & guaranteed analysis panel, upload a photo, or enter label text manually.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      FilledButton.icon(
                        onPressed: () => state.setTab(1),
                        icon: const Icon(Icons.document_scanner_outlined),
                        label: const Text('Scan Food'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => state.setTab(2),
                        icon: const Icon(Icons.compare_arrows),
                        label: Text('Compare (${state.compareIds.length}/3)'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Quick stats row
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  icon: Icons.inventory_2_outlined,
                  label: 'Saved products',
                  value: '${state.products.length}',
                  onTap: () => state.setTab(3),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatTile(
                  icon: Icons.compare_arrows,
                  label: 'Compare list',
                  value: '${state.compareIds.length}/${AppState.maxCompareCount}',
                  onTap: () => state.setTab(2),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatTile(
                  icon: Icons.pets_outlined,
                  label: 'Pet profiles',
                  value: '${state.pets.length}',
                  onTap: () => state.setTab(4),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Recent scans
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent scans & saved foods',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (state.products.isNotEmpty)
                TextButton(
                  onPressed: () => state.setTab(3),
                  child: const Text('View all'),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (recent.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Text(
                  'No products saved yet. Tap "Scan Food" to analyze your first label.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            )
          else
            for (final product in recent)
              ProductCard(
                product: product,
                assessment: state.assess(product),
                isInCompare: state.isInCompare(product.id),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ProductDetailScreen(productId: product.id),
                  ),
                ),
                onToggleCompare: () async {
                  final ok = await state.toggleCompare(product.id);
                  if (!ok && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('You can compare up to 3 products at a time.'),
                      ),
                    );
                  }
                },
              ),

          const SizedBox(height: 12),
          // Educational disclaimer
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.shield_outlined,
                  size: 18,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    EducationContent.veterinaryDisclaimer,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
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

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
          child: Column(
            children: [
              Icon(icon, size: 20, color: scheme.primary),
              const SizedBox(height: 4),
              Text(value, style: Theme.of(context).textTheme.titleMedium),
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
