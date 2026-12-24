import '../models/enums.dart';
import '../models/ingredient_rule.dart';

/// Versioned offline ingredient reference library.
///
/// Sources referenced include publicly published veterinary and regulatory
/// guidance (ASPCA, FDA, AAFCO, WSAVA). Entries marked `isDemoData: true`
/// provide educational context only where full formulation context is needed.
class IngredientRuleLibrary {
  IngredientRuleLibrary._();

  static const String version = '2026.12.1';
  static const String lastUpdated = '2026-12-24';

  static const List<IngredientRule> rules = [
    // --- Known hazards (strong veterinary evidence) ---
    IngredientRule(
      id: 'haz_xylitol',
      name: 'Xylitol (Birch sugar)',
      synonyms: ['xylitol', 'birch sugar', 'e967'],
      severity: ConcernSeverity.high,
      category: ConcernCategory.knownHazard,
      appliesTo: PetSpecies.dog,
      evidenceStrength: EvidenceStrength.strong,
      sourceName: 'FDA Center for Veterinary Medicine',
      sourceUrl:
          'https://www.fda.gov/animal-veterinary/animal-health-literacy/paws-xylitol-its-dangerous-dogs',
      lastReviewed: '2026-12-01',
      explanation:
          'Xylitol can cause rapid insulin release, dangerous hypoglycemia, and liver injury in dogs even in small amounts.',
    ),
    IngredientRule(
      id: 'haz_onion_garlic',
      name: 'Onion or garlic powder',
      synonyms: [
        'onion',
        'onion powder',
        'garlic',
        'garlic powder',
        'allium',
        'chives',
        'leek',
      ],
      severity: ConcernSeverity.high,
      category: ConcernCategory.knownHazard,
      appliesTo: null,
      evidenceStrength: EvidenceStrength.strong,
      sourceName: 'ASPCA Animal Poison Control',
      sourceUrl:
          'https://www.aspca.org/pet-care/animal-poison-control/toxic-and-non-toxic-plants',
      lastReviewed: '2026-12-01',
      explanation:
          'Allium species (especially onion and concentrated powders) can damage red blood cells in both dogs and cats. Cats are particularly sensitive.',
    ),
    IngredientRule(
      id: 'haz_propylene_glycol_cat',
      name: 'Propylene glycol (cat restriction)',
      synonyms: ['propylene glycol', 'e1520'],
      severity: ConcernSeverity.high,
      category: ConcernCategory.speciesSpecific,
      appliesTo: PetSpecies.cat,
      evidenceStrength: EvidenceStrength.strong,
      sourceName: 'FDA (21 CFR 589.1001)',
      sourceUrl:
          'https://www.ecfr.gov/current/title-21/chapter-I/subchapter-E/part-589/subpart-B/section-589.1001',
      lastReviewed: '2026-12-01',
      explanation:
          'Propylene glycol is prohibited in cat food in the US because it can cause Heinz body hemolytic anemia in cats.',
    ),
    IngredientRule(
      id: 'haz_grapes_raisins',
      name: 'Grapes or raisins',
      synonyms: ['grape', 'grapes', 'raisin', 'raisins', 'currant'],
      severity: ConcernSeverity.high,
      category: ConcernCategory.knownHazard,
      appliesTo: PetSpecies.dog,
      evidenceStrength: EvidenceStrength.strong,
      sourceName: 'ASPCA Animal Poison Control',
      sourceUrl:
          'https://www.aspca.org/pet-care/animal-poison-control/people-foods-avoid-feeding-your-pets',
      lastReviewed: '2026-12-01',
      explanation:
          'Grapes and raisins are associated with acute kidney injury in dogs; safe thresholds are not established.',
    ),
    IngredientRule(
      id: 'haz_chocolate_cocoa',
      name: 'Cocoa / Chocolate',
      synonyms: ['chocolate', 'cocoa', 'theobromine'],
      severity: ConcernSeverity.high,
      category: ConcernCategory.knownHazard,
      appliesTo: null,
      evidenceStrength: EvidenceStrength.strong,
      sourceName: 'ASPCA Animal Poison Control',
      sourceUrl:
          'https://www.aspca.org/pet-care/animal-poison-control/people-foods-avoid-feeding-your-pets',
      lastReviewed: '2026-12-01',
      explanation:
          'Contains theobromine and caffeine, which are toxic to dogs and cats and can affect heart and nervous system function.',
    ),

    // --- Preservatives / Additives (nuanced, NOT all additives flagged) ---
    IngredientRule(
      id: 'add_bha_bht',
      name: 'Synthetic preservatives (BHA / BHT / Ethoxyquin)',
      synonyms: [
        'bha',
        'butylated hydroxyanisole',
        'bht',
        'butylated hydroxytoluene',
        'ethoxyquin',
        'propyl gallate',
      ],
      severity: ConcernSeverity.medium,
      category: ConcernCategory.additive,
      appliesTo: null,
      evidenceStrength: EvidenceStrength.limited,
      sourceName: 'FDA Food Additive Status List (Demo context)',
      sourceUrl:
          'https://www.fda.gov/animal-veterinary/animal-food-feeds/ingredients-additives',
      lastReviewed: '2026-12-01',
      isDemoData: true,
      explanation:
          'Regulated antioxidants permitted at low levels in pet food, though some owners prefer foods preserved with mixed tocopherols (vitamin E). Not proven harmful at approved levels.',
    ),
    IngredientRule(
      id: 'add_artificial_colors',
      name: 'Artificial food dyes',
      synonyms: [
        'red 40',
        'yellow 5',
        'yellow 6',
        'blue 2',
        'artificial color',
        'artificial colour',
        'e129',
        'e102',
        'e110',
      ],
      severity: ConcernSeverity.low,
      category: ConcernCategory.additive,
      appliesTo: null,
      evidenceStrength: EvidenceStrength.moderate,
      sourceName: 'WSAVA Global Nutrition Guidelines (Demo context)',
      sourceUrl: 'https://wsava.org/global-guidelines/global-nutrition-guidelines/',
      lastReviewed: '2026-12-01',
      isDemoData: true,
      explanation:
          'Added for visual appeal to humans rather than nutritional value for pets. Generally regulated, but unnecessary in pet diets.',
    ),
    IngredientRule(
      id: 'add_carrageenan',
      name: 'Carrageenan',
      synonyms: ['carrageenan', 'e407'],
      severity: ConcernSeverity.low,
      category: ConcernCategory.uncertain,
      appliesTo: null,
      evidenceStrength: EvidenceStrength.limited,
      sourceName: 'Veterinary nutrition review (Demo reference)',
      sourceUrl:
          'https://www.fda.gov/food/food-additives-petitions/food-additive-status-list',
      lastReviewed: '2026-12-01',
      isDemoData: true,
      explanation:
          'Used as a thickener in some wet foods. Food-grade carrageenan is permitted, though a small number of pets with GI sensitivity may respond better without it.',
    ),

    // --- Ambiguous / unspecified ingredients ---
    IngredientRule(
      id: 'amb_generic_meat',
      name: 'Unspecified meat or animal derivative',
      synonyms: [
        'meat and animal derivatives',
        'meat by-product meal',
        'meat by-products',
        'animal fat',
        'animal digest',
        'meat meal',
      ],
      severity: ConcernSeverity.medium,
      category: ConcernCategory.uncertain,
      appliesTo: null,
      evidenceStrength: EvidenceStrength.moderate,
      sourceName: 'AAFCO Ingredient Definitions',
      sourceUrl: 'https://www.aafco.org/consumers/understanding-pet-food/reading-labels/',
      lastReviewed: '2026-12-01',
      explanation:
          'Named animal sources (e.g., "chicken", "salmon") are easier to track than generic terms, especially for pets with suspected food sensitivities.',
    ),
    IngredientRule(
      id: 'amb_natural_flavor',
      name: 'Unspecified natural flavor',
      synonyms: ['natural flavor', 'natural flavour', 'artificial flavor'],
      severity: ConcernSeverity.low,
      category: ConcernCategory.uncertain,
      appliesTo: null,
      evidenceStrength: EvidenceStrength.limited,
      sourceName: 'AAFCO Labeling Guide',
      sourceUrl: 'https://www.aafco.org/consumers/understanding-pet-food/reading-labels/',
      lastReviewed: '2026-12-01',
      explanation:
          'Flavorings do not always list their exact animal or plant source, which can make exclusion diets harder to verify.',
    ),
    IngredientRule(
      id: 'fill_added_sugar',
      name: 'Added sugars / sweeteners',
      synonyms: [
        'sugar',
        'corn syrup',
        'sucrose',
        'glucose',
        'caramel',
        'molasses',
      ],
      severity: ConcernSeverity.low,
      category: ConcernCategory.filler,
      appliesTo: null,
      evidenceStrength: EvidenceStrength.moderate,
      sourceName: 'WSAVA Global Nutrition Guidelines (Demo context)',
      sourceUrl: 'https://wsava.org/global-guidelines/global-nutrition-guidelines/',
      lastReviewed: '2026-12-01',
      isDemoData: true,
      explanation:
          'Adds calories and palatability without essential nutrients. Frequently appears in treats rather than complete diets.',
    ),
  ];
}
