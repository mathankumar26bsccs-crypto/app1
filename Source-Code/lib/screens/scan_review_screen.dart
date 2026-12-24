import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/enums.dart';
import '../models/pet_food_product.dart';
import '../services/label_parser.dart';
import '../state/app_state.dart';
import '../widgets/concern_tile.dart';
import 'product_detail_screen.dart';

class ScanReviewScreen extends StatefulWidget {
  const ScanReviewScreen({
    super.key,
    required this.parsed,
    required this.rawLabelText,
    required this.source,
    required this.ocrAvailable,
    this.imagePath,
    this.notice,
    this.existingProduct,
  });

  final ParsedLabelData parsed;
  final String rawLabelText;
  final ScanSource source;
  final bool ocrAvailable;
  final String? imagePath;
  final String? notice;
  final PetFoodProduct? existingProduct;

  @override
  State<ScanReviewScreen> createState() => _ScanReviewScreenState();
}

class _ScanReviewScreenState extends State<ScanReviewScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _brandCtrl;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _proteinCtrl;
  late final TextEditingController _moistureCtrl;
  late final TextEditingController _fatCtrl;
  late final TextEditingController _fiberCtrl;
  late final TextEditingController _weightGramsCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _adequacyCtrl;
  late final TextEditingController _ingredientsCtrl;
  late final TextEditingController _notesCtrl;

  PetSpecies? _species;
  ProductType _productType = ProductType.unknown;
  Set<LifeStage> _lifeStages = {};
  late String _currency;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existingProduct;
    final p = widget.parsed;

    _brandCtrl = TextEditingController(text: e?.brand ?? p.brand);
    _nameCtrl = TextEditingController(text: e?.name ?? p.name);
    _proteinCtrl = TextEditingController(
      text: _fmtNum(e?.crudeProteinPercent ?? p.crudeProteinPercent),
    );
    _moistureCtrl = TextEditingController(
      text: _fmtNum(e?.moisturePercent ?? p.moisturePercent),
    );
    _fatCtrl = TextEditingController(
      text: _fmtNum(e?.crudeFatPercent ?? p.crudeFatPercent),
    );
    _fiberCtrl = TextEditingController(
      text: _fmtNum(e?.crudeFiberPercent ?? p.crudeFiberPercent),
    );
    _weightGramsCtrl = TextEditingController(
      text: _fmtNum(e?.weightGrams ?? p.weightGrams),
    );
    _priceCtrl = TextEditingController(text: _fmtNum(e?.price ?? p.price));
    _adequacyCtrl = TextEditingController(
      text: e?.adequacyStatement ?? p.adequacyStatement,
    );
    _ingredientsCtrl = TextEditingController(
      text: (e?.ingredients ?? p.ingredients).join(', '),
    );
    _notesCtrl = TextEditingController(text: e?.notes ?? '');

    _species = e?.species ?? p.species;
    _productType = e?.productType ?? p.productType;
    _lifeStages = Set.of(e?.lifeStages ?? p.lifeStages);
    _currency = e?.currencySymbol ?? p.currencySymbol;
  }

  String _fmtNum(double? v) {
    if (v == null) return '';
    return v % 1 == 0 ? v.toStringAsFixed(0) : v.toStringAsFixed(2);
  }

  @override
  void dispose() {
    _brandCtrl.dispose();
    _nameCtrl.dispose();
    _proteinCtrl.dispose();
    _moistureCtrl.dispose();
    _fatCtrl.dispose();
    _fiberCtrl.dispose();
    _weightGramsCtrl.dispose();
    _priceCtrl.dispose();
    _adequacyCtrl.dispose();
    _ingredientsCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  double? _parseOpt(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    return double.tryParse(trimmed);
  }

  PetFoodProduct _buildDraft() {
    final now = DateTime.now();
    return PetFoodProduct(
      id: widget.existingProduct?.id ?? '',
      brand: _brandCtrl.text.trim(),
      name: _nameCtrl.text.trim(),
      species: _species,
      productType: _productType,
      lifeStages: _lifeStages.toList(),
      adequacyStatement: _adequacyCtrl.text.trim(),
      crudeProteinPercent: _parseOpt(_proteinCtrl.text),
      moisturePercent: _parseOpt(_moistureCtrl.text),
      crudeFatPercent: _parseOpt(_fatCtrl.text),
      crudeFiberPercent: _parseOpt(_fiberCtrl.text),
      weightGrams: _parseOpt(_weightGramsCtrl.text),
      price: _parseOpt(_priceCtrl.text),
      currencySymbol: _currency,
      ingredients: LabelParser.splitIngredients(_ingredientsCtrl.text),
      rawLabelText: widget.rawLabelText,
      source: widget.existingProduct?.source ?? widget.source,
      ocrAvailable: widget.existingProduct?.ocrAvailable ?? widget.ocrAvailable,
      imagePath: widget.existingProduct?.imagePath ?? widget.imagePath,
      notes: _notesCtrl.text.trim(),
      scannedAt: widget.existingProduct?.scannedAt ?? now,
      updatedAt: now,
    );
  }

  Future<void> _save({bool openDetail = true}) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final draft = _buildDraft();
    final state = context.read<AppState>();
    final saved = await state.saveProduct(
      draft,
      logScanRecord: widget.existingProduct == null,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (openDetail) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ProductDetailScreen(productId: saved.id),
        ),
      );
    } else {
      Navigator.of(context).pop(saved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final preview = _buildDraft();
    final liveAssessment = state.assess(preview);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.existingProduct == null
              ? 'Review & Confirm Label'
              : 'Edit Food Product',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            if (widget.notice != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.tertiaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  widget.notice!,
                  style: TextStyle(color: scheme.onTertiaryContainer),
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (widget.parsed.ambiguousFields.isNotEmpty &&
                widget.existingProduct == null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Please confirm missing or ambiguous details:',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.parsed.ambiguousFields.join(' • '),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],

            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _brandCtrl,
                    decoration: const InputDecoration(labelText: 'Brand'),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Product name *',
                    ),
                    validator: (v) {
                      if ((v?.trim().isEmpty ?? true) &&
                          _brandCtrl.text.trim().isEmpty) {
                        return 'Enter name or brand';
                      }
                      return null;
                    },
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            Text('Target species', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Dog'),
                  selected: _species == PetSpecies.dog,
                  onSelected: (_) => setState(() => _species = PetSpecies.dog),
                ),
                ChoiceChip(
                  label: const Text('Cat'),
                  selected: _species == PetSpecies.cat,
                  onSelected: (_) => setState(() => _species = PetSpecies.cat),
                ),
                ChoiceChip(
                  label: const Text('Unspecified'),
                  selected: _species == null,
                  onSelected: (_) => setState(() => _species = null),
                ),
              ],
            ),
            const SizedBox(height: 12),

            DropdownButtonFormField<ProductType>(
              initialValue: _productType,
              decoration: const InputDecoration(labelText: 'Product type'),
              items: ProductType.values
                  .map(
                    (t) => DropdownMenuItem(value: t, child: Text(t.label)),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _productType = v);
              },
            ),
            const SizedBox(height: 12),

            Text('Life stage(s)', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final stage in LifeStage.values)
                  FilterChip(
                    label: Text(stage.label),
                    selected: _lifeStages.contains(stage),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _lifeStages.add(stage);
                        } else {
                          _lifeStages.remove(stage);
                        }
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _adequacyCtrl,
              decoration: const InputDecoration(
                labelText: 'Nutritional adequacy statement',
                hintText: 'e.g., Complete and balanced for adult dogs',
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 14),

            Text(
              'Guaranteed analysis & price (leave blank if unknown)',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _proteinCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Crude protein (%)',
                    ),
                    validator: _validatePercent,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _moistureCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(labelText: 'Moisture (%)'),
                    validator: _validatePercent,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _fatCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Crude fat (%)',
                    ),
                    validator: _validatePercent,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _fiberCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Crude fiber (%)',
                    ),
                    validator: _validatePercent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _weightGramsCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Net weight (g)',
                      helperText: '1 kg = 1000 g',
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return null;
                      final num = double.tryParse(v.trim());
                      if (num == null || num <= 0) return 'Enter > 0';
                      return null;
                    },
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _priceCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Price ($_currency)',
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return null;
                      final num = double.tryParse(v.trim());
                      if (num == null || num < 0) return 'Invalid price';
                      return null;
                    },
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            TextFormField(
              controller: _ingredientsCtrl,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Ingredients (comma-separated)',
                alignLabelWithHint: true,
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _notesCtrl,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Notes (optional)'),
            ),
            const SizedBox(height: 16),

            // Live ingredient concern preview
            Text(
              'Live screening preview (${liveAssessment.concerns.length} flag(s))',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            if (liveAssessment.concerns.isEmpty)
              Text(
                preview.ingredients.isEmpty
                    ? 'Add ingredients above to preview checks.'
                    : 'No rules triggered in our offline reference library.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              )
            else
              for (final match in liveAssessment.concerns)
                ConcernTile(match: match),

            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _saving ? null : () => _save(openDetail: true),
              icon: const Icon(Icons.save_outlined),
              label: Text(
                widget.existingProduct == null
                    ? 'Save & View Assessment'
                    : 'Save Changes',
              ),
            ),
          ],
        ),
      ),
    );
  }

  String? _validatePercent(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    final num = double.tryParse(v.trim());
    if (num == null || num < 0 || num > 100) return '0–100';
    return null;
  }
}
