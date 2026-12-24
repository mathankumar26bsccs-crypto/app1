class EducationTopic {
  const EducationTopic({
    required this.title,
    required this.summary,
    required this.details,
  });

  final String title;
  final String summary;
  final String details;
}

class EducationContent {
  EducationContent._();

  static const String veterinaryDisclaimer =
      'PetFood Scanner is an educational label-reading tool, not veterinary advice. '
      'It cannot diagnose allergies, verify ingredient quality, or guarantee that a food '
      'is safe for your pet. Consult a qualified veterinarian for dietary or medical decisions.';

  static const List<EducationTopic> topics = [
    EducationTopic(
      title: 'Reading ingredient lists',
      summary: 'Ingredients are listed in descending order by weight before cooking.',
      details:
          'Fresh meats contain substantial water weight before processing. '
          'A food that lists "chicken" first is not automatically higher in protein than one listing "chicken meal" after a grain. '
          'Also remember that ingredient splitting (e.g., peas, pea starch, pea protein) can spread one ingredient family across several positions.',
    ),
    EducationTopic(
      title: 'Why protein % alone does not measure quality',
      summary: 'Digestibility, amino acid balance, and moisture all matter.',
      details:
          'Guaranteed analysis only shows minimum crude protein, not how digestible that protein is or its amino acid profile. '
          'Cats have higher taurine and arginine requirements than dogs. '
          'A lower-protein diet formulated for senior dogs or kidney support may be entirely appropriate when recommended by a vet.',
    ),
    EducationTopic(
      title: 'Moisture & dry-matter protein',
      summary: 'Compare wet and dry foods fairly using a dry-matter basis.',
      details:
          'Wet food typically has 75–82% moisture while dry kibble has 8–12%. '
          'Dry-matter protein (%) = (Crude Protein % ÷ (100 − Moisture %)) × 100. '
          'For example, a wet food with 11% protein and 78% moisture has 50% protein on a dry-matter basis — higher than most dry kibble! '
          'PetFood Scanner only calculates dry-matter protein when valid protein and moisture values are confirmed.',
    ),
    EducationTopic(
      title: 'Guaranteed analysis',
      summary: 'Shows minimums for protein/fat and maximums for fiber/moisture.',
      details:
          'Because values are guaranteed minimums or maximums (not exact lab averages), actual nutrient content can vary slightly. '
          'Check the full label for ash, calcium, phosphorus, and kcal/kg when evaluating specialized diets.',
    ),
    EducationTopic(
      title: 'Nutritional adequacy & life-stage labels',
      summary: 'Distinguish complete diets from treats and toppers.',
      details:
          'Complete & balanced diets state they meet nutritional levels (e.g., AAFCO/FEDIAF guidelines) for a specific life stage: '
          'growth (puppy/kitten), adult maintenance, or all life stages. '
          'Products labeled "for intermittent or supplemental feeding only" are treats or toppers and should not replace complete meals.',
    ),
    EducationTopic(
      title: 'Owner-reported sensitivities vs. allergies',
      summary: 'Label matching helps track preferences, not diagnose disease.',
      details:
          'True food allergies require a structured veterinary elimination diet trial to diagnose. '
          'Sensitivities you enter in a pet profile are treated as owner-reported preferences so matching ingredients are highlighted for easy review.',
    ),
  ];
}
