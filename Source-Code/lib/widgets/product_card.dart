import 'package:material_ui/material_ui.dart';

import '../models/assessment_result.dart';
import '../models/enums.dart';
import '../models/pet_food_product.dart';
import 'status_badge.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.assessment,
    required this.isInCompare,
    required this.onTap,
    required this.onToggleCompare,
  });

  final PetFoodProduct product;
  final SuitabilityAssessment assessment;
  final bool isInCompare;
  final VoidCallback onTap;
  final VoidCallback onToggleCompare;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final pricePerKg = product.pricePerKg;
    final dmProtein = product.dryMatterProteinPercent;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    backgroundColor: scheme.primaryContainer,
                    foregroundColor: scheme.onPrimaryContainer,
                    child: Icon(
                      product.species == PetSpecies.cat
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
                          product.displayName,
                          style: Theme.of(context).textTheme.titleMedium,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          [
                            product.species?.label ?? 'Species unset',
                            product.lifeStagesSummary,
                            if (product.source == ScanSource.sample)
                              'Sample demo',
                          ].join(' • '),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: isInCompare
                        ? 'Remove from compare'
                        : 'Add to compare',
                    onPressed: onToggleCompare,
                    icon: Icon(
                      isInCompare
                          ? Icons.compare_arrows
                          : Icons.add_circle_outline,
                      color: isInCompare ? scheme.primary : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  StatusBadge(
                    status: assessment.overallStatus,
                    label: assessment.overallStatus == CheckStatus.pass
                        ? 'No flags'
                        : assessment.overallStatus.label,
                    compact: true,
                  ),
                  _MetricChip(
                    icon: Icons.fitness_center,
                    text: product.crudeProteinPercent != null
                        ? '${product.crudeProteinPercent!.toStringAsFixed(1)}% protein'
                        : 'Protein: —',
                  ),
                  if (dmProtein != null)
                    _MetricChip(
                      icon: Icons.water_drop_outlined,
                      text: '${dmProtein.toStringAsFixed(1)}% DM',
                    ),
                  _MetricChip(
                    icon: Icons.payments_outlined,
                    text: pricePerKg != null
                        ? '${product.currencySymbol}${pricePerKg.toStringAsFixed(0)}/kg'
                        : 'Price/kg: —',
                  ),
                  if (assessment.concerns.isNotEmpty)
                    _MetricChip(
                      icon: Icons.flag_outlined,
                      text: '${assessment.concerns.length} flag(s)',
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: scheme.onSurfaceVariant),
          const SizedBox(width: 4),
          Text(text, style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }
}
