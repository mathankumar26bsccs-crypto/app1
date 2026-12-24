import '../data/ingredient_rules.dart';
import '../models/enums.dart';
import '../models/ingredient_rule.dart';
import '../models/pet_profile.dart';

/// Matches confirmed ingredient entries against the versioned reference library
/// and optional owner-reported sensitivities.
class ConcernEngine {
  ConcernEngine._();

  static List<ConcernMatch> analyze({
    required List<String> ingredients,
    PetSpecies? species,
    PetProfile? activePet,
    List<IngredientRule> rules = IngredientRuleLibrary.rules,
  }) {
    final targetSpecies = activePet?.species ?? species;
    final matches = <ConcernMatch>[];
    final seenRuleIds = <String>{};
    final seenOwnerTerms = <String>{};

    // 1. Reference library matches (word-boundary matching)
    for (final rawIngredient in ingredients) {
      final normalized = rawIngredient.trim().toLowerCase();
      if (normalized.isEmpty) continue;

      for (final rule in rules) {
        if (seenRuleIds.contains(rule.id)) continue;
        if (rule.appliesTo != null &&
            targetSpecies != null &&
            rule.appliesTo != targetSpecies) {
          continue;
        }
        // If species is unknown and rule is species-specific, skip hard fail
        // unless we still want to flag cautiously.
        if (rule.appliesTo != null && targetSpecies == null) {
          continue;
        }

        final matchedTerm = _findSynonymMatch(normalized, rule.synonyms);
        if (matchedTerm != null) {
          seenRuleIds.add(rule.id);
          matches.add(
            ConcernMatch(
              matchedIngredient: rawIngredient.trim(),
              matchedTerm: matchedTerm,
              title: rule.name,
              severity: rule.severity,
              category: rule.category,
              explanation: rule.explanation,
              evidenceStrength: rule.evidenceStrength,
              sourceName: rule.sourceName,
              sourceUrl: rule.sourceUrl,
              isDemoData: rule.isDemoData,
              ruleId: rule.id,
            ),
          );
        }
      }

      // 2. Owner-reported sensitivities (explicitly labeled as owner preference)
      final sensitivities = activePet?.ownerSensitivities ?? const [];
      for (final pref in sensitivities) {
        final term = pref.trim().toLowerCase();
        if (term.isEmpty || seenOwnerTerms.contains(term)) continue;
        if (_containsWordOrPhrase(normalized, term)) {
          seenOwnerTerms.add(term);
          matches.add(
            ConcernMatch(
              matchedIngredient: rawIngredient.trim(),
              matchedTerm: pref.trim(),
              title: 'Matches owner-reported sensitivity: ${pref.trim()}',
              severity: ConcernSeverity.medium,
              category: ConcernCategory.ownerSensitivity,
              explanation:
                  'Added in ${activePet!.name}\'s profile as an owner-reported preference (not a veterinary diagnosis).',
              evidenceStrength: EvidenceStrength.limited,
              sourceName: 'Owner-reported pet profile',
              isOwnerReported: true,
            ),
          );
        }
      }
    }

    matches.sort((a, b) => a.severity.index.compareTo(b.severity.index));
    return matches;
  }

  static String? _findSynonymMatch(String ingredient, List<String> synonyms) {
    for (final syn in synonyms) {
      final cleaned = syn.trim().toLowerCase();
      if (cleaned.isEmpty) continue;
      if (_containsWordOrPhrase(ingredient, cleaned)) return syn;
    }
    return null;
  }

  static bool _containsWordOrPhrase(String text, String term) {
    final escaped = RegExp.escape(term);
    final regex = RegExp('(^|[^a-z0-9])$escaped([^a-z0-9]|\$)', caseSensitive: false);
    return regex.hasMatch(text);
  }
}
