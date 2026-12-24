import 'enums.dart';

class IngredientRule {
  const IngredientRule({
    required this.id,
    required this.name,
    required this.synonyms,
    required this.severity,
    required this.category,
    required this.appliesTo,
    required this.evidenceStrength,
    required this.sourceName,
    required this.sourceUrl,
    required this.lastReviewed,
    required this.explanation,
    this.isDemoData = false,
  });

  final String id;
  final String name;
  final List<String> synonyms;
  final ConcernSeverity severity;
  final ConcernCategory category;

  /// `null` means applies to both dogs and cats.
  final PetSpecies? appliesTo;
  final EvidenceStrength evidenceStrength;
  final String sourceName;
  final String sourceUrl;
  final String lastReviewed;
  final String explanation;
  final bool isDemoData;
}

class ConcernMatch {
  const ConcernMatch({
    required this.matchedIngredient,
    required this.matchedTerm,
    required this.title,
    required this.severity,
    required this.category,
    required this.explanation,
    required this.evidenceStrength,
    required this.sourceName,
    this.sourceUrl = '',
    this.isOwnerReported = false,
    this.isDemoData = false,
    this.ruleId,
  });

  final String matchedIngredient;
  final String matchedTerm;
  final String title;
  final ConcernSeverity severity;
  final ConcernCategory category;
  final String explanation;
  final EvidenceStrength evidenceStrength;
  final String sourceName;
  final String sourceUrl;
  final bool isOwnerReported;
  final bool isDemoData;
  final String? ruleId;
}
