import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../services/comparison_service.dart';
import '../state/app_state.dart';
import '../widgets/empty_state.dart';
import '../widgets/status_badge.dart';
import 'product_detail_screen.dart';

class CompareScreen extends StatelessWidget {
  const CompareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final products = state.compareProducts;
    final scheme = Theme.of(context).colorScheme;

    if (products.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Compare Foods')),
        body: EmptyState(
          icon: Icons.compare_arrows,
          title: 'No products shortlisted',
          message:
              'Select up to 3 saved foods from Home or History to compare protein, dry-matter protein, price/kg, life-stage fit, and ingredient concerns side by side.',
          actionLabel: 'Browse History',
          onAction: () => state.setTab(3),
        ),
      );
    }

    final result = ComparisonService.compare(
      products,
      activePet: state.activePet,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text('Compare (${products.length}/3)'),
        actions: [
          TextButton(
            onPressed: state.clearCompare,
            child: const Text('Clear'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          if (state.activePet != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                'Comparing for: ${state.activePet!.name} (${state.activePet!.species.label} • ${state.activePet!.lifeStage.label})',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),

          // Horizontal side-by-side table
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStatePropertyAll(
                scheme.surfaceContainerHigh,
              ),
              columns: [
                const DataColumn(label: Text('Metric')),
                for (final entry in result.entries)
                  DataColumn(
                    label: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 150),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: InkWell(
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ProductDetailScreen(
                                    productId: entry.product.id,
                                  ),
                                ),
                              ),
                              child: Text(
                                entry.product.displayName,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Remove',
                            iconSize: 18,
                            visualDensity: VisualDensity.compact,
                            onPressed: () =>
                                state.toggleCompare(entry.product.id),
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
              rows: [
                DataRow(
                  cells: [
                    const DataCell(Text('Overall check')),
                    for (final entry in result.entries)
                      DataCell(
                        StatusBadge(
                          status: entry.assessment.overallStatus,
                          compact: true,
                        ),
                      ),
                  ],
                ),
                DataRow(
                  cells: [
                    const DataCell(Text('Species')),
                    for (final entry in result.entries)
                      DataCell(
                        Text(entry.product.species?.label ?? 'Not stated'),
                      ),
                  ],
                ),
                DataRow(
                  cells: [
                    const DataCell(Text('Type')),
                    for (final entry in result.entries)
                      DataCell(Text(entry.product.productType.label)),
                  ],
                ),
                DataRow(
                  cells: [
                    const DataCell(Text('Life stages')),
                    for (final entry in result.entries)
                      DataCell(Text(entry.product.lifeStagesSummary)),
                  ],
                ),
                DataRow(
                  cells: [
                    const DataCell(Text('Protein (as-fed)')),
                    for (final entry in result.entries)
                      DataCell(
                        Text(
                          entry.product.crudeProteinPercent != null
                              ? '${entry.product.crudeProteinPercent!.toStringAsFixed(1)}%'
                              : '—',
                        ),
                      ),
                  ],
                ),
                DataRow(
                  cells: [
                    const DataCell(Text('Moisture')),
                    for (final entry in result.entries)
                      DataCell(
                        Text(
                          entry.product.moisturePercent != null
                              ? '${entry.product.moisturePercent!.toStringAsFixed(1)}%'
                              : '—',
                        ),
                      ),
                  ],
                ),
                DataRow(
                  cells: [
                    const DataCell(Text('Protein (dry matter)')),
                    for (final entry in result.entries)
                      DataCell(
                        Text(
                          entry.product.dryMatterProteinPercent != null
                              ? '${entry.product.dryMatterProteinPercent!.toStringAsFixed(1)}%'
                                    '${result.highestDryMatterProteinIds.contains(entry.product.id) ? ' ★' : ''}'
                              : 'Needs moisture',
                        ),
                      ),
                  ],
                ),
                DataRow(
                  cells: [
                    const DataCell(Text('Package weight')),
                    for (final entry in result.entries)
                      DataCell(
                        Text(
                          entry.product.weightKg != null
                              ? '${entry.product.weightKg!.toStringAsFixed(2)} kg'
                              : '—',
                        ),
                      ),
                  ],
                ),
                DataRow(
                  cells: [
                    const DataCell(Text('Price per kg')),
                    for (final entry in result.entries)
                      DataCell(
                        Text(
                          entry.product.pricePerKg != null
                              ? '${entry.product.currencySymbol}${entry.product.pricePerKg!.toStringAsFixed(0)}/kg'
                                    '${result.lowestPricePerKgIds.contains(entry.product.id) ? ' ★' : ''}'
                              : '—',
                        ),
                      ),
                  ],
                ),
                DataRow(
                  cells: [
                    const DataCell(Text('Ingredient flags')),
                    for (final entry in result.entries)
                      DataCell(
                        Text(
                          entry.product.ingredients.isEmpty
                              ? 'No list'
                              : '${entry.assessment.concerns.length} '
                                    '(H:${entry.assessment.highCount} M:${entry.assessment.mediumCount} L:${entry.assessment.lowCount})',
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),

          if (result.tradeOffs.isNotEmpty) ...[
            const SizedBox(height: 16),
            Card(
              color: scheme.primaryContainer.withValues(alpha: 0.45),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Key trade-offs',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    for (final line in result.tradeOffs)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text('• $line'),
                      ),
                  ],
                ),
              ),
            ),
          ],

          if (result.limitations.isNotEmpty) ...[
            const SizedBox(height: 12),
            Card(
              color: scheme.surfaceContainerHighest.withValues(alpha: 0.7),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Comparison limitations',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    for (final lim in result.limitations)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text('• $lim'),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
