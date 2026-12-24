import '../models/enums.dart';

class ParsedLabelData {
  const ParsedLabelData({
    this.brand = '',
    this.name = '',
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
    this.ambiguousFields = const [],
  });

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
  final List<String> ambiguousFields;
}

/// Pure Dart label parser that extracts structured fields from OCR or manual text.
/// Never invents missing values — returns `null` and records ambiguous fields.
class LabelParser {
  LabelParser._();

  static ParsedLabelData parse(String rawText, {String defaultCurrency = '₹'}) {
    final normalized = _normalizeText(rawText);
    if (normalized.isEmpty) {
      return ParsedLabelData(
        currencySymbol: defaultCurrency,
        ambiguousFields: const [
          'Product name',
          'Ingredients list',
          'Crude protein %',
          'Moisture %',
          'Species',
          'Life stage',
        ],
      );
    }

    final lines = normalized
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final firstLine = lines.isNotEmpty ? lines.first : '';
    final brandName = _splitBrandAndName(firstLine);

    final protein = _extractPercent(normalized, [
      r'crude\s+protein\s*(?:\(min\.?\)|min\.?)?\s*[:\-]?\s*(\d+(?:\.\d+)?)\s*%',
      r'\bprotein\s*(?:\(min\.?\)|min\.?)?\s*[:\-]?\s*(\d+(?:\.\d+)?)\s*%',
    ]);
    final moisture = _extractPercent(normalized, [
      r'moisture\s*(?:\(max\.?\)|max\.?)?\s*[:\-]?\s*(\d+(?:\.\d+)?)\s*%',
    ]);
    final fat = _extractPercent(normalized, [
      r'crude\s+fat\s*(?:\(min\.?\)|min\.?)?\s*[:\-]?\s*(\d+(?:\.\d+)?)\s*%',
      r'\bfat\s*(?:\(min\.?\)|min\.?)?\s*[:\-]?\s*(\d+(?:\.\d+)?)\s*%',
    ]);
    final fiber = _extractPercent(normalized, [
      r'crude\s+fib(?:er|re)\s*(?:\(max\.?\)|max\.?)?\s*[:\-]?\s*(\d+(?:\.\d+)?)\s*%',
      r'\bfib(?:er|re)\s*(?:\(max\.?\)|max\.?)?\s*[:\-]?\s*(\d+(?:\.\d+)?)\s*%',
    ]);

    final weightGrams = _extractWeightGrams(normalized);
    final priceResult = _extractPrice(normalized, defaultCurrency);
    final species = _detectSpecies(normalized);
    final lifeStages = _detectLifeStages(normalized);
    final productType = _detectProductType(normalized);
    final adequacy = _extractAdequacyStatement(normalized);
    final ingredients = _extractIngredients(normalized);

    final ambiguous = <String>[];
    if (brandName.brand.isEmpty && brandName.name.isEmpty) {
      ambiguous.add('Product name');
    }
    if (ingredients.isEmpty) ambiguous.add('Ingredients list');
    if (protein == null) ambiguous.add('Crude protein %');
    if (moisture == null) ambiguous.add('Moisture %');
    if (species == null) ambiguous.add('Species (dog/cat)');
    if (lifeStages.isEmpty) ambiguous.add('Life stage');
    if (productType == ProductType.unknown) ambiguous.add('Product type');
    if (weightGrams == null) ambiguous.add('Package weight');
    if (protein != null && moisture != null && protein + moisture > 100.5) {
      ambiguous.add('Protein + moisture exceeds 100% — please verify');
    }

    return ParsedLabelData(
      brand: brandName.brand,
      name: brandName.name,
      species: species,
      productType: productType,
      lifeStages: lifeStages,
      adequacyStatement: adequacy,
      crudeProteinPercent: protein,
      moisturePercent: moisture,
      crudeFatPercent: fat,
      crudeFiberPercent: fiber,
      weightGrams: weightGrams,
      price: priceResult.price,
      currencySymbol: priceResult.currency,
      ingredients: ingredients,
      ambiguousFields: ambiguous,
    );
  }

  static String _normalizeText(String input) {
    var text = input.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    // Fix common OCR artifacts around percent signs and colons.
    text = text.replaceAll(RegExp(r'\s+%'), '%');
    text = text.replaceAll(RegExp(r'[ \t]+'), ' ');
    return text.trim();
  }

  static ({String brand, String name}) _splitBrandAndName(String line) {
    if (line.isEmpty ||
        line.toLowerCase().startsWith('ingredients') ||
        line.toLowerCase().startsWith('guaranteed')) {
      return (brand: '', name: '');
    }
    final cleaned = line.replaceAll(RegExp(r'\s+'), ' ').trim();
    final parts = cleaned.split(' ');
    if (parts.length == 1) return (brand: '', name: parts.first);
    return (brand: parts.first, name: parts.skip(1).join(' '));
  }

  static double? _extractPercent(String text, List<String> patterns) {
    for (final pattern in patterns) {
      final match = RegExp(pattern, caseSensitive: false).firstMatch(text);
      if (match != null) {
        final value = double.tryParse(match.group(1) ?? '');
        if (value != null && value >= 0 && value <= 100) {
          return value;
        }
      }
    }
    return null;
  }

  /// Extracts package weight and normalizes `kg`, `g`, `lb`, `oz` to grams.
  static double? _extractWeightGrams(String text) {
    final regex = RegExp(
      r'(?:net\s*(?:wt\.?|weight)\s*[:\-]?\s*)?(\d+(?:\.\d+)?)\s*(kg|kilograms?|g|grams?|lbs?|pounds?|oz|ounces?)\b',
      caseSensitive: false,
    );
    final match = regex.firstMatch(text);
    if (match == null) return null;
    final val = double.tryParse(match.group(1) ?? '');
    if (val == null || val <= 0) return null;
    final unit = (match.group(2) ?? '').toLowerCase();
    if (unit.startsWith('kg') || unit.startsWith('kilo')) return val * 1000.0;
    if (unit.startsWith('lb') || unit.startsWith('pound')) {
      return val * 453.59237;
    }
    if (unit.startsWith('oz') || unit.startsWith('ounce')) return val * 28.3495;
    return val;
  }

  static ({double? price, String currency}) _extractPrice(
    String text,
    String defaultCurrency,
  ) {
    final patterns = [
      (symbol: '₹', re: r'(?:price|mrp|cost)?\s*[:\-]?\s*(?:₹|rs\.?|inr)\s*(\d+(?:[.,]\d{1,2})?)'),
      (symbol: r'$', re: r'(?:price|cost)?\s*[:\-]?\s*\$\s*(\d+(?:[.,]\d{1,2})?)'),
      (symbol: '€', re: r'(?:price|cost)?\s*[:\-]?\s*€\s*(\d+(?:[.,]\d{1,2})?)'),
      (symbol: '£', re: r'(?:price|cost)?\s*[:\-]?\s*£\s*(\d+(?:[.,]\d{1,2})?)'),
    ];
    for (final p in patterns) {
      final match = RegExp(p.re, caseSensitive: false).firstMatch(text);
      if (match != null) {
        final raw = (match.group(1) ?? '').replaceAll(',', '');
        final val = double.tryParse(raw);
        if (val != null && val >= 0) {
          return (price: val, currency: p.symbol);
        }
      }
    }
    return (price: null, currency: defaultCurrency);
  }

  static PetSpecies? _detectSpecies(String text) {
    final lower = text.toLowerCase();
    final hasDog = RegExp(r'\b(dog|dogs|canine|puppy|puppies)\b').hasMatch(lower);
    final hasCat = RegExp(r'\b(cat|cats|feline|kitten|kittens)\b').hasMatch(lower);
    if (hasDog && !hasCat) return PetSpecies.dog;
    if (hasCat && !hasDog) return PetSpecies.cat;
    return null;
  }

  static List<LifeStage> _detectLifeStages(String text) {
    final lower = text.toLowerCase();
    if (RegExp(r'all\s+life\s+stages?').hasMatch(lower)) {
      return const [LifeStage.all];
    }
    final stages = <LifeStage>{};
    if (RegExp(r'\b(puppy|puppies)\b').hasMatch(lower)) {
      stages.add(LifeStage.puppy);
    }
    if (RegExp(r'\b(kitten|kittens)\b').hasMatch(lower)) {
      stages.add(LifeStage.kitten);
    }
    if (RegExp(r'\badult\b').hasMatch(lower)) stages.add(LifeStage.adult);
    if (RegExp(r'\b(senior|mature)\b').hasMatch(lower)) {
      stages.add(LifeStage.senior);
    }
    return stages.toList();
  }

  static ProductType _detectProductType(String text) {
    final lower = text.toLowerCase();
    if (RegExp(
      r'intermittent|supplemental\s+feeding|treat\b|treats\b|snack\b',
    ).hasMatch(lower)) {
      return ProductType.treat;
    }
    if (RegExp(r'\bsupplement\b|\btopper\b').hasMatch(lower)) {
      return ProductType.supplement;
    }
    if (RegExp(
      r'complete\s+and\s+balanced|complete\s+food|nutritional\s+levels|aafco|fediaf',
    ).hasMatch(lower)) {
      return ProductType.completeDiet;
    }
    return ProductType.unknown;
  }

  static String _extractAdequacyStatement(String text) {
    for (final line in text.split('\n')) {
      final lower = line.toLowerCase();
      if (lower.contains('complete and balanced') ||
          lower.contains('nutritional levels') ||
          lower.contains('aafco') ||
          lower.contains('fediaf') ||
          lower.contains('intermittent') ||
          lower.contains('supplemental feeding')) {
        return line.trim();
      }
    }
    return '';
  }

  static List<String> _extractIngredients(String text) {
    final match = RegExp(
      r'(?:ingredients|composition)\s*[:\-]\s*(.+)',
      caseSensitive: false,
      dotAll: true,
    ).firstMatch(text);
    if (match == null) return const [];

    var section = match.group(1) ?? '';
    final stop = RegExp(
      r'\n\s*(?:guaranteed\s+analysis|analytical\s+constituents|feeding\s+guide|net\s*(?:wt|weight)|price|mrp|caloric|additives\s*:)',
      caseSensitive: false,
    ).firstMatch(section);
    if (stop != null) {
      section = section.substring(0, stop.start);
    }
    section = section.replaceAll('\n', ' ').trim();
    if (section.endsWith('.')) {
      section = section.substring(0, section.length - 1);
    }

    return splitIngredients(section);
  }

  static List<String> splitIngredients(String text) {
    final result = <String>[];
    final buffer = StringBuffer();
    int parenDepth = 0;

    for (var i = 0; i < text.length; i++) {
      final ch = text[i];
      if (ch == '(') parenDepth++;
      if (ch == ')' && parenDepth > 0) parenDepth--;
      if ((ch == ',' || ch == ';') && parenDepth == 0) {
        final item = buffer.toString().trim();
        if (item.isNotEmpty) result.add(item);
        buffer.clear();
      } else {
        buffer.write(ch);
      }
    }
    final last = buffer.toString().trim();
    if (last.isNotEmpty) result.add(last);
    return result;
  }
}
