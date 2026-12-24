import 'enums.dart';
import 'ingredient_rule.dart';

class AssessmentCheck {
  const AssessmentCheck({
    required this.title,
    required this.status,
    required this.headline,
    required this.explanation,
  });

  final String title;
  final CheckStatus status;
  final String headline;
  final String explanation;
}

class SuitabilityAssessment {
  const SuitabilityAssessment({
    required this.ingredientCheck,
    required this.speciesCheck,
    required this.lifeStageCheck,
    required this.overallLabel,
    required this.overallStatus,
    required this.concerns,
    required this.dataGaps,
    required this.evaluatedForPetName,
    required this.disclaimer,
  });

  final AssessmentCheck ingredientCheck;
  final AssessmentCheck speciesCheck;
  final AssessmentCheck lifeStageCheck;
  final String overallLabel;
  final CheckStatus overallStatus;
  final List<ConcernMatch> concerns;
  final List<String> dataGaps;
  final String? evaluatedForPetName;
  final String disclaimer;

  int countBySeverity(ConcernSeverity severity) =>
      concerns.where((c) => c.severity == severity).length;

  int get highCount => countBySeverity(ConcernSeverity.high);
  int get mediumCount => countBySeverity(ConcernSeverity.medium);
  int get lowCount => countBySeverity(ConcernSeverity.low);
}
