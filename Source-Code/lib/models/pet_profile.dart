import 'enums.dart';

class PetProfile {
  const PetProfile({
    required this.id,
    required this.name,
    required this.species,
    required this.lifeStage,
    this.ageMonths,
    this.weightKg,
    this.ownerSensitivities = const [],
    this.notes = '',
    this.isActive = false,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final PetSpecies species;
  final LifeStage lifeStage;
  final int? ageMonths;
  final double? weightKg;

  /// Owner-reported ingredient sensitivities (NOT veterinary diagnoses).
  final List<String> ownerSensitivities;
  final String notes;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get ageSummary {
    if (ageMonths == null) return lifeStage.label;
    final years = ageMonths! ~/ 12;
    final months = ageMonths! % 12;
    if (years == 0) return '$months mo • ${lifeStage.label}';
    if (months == 0) return '$years yr • ${lifeStage.label}';
    return '$years yr $months mo • ${lifeStage.label}';
  }

  PetProfile copyWith({
    String? id,
    String? name,
    PetSpecies? species,
    LifeStage? lifeStage,
    int? ageMonths,
    bool clearAge = false,
    double? weightKg,
    bool clearWeight = false,
    List<String>? ownerSensitivities,
    String? notes,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PetProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      species: species ?? this.species,
      lifeStage: lifeStage ?? this.lifeStage,
      ageMonths: clearAge ? null : (ageMonths ?? this.ageMonths),
      weightKg: clearWeight ? null : (weightKg ?? this.weightKg),
      ownerSensitivities: ownerSensitivities ?? this.ownerSensitivities,
      notes: notes ?? this.notes,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'name': name,
    'species': species.name,
    'life_stage': lifeStage.name,
    'age_months': ageMonths,
    'weight_kg': weightKg,
    'owner_sensitivities': ownerSensitivities.join('|'),
    'notes': notes,
    'is_active': isActive ? 1 : 0,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  factory PetProfile.fromMap(Map<String, Object?> map) {
    final sensRaw = (map['owner_sensitivities'] as String?) ?? '';
    return PetProfile(
      id: map['id'] as String,
      name: map['name'] as String,
      species: PetSpecies.tryParse(map['species'] as String?) ?? PetSpecies.dog,
      lifeStage:
          LifeStage.tryParse(map['life_stage'] as String?) ?? LifeStage.adult,
      ageMonths: map['age_months'] as int?,
      weightKg: (map['weight_kg'] as num?)?.toDouble(),
      ownerSensitivities: sensRaw
          .split('|')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(),
      notes: (map['notes'] as String?) ?? '',
      isActive: (map['is_active'] as int? ?? 0) == 1,
      createdAt:
          DateTime.tryParse((map['created_at'] as String?) ?? '') ??
          DateTime.now(),
      updatedAt:
          DateTime.tryParse((map['updated_at'] as String?) ?? '') ??
          DateTime.now(),
    );
  }
}
