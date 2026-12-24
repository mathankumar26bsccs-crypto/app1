import 'enums.dart';

class PetFoodProduct {
  const PetFoodProduct({
    required this.id,
    required this.brand,
    required this.name,
    this.species,
    this.productType = ProductType.unknown,
    this.lifeStages = const [],
    this.adequacyStatement = '',
    this.crudeProteinPercent,
    this.moisturePercent,
    this.crudeFatPercent,
    this.crudeFiberPercent,
    this.weightGrams,
    this.price,
    this.currencySymbol = '₹',
    this.ingredients = const [],
    this.rawLabelText = '',
    this.source = ScanSource.manual,
    this.ocrAvailable = false,
    this.imagePath,
    this.associatedPetId,
    this.notes = '',
    this.isSaved = true,
    required this.scannedAt,
    required this.updatedAt,
  });

  final String id;
  final String brand;
  final String name;
  final PetSpecies? species;
  final ProductType productType;
  final List<LifeStage> lifeStages;
  final String adequacyStatement;
  final double? crudeProteinPercent;
  final double? moisturePercent;
  final double? crudeFatPercent;
  final double? crudeFiberPercent;
  final double? weightGrams;
  final double? price;
  final String currencySymbol;
  final List<String> ingredients;
  final String rawLabelText;
  final ScanSource source;
  final bool ocrAvailable;
  final String? imagePath;
  final String? associatedPetId;
  final String notes;
  final bool isSaved;
  final DateTime scannedAt;
  final DateTime updatedAt;

  String get displayName {
    final b = brand.trim();
    final n = name.trim();
    if (b.isEmpty && n.isEmpty) return 'Unnamed pet food';
    if (b.isEmpty) return n;
    if (n.isEmpty) return b;
    return '$b $n';
  }

  double? get weightKg {
    final w = weightGrams;
    if (w == null || w <= 0) return null;
    return w / 1000.0;
  }

  /// Calculates price per kilogram only when both valid weight and price exist.
  double? get pricePerKg {
    final kg = weightKg;
    final p = price;
    if (kg == null || p == null || p < 0) return null;
    return p / kg;
  }

  /// Calculates dry-matter protein (%) ONLY when both valid protein and
  /// moisture values are available (moisture < 100%, sum <= 100%).
  double? get dryMatterProteinPercent {
    final protein = crudeProteinPercent;
    final moisture = moisturePercent;
    if (protein == null || moisture == null) return null;
    if (protein < 0 || moisture < 0 || moisture >= 100) return null;
    if (protein + moisture > 100.5) return null;
    final dryMatter = 100.0 - moisture;
    if (dryMatter <= 0) return null;
    return (protein / dryMatter) * 100.0;
  }

  String get lifeStagesSummary {
    if (lifeStages.isEmpty) return 'Not stated';
    return lifeStages.map((e) => e.label).join(', ');
  }

  PetFoodProduct copyWith({
    String? id,
    String? brand,
    String? name,
    PetSpecies? species,
    bool clearSpecies = false,
    ProductType? productType,
    List<LifeStage>? lifeStages,
    String? adequacyStatement,
    double? crudeProteinPercent,
    bool clearProtein = false,
    double? moisturePercent,
    bool clearMoisture = false,
    double? crudeFatPercent,
    bool clearFat = false,
    double? crudeFiberPercent,
    bool clearFiber = false,
    double? weightGrams,
    bool clearWeight = false,
    double? price,
    bool clearPrice = false,
    String? currencySymbol,
    List<String>? ingredients,
    String? rawLabelText,
    ScanSource? source,
    bool? ocrAvailable,
    String? imagePath,
    bool clearImagePath = false,
    String? associatedPetId,
    bool clearAssociatedPet = false,
    String? notes,
    bool? isSaved,
    DateTime? scannedAt,
    DateTime? updatedAt,
  }) {
    return PetFoodProduct(
      id: id ?? this.id,
      brand: brand ?? this.brand,
      name: name ?? this.name,
      species: clearSpecies ? null : (species ?? this.species),
      productType: productType ?? this.productType,
      lifeStages: lifeStages ?? this.lifeStages,
      adequacyStatement: adequacyStatement ?? this.adequacyStatement,
      crudeProteinPercent: clearProtein
          ? null
          : (crudeProteinPercent ?? this.crudeProteinPercent),
      moisturePercent: clearMoisture
          ? null
          : (moisturePercent ?? this.moisturePercent),
      crudeFatPercent: clearFat
          ? null
          : (crudeFatPercent ?? this.crudeFatPercent),
      crudeFiberPercent: clearFiber
          ? null
          : (crudeFiberPercent ?? this.crudeFiberPercent),
      weightGrams: clearWeight ? null : (weightGrams ?? this.weightGrams),
      price: clearPrice ? null : (price ?? this.price),
      currencySymbol: currencySymbol ?? this.currencySymbol,
      ingredients: ingredients ?? this.ingredients,
      rawLabelText: rawLabelText ?? this.rawLabelText,
      source: source ?? this.source,
      ocrAvailable: ocrAvailable ?? this.ocrAvailable,
      imagePath: clearImagePath ? null : (imagePath ?? this.imagePath),
      associatedPetId: clearAssociatedPet
          ? null
          : (associatedPetId ?? this.associatedPetId),
      notes: notes ?? this.notes,
      isSaved: isSaved ?? this.isSaved,
      scannedAt: scannedAt ?? this.scannedAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'brand': brand,
    'name': name,
    'species': species?.name,
    'product_type': productType.name,
    'life_stages': lifeStages.map((e) => e.name).join('|'),
    'adequacy_statement': adequacyStatement,
    'crude_protein': crudeProteinPercent,
    'moisture': moisturePercent,
    'crude_fat': crudeFatPercent,
    'crude_fiber': crudeFiberPercent,
    'weight_grams': weightGrams,
    'price': price,
    'currency_symbol': currencySymbol,
    'ingredients': ingredients.join('|'),
    'raw_label_text': rawLabelText,
    'source': source.name,
    'ocr_available': ocrAvailable ? 1 : 0,
    'image_path': imagePath,
    'associated_pet_id': associatedPetId,
    'notes': notes,
    'is_saved': isSaved ? 1 : 0,
    'scanned_at': scannedAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  factory PetFoodProduct.fromMap(Map<String, Object?> map) {
    final stagesRaw = (map['life_stages'] as String?) ?? '';
    final ingredientsRaw = (map['ingredients'] as String?) ?? '';
    return PetFoodProduct(
      id: map['id'] as String,
      brand: (map['brand'] as String?) ?? '',
      name: (map['name'] as String?) ?? '',
      species: PetSpecies.tryParse(map['species'] as String?),
      productType: ProductType.tryParse(map['product_type'] as String?),
      lifeStages: stagesRaw
          .split('|')
          .map(LifeStage.tryParse)
          .whereType<LifeStage>()
          .toList(),
      adequacyStatement: (map['adequacy_statement'] as String?) ?? '',
      crudeProteinPercent: (map['crude_protein'] as num?)?.toDouble(),
      moisturePercent: (map['moisture'] as num?)?.toDouble(),
      crudeFatPercent: (map['crude_fat'] as num?)?.toDouble(),
      crudeFiberPercent: (map['crude_fiber'] as num?)?.toDouble(),
      weightGrams: (map['weight_grams'] as num?)?.toDouble(),
      price: (map['price'] as num?)?.toDouble(),
      currencySymbol: (map['currency_symbol'] as String?) ?? '₹',
      ingredients: ingredientsRaw
          .split('|')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(),
      rawLabelText: (map['raw_label_text'] as String?) ?? '',
      source: ScanSource.tryParse(map['source'] as String?),
      ocrAvailable: (map['ocr_available'] as int? ?? 0) == 1,
      imagePath: map['image_path'] as String?,
      associatedPetId: map['associated_pet_id'] as String?,
      notes: (map['notes'] as String?) ?? '',
      isSaved: (map['is_saved'] as int? ?? 1) == 1,
      scannedAt:
          DateTime.tryParse((map['scanned_at'] as String?) ?? '') ??
          DateTime.now(),
      updatedAt:
          DateTime.tryParse((map['updated_at'] as String?) ?? '') ??
          DateTime.now(),
    );
  }
}
