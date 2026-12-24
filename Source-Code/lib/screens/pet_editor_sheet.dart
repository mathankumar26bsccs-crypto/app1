import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/enums.dart';
import '../models/pet_profile.dart';
import '../state/app_state.dart';

Future<void> showPetEditorSheet(
  BuildContext context, {
  PetProfile? existing,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _PetEditorSheet(existing: existing),
  );
}

class _PetEditorSheet extends StatefulWidget {
  const _PetEditorSheet({this.existing});
  final PetProfile? existing;

  @override
  State<_PetEditorSheet> createState() => _PetEditorSheetState();
}

class _PetEditorSheetState extends State<_PetEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _ageMonthsCtrl;
  late final TextEditingController _sensitivitiesCtrl;
  late PetSpecies _species;
  late LifeStage _lifeStage;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameCtrl = TextEditingController(text: e?.name ?? '');
    _ageMonthsCtrl = TextEditingController(
      text: e?.ageMonths?.toString() ?? '',
    );
    _sensitivitiesCtrl = TextEditingController(
      text: e?.ownerSensitivities.join(', ') ?? '',
    );
    _species = e?.species ?? PetSpecies.dog;
    _lifeStage = e?.lifeStage ?? LifeStage.adult;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ageMonthsCtrl.dispose();
    _sensitivitiesCtrl.dispose();
    super.dispose();
  }

  void _suggestStage() {
    final months = int.tryParse(_ageMonthsCtrl.text.trim());
    if (months != null && months >= 0) {
      setState(() => _lifeStage = LifeStage.suggestFor(_species, months));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        4,
        16,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.existing == null ? 'Add pet profile' : 'Edit pet profile',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Pet name *'),
                validator: (v) =>
                    (v?.trim().isEmpty ?? true) ? 'Enter a name' : null,
              ),
              const SizedBox(height: 12),
              SegmentedButton<PetSpecies>(
                segments: const [
                  ButtonSegment(
                    value: PetSpecies.dog,
                    label: Text('Dog'),
                    icon: Icon(Icons.pets_outlined),
                  ),
                  ButtonSegment(
                    value: PetSpecies.cat,
                    label: Text('Cat'),
                    icon: Icon(Icons.pets),
                  ),
                ],
                selected: {_species},
                onSelectionChanged: (set) {
                  setState(() => _species = set.first);
                  _suggestStage();
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _ageMonthsCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Age (months)',
                        helperText: 'Optional — suggests stage',
                      ),
                      onChanged: (_) => _suggestStage(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<LifeStage>(
                      initialValue: _lifeStage,
                      decoration: const InputDecoration(
                        labelText: 'Life stage',
                      ),
                      items: LifeStage.values
                          .map(
                            (s) => DropdownMenuItem(
                              value: s,
                              child: Text(s.label),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _lifeStage = v);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _sensitivitiesCtrl,
                decoration: const InputDecoration(
                  labelText: 'Owner-reported sensitivities (comma-separated)',
                  hintText: 'e.g., chicken, wheat, soy',
                  helperText:
                      'Preferences only — not a veterinary allergy diagnosis.',
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                icon: const Icon(Icons.check),
                label: Text(
                  widget.existing == null ? 'Save pet' : 'Update pet',
                ),
                onPressed: () async {
                  if (!_formKey.currentState!.validate()) return;
                  final sensitivities = _sensitivitiesCtrl.text
                      .split(',')
                      .map((e) => e.trim())
                      .where((e) => e.isNotEmpty)
                      .toList();
                  await context.read<AppState>().savePet(
                    id: widget.existing?.id,
                    name: _nameCtrl.text,
                    species: _species,
                    lifeStage: _lifeStage,
                    ageMonths: int.tryParse(_ageMonthsCtrl.text.trim()),
                    ownerSensitivities: sensitivities,
                    makeActive: true,
                  );
                  if (context.mounted) Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
