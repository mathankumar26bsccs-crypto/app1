enum PetSpecies {
  dog('Dog'),
  cat('Cat');

  const PetSpecies(this.label);
  final String label;

  static PetSpecies? tryParse(String? raw) {
    if (raw == null) return null;
    final lower = raw.trim().toLowerCase();
    if (lower == 'dog' || lower == 'dogs' || lower == 'canine') {
      return PetSpecies.dog;
    }
    if (lower == 'cat' || lower == 'cats' || lower == 'feline') {
      return PetSpecies.cat;
    }
    return null;
  }
}

enum LifeStage {
  puppy('Puppy'),
  kitten('Kitten'),
  adult('Adult'),
  senior('Senior'),
  all('All life stages');

  const LifeStage(this.label);
  final String label;

  static LifeStage? tryParse(String? raw) {
    if (raw == null) return null;
    final lower = raw.trim().toLowerCase();
    for (final v in LifeStage.values) {
      if (v.name == lower || v.label.toLowerCase() == lower) return v;
    }
    return null;
  }

  static LifeStage suggestFor(PetSpecies species, int ageMonths) {
    if (ageMonths < 12) {
      return species == PetSpecies.dog ? LifeStage.puppy : LifeStage.kitten;
    }
    if (species == PetSpecies.dog) {
      return ageMonths >= 84 ? LifeStage.senior : LifeStage.adult;
    }
    return ageMonths >= 120 ? LifeStage.senior : LifeStage.adult;
  }
}

enum ProductType {
  completeDiet('Complete & balanced diet'),
  treat('Treat / snack'),
  supplement('Supplement / topper'),
  unknown('Unspecified');

  const ProductType(this.label);
  final String label;

  static ProductType tryParse(String? raw) {
    if (raw == null) return ProductType.unknown;
    for (final v in ProductType.values) {
      if (v.name == raw.trim()) return v;
    }
    return ProductType.unknown;
  }
}

enum ScanSource {
  camera('Camera scan'),
  gallery('Gallery image'),
  manual('Manual entry'),
  sample('Sample demo label');

  const ScanSource(this.label);
  final String label;

  static ScanSource tryParse(String? raw) {
    if (raw == null) return ScanSource.manual;
    for (final v in ScanSource.values) {
      if (v.name == raw.trim()) return v;
    }
    return ScanSource.manual;
  }
}

enum ConcernSeverity {
  high('High'),
  medium('Caution'),
  low('Low'),
  info('Note');

  const ConcernSeverity(this.label);
  final String label;
}

enum ConcernCategory {
  knownHazard('Known hazard'),
  ownerSensitivity('Owner-reported sensitivity'),
  speciesSpecific('Species consideration'),
  uncertain('Uncertain / review'),
  additive('Additive context'),
  filler('Composition note');

  const ConcernCategory(this.label);
  final String label;
}

enum EvidenceStrength {
  strong('Strong'),
  moderate('Moderate'),
  limited('Limited'),
  demo('Demo reference');

  const EvidenceStrength(this.label);
  final String label;
}

enum CheckStatus {
  pass('Aligned'),
  caution('Needs review'),
  fail('Concern found'),
  insufficientData('Insufficient data');

  const CheckStatus(this.label);
  final String label;
}
