import 'package:flutter_test/flutter_test.dart';
import 'package:petfood_scanner/models/enums.dart';
import 'package:petfood_scanner/services/label_parser.dart';

void main() {
  group('LabelParser', () {
    test('parses complete dog food label with kg weight and INR price', () {
      const text = '''
DemoBrand Active Adult Dog
Complete and balanced nutrition for adult dogs.
Ingredients: Deboned chicken, chicken fat (preserved with mixed tocopherols, vitamin E), brown rice, taurine.
Guaranteed Analysis:
Crude Protein (min) 26 %
Crude Fat (min) 14%
Crude Fiber (max) 4%
Moisture (max) 10%
Net Weight: 3 kg
Price: ₹1850
''';
      final parsed = LabelParser.parse(text);
      expect(parsed.brand, 'DemoBrand');
      expect(parsed.name, 'Active Adult Dog');
      expect(parsed.species, PetSpecies.dog);
      expect(parsed.lifeStages, [LifeStage.adult]);
      expect(parsed.productType, ProductType.completeDiet);
      expect(parsed.crudeProteinPercent, 26);
      expect(parsed.moisturePercent, 10);
      expect(parsed.crudeFatPercent, 14);
      expect(parsed.crudeFiberPercent, 4);
      expect(parsed.weightGrams, 3000);
      expect(parsed.price, 1850);
      expect(parsed.currencySymbol, '₹');
      expect(parsed.ingredients.length, 4);
      expect(
        parsed.ingredients[1],
        'chicken fat (preserved with mixed tocopherols, vitamin E)',
      );
    });

    test('converts lb weight to grams and detects treats', () {
      const text = '''
Crunchies Dog Treats
For intermittent or supplemental feeding only.
Ingredients: Wheat flour, beef liver.
Crude Protein 18%
Net Wt: 2 lb
''';
      final parsed = LabelParser.parse(text);
      expect(parsed.productType, ProductType.treat);
      expect(parsed.weightGrams, closeTo(907.18, 0.1));
      expect(parsed.moisturePercent, isNull);
      expect(parsed.price, isNull);
      expect(parsed.ambiguousFields, contains('Moisture %'));
    });

    test('never invents missing values for unreadable input', () {
      final parsed = LabelParser.parse('');
      expect(parsed.crudeProteinPercent, isNull);
      expect(parsed.moisturePercent, isNull);
      expect(parsed.weightGrams, isNull);
      expect(parsed.price, isNull);
      expect(parsed.species, isNull);
      expect(parsed.ingredients, isEmpty);
      expect(parsed.ambiguousFields, isNotEmpty);
    });
  });
}
