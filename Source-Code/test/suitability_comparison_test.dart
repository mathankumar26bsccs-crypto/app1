import 'package:flutter_test/flutter_test.dart';
import 'package:petfood_scanner/models/enums.dart';
import 'package:petfood_scanner/models/pet_food_product.dart';
import 'package:petfood_scanner/models/pet_profile.dart';
import 'package:petfood_scanner/services/comparison_service.dart';
import 'package:petfood_scanner/services/suitability_service.dart';

void main() {
  final now = DateTime.now();

  PetProfile adultDog() => PetProfile(
    id: 'dog1',
    name: 'Buddy',
    species: PetSpecies.dog,
    lifeStage: LifeStage.adult,
    createdAt: now,
    updatedAt: now,
  );

  group('SuitabilityService', () {
    test('calculates dry-matter protein only when moisture is valid', () {
      final wet = PetFoodProduct(
        id: 'w1',
        brand: 'Wet',
        name: 'Food',
        crudeProteinPercent: 11,
        moisturePercent: 78,
        weightGrams: 400,
        price: 240,
        scannedAt: now,
        updatedAt: now,
      );
      expect(wet.dryMatterProteinPercent, closeTo(50.0, 0.01));
      expect(wet.pricePerKg, closeTo(600.0, 0.01));

      final missingMoisture = wet.copyWith(clearMoisture: true);
      expect(missingMoisture.dryMatterProteinPercent, isNull);
    });

    test('reports insufficient data when label details are missing', () {
      final sparse = PetFoodProduct(
        id: 's1',
        brand: 'Unknown',
        name: 'Bag',
        scannedAt: now,
        updatedAt: now,
      );
      final assessment = SuitabilityService.evaluate(
        sparse,
        activePet: adultDog(),
      );
      expect(assessment.overallStatus, CheckStatus.insufficientData);
      expect(assessment.dataGaps, isNotEmpty);
    });

    test('flags species mismatch clearly', () {
      final catFood = PetFoodProduct(
        id: 'c1',
        brand: 'CatCo',
        name: 'Salmon',
        species: PetSpecies.cat,
        productType: ProductType.completeDiet,
        lifeStages: const [LifeStage.adult],
        ingredients: const ['salmon', 'taurine'],
        scannedAt: now,
        updatedAt: now,
      );
      final assessment = SuitabilityService.evaluate(
        catFood,
        activePet: adultDog(),
      );
      expect(assessment.speciesCheck.status, CheckStatus.fail);
      expect(assessment.overallStatus, CheckStatus.fail);
    });

    test('never claims food is completely safe', () {
      final clean = PetFoodProduct(
        id: 'ok1',
        brand: 'Good',
        name: 'Adult Dog',
        species: PetSpecies.dog,
        productType: ProductType.completeDiet,
        lifeStages: const [LifeStage.adult],
        ingredients: const ['deboned chicken', 'brown rice', 'vitamin E'],
        scannedAt: now,
        updatedAt: now,
      );
      final assessment = SuitabilityService.evaluate(
        clean,
        activePet: adultDog(),
      );
      expect(assessment.overallStatus, CheckStatus.pass);
      expect(
        assessment.overallLabel.toLowerCase(),
        contains('not a safety guarantee'),
      );
    });
  });

  group('ComparisonService', () {
    test('detects moisture spread and mixed-currency limitations', () {
      final dry = PetFoodProduct(
        id: 'd1',
        brand: 'Dry',
        name: 'Kibble',
        crudeProteinPercent: 26,
        moisturePercent: 10,
        weightGrams: 1000,
        price: 500,
        currencySymbol: '₹',
        scannedAt: now,
        updatedAt: now,
      );
      final wet = PetFoodProduct(
        id: 'w1',
        brand: 'Wet',
        name: 'Can',
        crudeProteinPercent: 11,
        moisturePercent: 78,
        weightGrams: 500,
        price: 6,
        currencySymbol: r'$',
        scannedAt: now,
        updatedAt: now,
      );
      final result = ComparisonService.compare([dry, wet]);
      expect(result.lowestPricePerKgIds, isEmpty);
      expect(result.limitations.length, greaterThanOrEqualTo(2));
      expect(result.highestDryMatterProteinIds, {'w1'});
    });
  });
}
