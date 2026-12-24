import '../models/enums.dart';
import '../models/pet_food_product.dart';

/// Clearly labeled sample demo labels for first-run exploration.
/// These are NEVER presented as real camera scan results.
class SampleCatalog {
  SampleCatalog._();

  static final List<({String title, String subtitle, String rawText})>
  sampleLabels = [
    (
      title: 'Adult Dog Kibble (Sample)',
      subtitle: 'Complete diet • Chicken & brown rice • 26% protein',
      rawText: '''
DemoBrand Active Adult Dog
Complete and balanced nutrition for adult dogs.
Ingredients: Deboned chicken, brown rice, oatmeal, chicken fat (preserved with mixed tocopherols), dried beet pulp, flaxseed, taurine, vitamin E supplement, rosemary extract.
Guaranteed Analysis:
Crude Protein (min) 26%
Crude Fat (min) 14%
Crude Fiber (max) 4%
Moisture (max) 10%
Net Weight: 3 kg
Price: ₹1850
''',
    ),
    (
      title: 'Adult Cat Wet Food (Sample)',
      subtitle: 'Complete diet • Salmon & tuna • 78% moisture',
      rawText: '''
DemoPaws Ocean Select Cat Food
Formulated to meet the nutritional levels for adult cats.
Ingredients: Salmon, tuna broth, chicken liver, guar gum, taurine, natural flavor, carrageenan, vitamins and minerals.
Guaranteed Analysis:
Crude Protein (min) 11%
Crude Fat (min) 4.5%
Crude Fiber (max) 1.5%
Moisture (max) 78%
Net Weight: 400 g
Price: ₹240
''',
    ),
    (
      title: 'Dog Training Treats (Sample)',
      subtitle: 'Treat only • Contains onion powder & artificial dye',
      rawText: '''
DemoSnack Crunchy Bites for Dogs
For intermittent or supplemental feeding only.
Ingredients: Wheat flour, meat and animal derivatives, sugar, corn syrup, onion powder, red 40, artificial flavor.
Guaranteed Analysis:
Crude Protein (min) 18%
Moisture (max) 12%
Net Weight: 250 g
Price: ₹199
''',
    ),
  ];

  static List<PetFoodProduct> seedDemoProducts() {
    final now = DateTime.now();
    return [
      PetFoodProduct(
        id: 'sample_dog_adult_1',
        brand: 'DemoBrand',
        name: 'Active Adult Dog',
        species: PetSpecies.dog,
        productType: ProductType.completeDiet,
        lifeStages: const [LifeStage.adult],
        adequacyStatement:
            'Complete and balanced nutrition for adult dogs (sample label).',
        crudeProteinPercent: 26,
        moisturePercent: 10,
        crudeFatPercent: 14,
        crudeFiberPercent: 4,
        weightGrams: 3000,
        price: 1850,
        currencySymbol: '₹',
        ingredients: const [
          'Deboned chicken',
          'brown rice',
          'oatmeal',
          'chicken fat (preserved with mixed tocopherols)',
          'dried beet pulp',
          'flaxseed',
          'taurine',
          'vitamin E supplement',
          'rosemary extract',
        ],
        rawLabelText: sampleLabels[0].rawText,
        source: ScanSource.sample,
        ocrAvailable: false,
        notes: 'Demo sample product for exploring comparison and analysis.',
        scannedAt: now.subtract(const Duration(days: 2)),
        updatedAt: now.subtract(const Duration(days: 2)),
      ),
      PetFoodProduct(
        id: 'sample_cat_wet_1',
        brand: 'DemoPaws',
        name: 'Ocean Select Cat Food',
        species: PetSpecies.cat,
        productType: ProductType.completeDiet,
        lifeStages: const [LifeStage.adult],
        adequacyStatement:
            'Formulated to meet nutritional levels for adult cats (sample label).',
        crudeProteinPercent: 11,
        moisturePercent: 78,
        crudeFatPercent: 4.5,
        crudeFiberPercent: 1.5,
        weightGrams: 400,
        price: 240,
        currencySymbol: '₹',
        ingredients: const [
          'Salmon',
          'tuna broth',
          'chicken liver',
          'guar gum',
          'taurine',
          'natural flavor',
          'carrageenan',
          'vitamins and minerals',
        ],
        rawLabelText: sampleLabels[1].rawText,
        source: ScanSource.sample,
        ocrAvailable: false,
        notes:
            'Demo sample wet food demonstrating dry-matter protein calculation.',
        scannedAt: now.subtract(const Duration(days: 1)),
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
    ];
  }
}
