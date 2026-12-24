import '../models/assessment_result.dart';
import '../models/enums.dart';
import '../models/pet_food_product.dart';
import '../models/pet_profile.dart';
import 'suitability_service.dart';

class ComparisonEntry {
  const ComparisonEntry({
    required this.product,
    required this.assessment,
  });

  final PetFoodProduct product;
  final SuitabilityAssessment assessment;
}

class ComparisonResult {
  const ComparisonResult({
    required this.entries,
    required this.tradeOffs,
    required this.limitations,
    this.highestAsFedProteinIds = const {},
    this.highestDryMatterProteinIds = const {},
    this.lowestPricePerKgIds = const {},
    this.fewestConcernsIds = const {},
  });

  final List<ComparisonEntry> entries;
  final List<String> tradeOffs;
  final List<String> limitations;
  final Set<String> highestAsFedProteinIds;
  final Set<String> highestDryMatterProteinIds;
  final Set<String> lowestPricePerKgIds;
  final Set<String> fewestConcernsIds;
}

/// Builds a fair, unit-consistent comparison showing trade-offs rather than
/// declaring any single product universally "best".
class ComparisonService {
  ComparisonService._();

  static ComparisonResult compare(
    List<PetFoodProduct> products, {
    PetProfile? activePet,
  }) {
    final entries = products
        .map(
          (p) => ComparisonEntry(
            product: p,
            assessment: SuitabilityService.evaluate(p, activePet: activePet),
          ),
        )
        .toList();

    final limitations = <String>[];
    final tradeOffs = <String>[];

    // Check missing values and mixed currencies
    final currencies = products.map((p) => p.currencySymbol).toSet();
    final sameCurrency = currencies.length <= 1;
    if (!sameCurrency) {
      limitations.add(
        'Products use different currencies (${currencies.join(', ')}), so price/kg comparison is disabled.',
      );
    }

    final missingMoisture = products
        .where((p) => p.moisturePercent == null)
        .length;
    if (missingMoisture > 0) {
      limitations.add(
        '$missingMoisture product(s) lack moisture %, so dry-matter protein cannot be calculated for them.',
      );
    }

    final missingPrice = products.where((p) => p.pricePerKg == null).length;
    if (missingPrice > 0) {
      limitations.add(
        '$missingPrice product(s) lack valid price or package weight, so price/kg is unavailable.',
      );
    }

    final hasWetOrHighMoistureDiff = _hasLargeMoistureSpread(products);
    if (hasWetOrHighMoistureDiff) {
      limitations.add(
        'Large moisture difference detected (e.g., wet vs. dry food). Compare using dry-matter protein rather than as-fed protein.',
      );
    }

    // Compute tied/leading sets (only among valid data)
    final highestAsFed = _maxBy(
      entries,
      (e) => e.product.crudeProteinPercent,
    );
    final highestDm = _maxBy(
      entries,
      (e) => e.product.dryMatterProteinPercent,
    );
    final lowestPrice = sameCurrency
        ? _minBy(entries, (e) => e.product.pricePerKg)
        : <String>{};
    final fewestConcerns = _minBy(
      entries,
      (e) => e.product.ingredients.isEmpty
          ? null
          : e.assessment.concerns.length.toDouble(),
    );

    if (entries.length >= 2) {
      if (lowestPrice.isNotEmpty) {
        final names = _namesFor(entries, lowestPrice);
        tradeOffs.add('Lowest price/kg: $names');
      }
      if (highestDm.isNotEmpty) {
        final names = _namesFor(entries, highestDm);
        tradeOffs.add('Highest dry-matter protein: $names');
      } else if (highestAsFed.isNotEmpty) {
        final names = _namesFor(entries, highestAsFed);
        tradeOffs.add('Highest as-fed protein: $names (confirm moisture %)');
      }
      final flagged = entries.where(
        (e) => e.assessment.overallStatus == CheckStatus.fail,
      );
      if (flagged.isNotEmpty) {
        tradeOffs.add(
          'Concerns/mismatches flagged on: ${flagged.map((e) => e.product.displayName).join(', ')}',
        );
      }
      tradeOffs.add(
        'No product is declared universally best — weigh suitability, ingredient tolerance, moisture, and budget for your pet.',
      );
    }

    return ComparisonResult(
      entries: entries,
      tradeOffs: tradeOffs,
      limitations: limitations,
      highestAsFedProteinIds: highestAsFed,
      highestDryMatterProteinIds: highestDm,
      lowestPricePerKgIds: lowestPrice,
      fewestConcernsIds: fewestConcerns,
    );
  }

  static bool _hasLargeMoistureSpread(List<PetFoodProduct> products) {
    final values = products
        .map((p) => p.moisturePercent)
        .whereType<double>()
        .toList();
    if (values.length < 2) return false;
    values.sort();
    return (values.last - values.first) >= 25.0;
  }

  static Set<String> _maxBy(
    List<ComparisonEntry> entries,
    double? Function(ComparisonEntry) selector,
  ) {
    final valid = entries
        .map((e) => (id: e.product.id, val: selector(e)))
        .where((x) => x.val != null)
        .toList();
    if (valid.length < 2) return const {};
    final maxVal = valid
        .map((x) => x.val!)
        .reduce((a, b) => a >= b ? a : b);
    return valid
        .where((x) => (x.val! - maxVal).abs() < 0.001)
        .map((x) => x.id)
        .toSet();
  }

  static Set<String> _minBy(
    List<ComparisonEntry> entries,
    double? Function(ComparisonEntry) selector,
  ) {
    final valid = entries
        .map((e) => (id: e.product.id, val: selector(e)))
        .where((x) => x.val != null)
        .toList();
    if (valid.length < 2) return const {};
    final minVal = valid
        .map((x) => x.val!)
        .reduce((a, b) => a <= b ? a : b);
    return valid
        .where((x) => (x.val! - minVal).abs() < 0.001)
        .map((x) => x.id)
        .toSet();
  }

  static String _namesFor(List<ComparisonEntry> entries, Set<String> ids) {
    return entries
        .where((e) => ids.contains(e.product.id))
        .map((e) => e.product.displayName)
        .join(' & ');
  }
}
