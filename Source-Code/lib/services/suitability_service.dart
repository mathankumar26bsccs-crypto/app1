import '../data/education_content.dart';
import '../models/assessment_result.dart';
import '../models/enums.dart';
import '../models/pet_food_product.dart';
import '../models/pet_profile.dart';
import 'concern_engine.dart';

/// Produces a transparent, explainable suitability assessment with three
/// separate checks: ingredients, species, and life stage.
/// Never claims a food is "completely safe" based only on its ingredients.
class SuitabilityService {
  SuitabilityService._();

  static SuitabilityAssessment evaluate(
    PetFoodProduct product, {
    PetProfile? activePet,
  }) {
    final dataGaps = <String>[];
    if (product.ingredients.isEmpty) {
      dataGaps.add('Ingredient list is missing.');
    }
    if (product.species == null) {
      dataGaps.add('Target species (dog or cat) is not stated.');
    }
    if (product.lifeStages.isEmpty) {
      dataGaps.add('Life-stage statement is missing.');
    }
    if (product.productType == ProductType.unknown) {
      dataGaps.add(
        'Unclear whether this is a complete diet, treat, or supplement.',
      );
    }
    if (product.crudeProteinPercent == null) {
      dataGaps.add('Crude protein % is missing.');
    }
    if (product.moisturePercent == null) {
      dataGaps.add('Moisture % is missing (dry-matter protein unavailable).');
    }

    final concerns = ConcernEngine.analyze(
      ingredients: product.ingredients,
      species: product.species,
      activePet: activePet,
    );

    final ingredientCheck = _evaluateIngredients(product, concerns);
    final speciesCheck = _evaluateSpecies(product, activePet);
    final lifeStageCheck = _evaluateLifeStage(product, activePet);

    final statuses = [
      ingredientCheck.status,
      speciesCheck.status,
      lifeStageCheck.status,
    ];

    final CheckStatus overallStatus;
    final String overallLabel;
    if (statuses.contains(CheckStatus.fail)) {
      overallStatus = CheckStatus.fail;
      overallLabel = 'Concerns identified — review before feeding';
    } else if (statuses.contains(CheckStatus.insufficientData)) {
      overallStatus = CheckStatus.insufficientData;
      overallLabel = 'Insufficient data for full assessment';
    } else if (statuses.contains(CheckStatus.caution)) {
      overallStatus = CheckStatus.caution;
      overallLabel = 'Partial alignment — check noted trade-offs';
    } else {
      overallStatus = CheckStatus.pass;
      overallLabel = 'No flagged mismatches found (not a safety guarantee)';
    }

    return SuitabilityAssessment(
      ingredientCheck: ingredientCheck,
      speciesCheck: speciesCheck,
      lifeStageCheck: lifeStageCheck,
      overallLabel: overallLabel,
      overallStatus: overallStatus,
      concerns: concerns,
      dataGaps: dataGaps,
      evaluatedForPetName: activePet?.name,
      disclaimer: EducationContent.veterinaryDisclaimer,
    );
  }

  static AssessmentCheck _evaluateIngredients(
    PetFoodProduct product,
    List concerns,
  ) {
    if (product.ingredients.isEmpty) {
      return const AssessmentCheck(
        title: 'Ingredient Check',
        status: CheckStatus.insufficientData,
        headline: 'Ingredient list missing',
        explanation:
            'No confirmed ingredients were provided, so ingredient screening could not run.',
      );
    }

    final high = concerns.where((c) => c.severity == ConcernSeverity.high).length;
    final med = concerns
        .where((c) => c.severity == ConcernSeverity.medium)
        .length;
    final low = concerns.where((c) => c.severity == ConcernSeverity.low).length;

    if (high > 0) {
      return AssessmentCheck(
        title: 'Ingredient Check',
        status: CheckStatus.fail,
        headline: '$high high-priority concern(s) matched',
        explanation:
            'One or more listed ingredients match known hazards in the reference library. Review details below and consult a vet.',
      );
    }
    if (med > 0) {
      return AssessmentCheck(
        title: 'Ingredient Check',
        status: CheckStatus.caution,
        headline: '$med item(s) need review',
        explanation:
            'Includes owner-reported sensitivities, ambiguous ingredients, or additives worth reviewing against your pet\'s needs.',
      );
    }
    if (low > 0) {
      return AssessmentCheck(
        title: 'Ingredient Check',
        status: CheckStatus.caution,
        headline: '$low minor context note(s)',
        explanation:
            'No high-priority hazards matched. Minor contextual notes are listed below for transparency.',
      );
    }

    return const AssessmentCheck(
      title: 'Ingredient Check',
      status: CheckStatus.pass,
      headline: 'No listed rules triggered',
      explanation:
          'No ingredient matched our offline hazard or owner-sensitivity rules. Ingredient lists alone cannot confirm nutritional balance or safety.',
    );
  }

  static AssessmentCheck _evaluateSpecies(
    PetFoodProduct product,
    PetProfile? activePet,
  ) {
    if (product.species == null) {
      return const AssessmentCheck(
        title: 'Species Check',
        status: CheckStatus.insufficientData,
        headline: 'Species not stated',
        explanation:
            'The label does not clearly state whether this product is formulated for dogs or cats.',
      );
    }
    if (activePet == null) {
      return AssessmentCheck(
        title: 'Species Check',
        status: CheckStatus.pass,
        headline: 'Labeled for ${product.species!.label.toLowerCase()}s',
        explanation:
            'Select or create a pet profile to check species alignment automatically.',
      );
    }
    if (product.species != activePet.species) {
      return AssessmentCheck(
        title: 'Species Check',
        status: CheckStatus.fail,
        headline: 'Species mismatch',
        explanation:
            'This product is labeled for ${product.species!.label.toLowerCase()}s, but ${activePet.name} is a ${activePet.species.label.toLowerCase()}.',
      );
    }
    return AssessmentCheck(
      title: 'Species Check',
      status: CheckStatus.pass,
      headline: 'Matches ${activePet.species.label.toLowerCase()}',
      explanation:
          'Product species matches ${activePet.name}\'s profile (${activePet.species.label}).',
    );
  }

  static AssessmentCheck _evaluateLifeStage(
    PetFoodProduct product,
    PetProfile? activePet,
  ) {
    if (product.productType == ProductType.treat) {
      return const AssessmentCheck(
        title: 'Life-Stage & Adequacy Check',
        status: CheckStatus.caution,
        headline: 'Treat / snack — not a complete diet',
        explanation:
            'Labeled for intermittent or supplemental feeding only. Should not replace a complete and balanced main meal.',
      );
    }
    if (product.productType == ProductType.supplement) {
      return const AssessmentCheck(
        title: 'Life-Stage & Adequacy Check',
        status: CheckStatus.caution,
        headline: 'Supplement / topper',
        explanation:
            'Not a standalone complete diet. Check feeding guidance with your veterinarian.',
      );
    }
    if (product.lifeStages.isEmpty) {
      return const AssessmentCheck(
        title: 'Life-Stage & Adequacy Check',
        status: CheckStatus.insufficientData,
        headline: 'Life stage missing',
        explanation:
            'The label does not specify puppy/kitten, adult, senior, or all life stages.',
      );
    }
    if (activePet == null) {
      return AssessmentCheck(
        title: 'Life-Stage & Adequacy Check',
        status: CheckStatus.pass,
        headline: product.lifeStagesSummary,
        explanation:
            'Create a pet profile to verify whether this life stage matches your pet\'s age.',
      );
    }
    if (product.lifeStages.contains(activePet.lifeStage)) {
      return AssessmentCheck(
        title: 'Life-Stage & Adequacy Check',
        status: CheckStatus.pass,
        headline: 'Listed for ${activePet.lifeStage.label}',
        explanation:
            'Explicitly lists ${activePet.lifeStage.label.toLowerCase()}, matching ${activePet.name}\'s profile.',
      );
    }
    if (product.lifeStages.contains(LifeStage.all)) {
      return AssessmentCheck(
        title: 'Life-Stage & Adequacy Check',
        status: CheckStatus.caution,
        headline: 'All life stages',
        explanation:
            'Formulated for all life stages rather than specifically tailored to ${activePet.lifeStage.label.toLowerCase()} pets.',
      );
    }
    return AssessmentCheck(
      title: 'Life-Stage & Adequacy Check',
      status: CheckStatus.fail,
      headline: 'Stage mismatch (${product.lifeStagesSummary})',
      explanation:
          'Product lists ${product.lifeStagesSummary}, whereas ${activePet.name}\'s profile is set to ${activePet.lifeStage.label}.',
    );
  }
}
