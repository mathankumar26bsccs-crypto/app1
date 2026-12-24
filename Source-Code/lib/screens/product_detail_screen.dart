import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/assessment_result.dart';
import '../models/enums.dart';
import '../services/label_parser.dart';
import '../state/app_state.dart';
import '../widgets/concern_tile.dart';
import '../widgets/status_badge.dart';
import 'scan_review_screen.dart';

class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final String productId;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final product = state.findProduct(productId);
    if (product == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Product Details')),
        body: const Center(child: Text('This product record was deleted.')),
      );
    }

    final assessment = state.assess(product);
    final inCompare = state.isInCompare(product.id);
    final scheme = Theme.of(context).colorScheme;
    final dmProtein = product.dryMatterProteinPercent;
    final pricePerKg = product.pricePerKg;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Food Assessment'),
        actions: [
          IconButton(
            tooltip: inCompare ? 'Remove from compare' : 'Add to compare',
            icon: Icon(
              inCompare ? Icons.compare_arrows : Icons.add_to_photos_outlined,
              color: inCompare ? scheme.primary : null,
            ),
            onPressed: () async {
              final ok = await state.toggleCompare(product.id);
              if (!context.mounted) return;
              if (!ok) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Compare shortlist supports up to 3 products.'),
                  ),
                );
              }
            },
          ),
          IconButton(
            tooltip: 'Edit / correct label',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              final parsed = LabelParser.parse(
                product.rawLabelText,
                defaultCurrency: product.currencySymbol,
              );
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ScanReviewScreen(
                    parsed: parsed,
                    rawLabelText: product.rawLabelText,
                    source: product.source,
                    ocrAvailable: product.ocrAvailable,
                    existingProduct: product,
                  ),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Delete product',
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Delete saved food?'),
                  content: Text(
                    'Remove "${product.displayName}" from local history?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              );
              if (confirm == true && context.mounted) {
                await state.deleteProduct(product.id);
                if (context.mounted) Navigator.of(context).pop();
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          // Header
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          product.displayName,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ),
                      if (product.source == ScanSource.sample)
                        Chip(
                          label: const Text('Sample'),
                          backgroundColor: scheme.tertiaryContainer,
                          visualDensity: VisualDensity.compact,
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${product.species?.label ?? 'Species unset'} • ${product.productType.label} • ${product.lifeStagesSummary}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 10),
                  StatusBadge(
                    status: assessment.overallStatus,
                    label: assessment.overallLabel,
                  ),
                  if (assessment.evaluatedForPetName != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Evaluated for: ${assessment.evaluatedForPetName}',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Key numbers grid
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _DetailStat(
                label: 'Protein (as-fed)',
                value: product.crudeProteinPercent != null
                    ? '${product.crudeProteinPercent!.toStringAsFixed(1)}%'
                    : 'Not found',
              ),
              _DetailStat(
                label: 'Dry-matter protein',
                value: dmProtein != null
                    ? '${dmProtein.toStringAsFixed(1)}%'
                    : 'Needs moisture',
              ),
              _DetailStat(
                label: 'Moisture',
                value: product.moisturePercent != null
                    ? '${product.moisturePercent!.toStringAsFixed(1)}%'
                    : 'Not found',
              ),
              _DetailStat(
                label: 'Package weight',
                value: product.weightKg != null
                    ? '${product.weightKg!.toStringAsFixed(2)} kg'
                    : 'Not found',
              ),
              _DetailStat(
                label: 'Price',
                value: product.price != null
                    ? '${product.currencySymbol}${product.price!.toStringAsFixed(0)}'
                    : 'Not found',
              ),
              _DetailStat(
                label: 'Price per kg',
                value: pricePerKg != null
                    ? '${product.currencySymbol}${pricePerKg.toStringAsFixed(0)}/kg'
                    : 'Unavailable',
              ),
            ],
          ),
          const SizedBox(height: 18),

          // 3 separate explainable checks
          Text(
            'Explainable suitability checks',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          _CheckCard(check: assessment.ingredientCheck),
          _CheckCard(check: assessment.speciesCheck),
          _CheckCard(check: assessment.lifeStageCheck),

          if (assessment.dataGaps.isNotEmpty) ...[
            const SizedBox(height: 12),
            Card(
              color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Missing data & limitations',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 6),
                    for (final gap in assessment.dataGaps)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Text('• $gap'),
                      ),
                  ],
                ),
              ),
            ),
          ],

          const SizedBox(height: 18),
          Text(
            'Ingredient concerns (${assessment.concerns.length})',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (assessment.concerns.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Text(
                  product.ingredients.isEmpty
                      ? 'No ingredients entered yet. Tap Edit to add them.'
                      : 'No ingredient rule matches found. Note that this does not guarantee complete safety or suitability.',
                ),
              ),
            )
          else
            for (final match in assessment.concerns) ConcernTile(match: match),

          const SizedBox(height: 16),
          Text(
            'Extracted ingredients (${product.ingredients.length})',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: product.ingredients.isEmpty
                  ? const Text('No ingredients recorded.')
                  : Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final ing in product.ingredients)
                          Chip(
                            label: Text(ing),
                            visualDensity: VisualDensity.compact,
                          ),
                      ],
                    ),
            ),
          ),
          if (product.adequacyStatement.isNotEmpty) ...[
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nutritional adequacy statement',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(product.adequacyStatement),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Text(
            assessment.disclaimer,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailStat extends StatelessWidget {
  const _DetailStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: (MediaQuery.of(context).size.width - 42) / 2,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(value, style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
        ),
      ),
    );
  }
}

class _CheckCard extends StatelessWidget {
  const _CheckCard({required this.check});

  final AssessmentCheck check;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    check.title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                StatusBadge(status: check.status, compact: true),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              check.headline,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              check.explanation,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
