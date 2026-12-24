import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/education_content.dart';
import '../data/ingredient_rules.dart';
import '../models/enums.dart';
import '../state/app_state.dart';
import 'pet_editor_sheet.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings & Learn')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          // Pet profiles section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Pet profiles',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              TextButton.icon(
                onPressed: () => showPetEditorSheet(context),
                icon: const Icon(Icons.add),
                label: const Text('Add pet'),
              ),
            ],
          ),
          if (state.pets.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Text(
                  'No pets added yet. Create a dog or cat profile to check life-stage fit and highlight owner-reported sensitivities.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            )
          else
            for (final pet in state.pets)
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: pet.isActive
                        ? scheme.primary
                        : scheme.surfaceContainerHighest,
                    foregroundColor: pet.isActive
                        ? scheme.onPrimary
                        : scheme.onSurfaceVariant,
                    child: Icon(
                      pet.species == PetSpecies.cat
                          ? Icons.pets
                          : Icons.pets_outlined,
                    ),
                  ),
                  title: Text(pet.name),
                  subtitle: Text(
                    '${pet.species.label} • ${pet.ageSummary}'
                    '${pet.ownerSensitivities.isEmpty ? '' : '\nOwner-reported sensitivities: ${pet.ownerSensitivities.join(', ')}'}',
                  ),
                  isThreeLine: pet.ownerSensitivities.isNotEmpty,
                  onTap: () => state.selectActivePet(pet.id),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'active') state.selectActivePet(pet.id);
                      if (value == 'edit') {
                        showPetEditorSheet(context, existing: pet);
                      }
                      if (value == 'delete') state.deletePet(pet.id);
                    },
                    itemBuilder: (_) => [
                      if (!pet.isActive)
                        const PopupMenuItem(
                          value: 'active',
                          child: Text('Set active'),
                        ),
                      const PopupMenuItem(value: 'edit', child: Text('Edit')),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Text('Delete'),
                      ),
                    ],
                  ),
                ),
              ),
          const SizedBox(height: 18),

          // Appearance & Currency
          Text(
            'Preferences',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.palette_outlined),
                  title: const Text('Theme'),
                  trailing: DropdownButton<ThemeMode>(
                    value: state.themeMode,
                    underline: const SizedBox.shrink(),
                    onChanged: (mode) {
                      if (mode != null) state.setThemeMode(mode);
                    },
                    items: const [
                      DropdownMenuItem(
                        value: ThemeMode.system,
                        child: Text('System'),
                      ),
                      DropdownMenuItem(
                        value: ThemeMode.light,
                        child: Text('Light'),
                      ),
                      DropdownMenuItem(
                        value: ThemeMode.dark,
                        child: Text('Dark'),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.currency_exchange),
                  title: const Text('Default currency'),
                  trailing: DropdownButton<String>(
                    value: state.currencySymbol,
                    underline: const SizedBox.shrink(),
                    onChanged: (sym) {
                      if (sym != null) state.setCurrencySymbol(sym);
                    },
                    items: const [
                      DropdownMenuItem(value: '₹', child: Text('₹ INR')),
                      DropdownMenuItem(value: r'$', child: Text(r'$ USD')),
                      DropdownMenuItem(value: '€', child: Text('€ EUR')),
                      DropdownMenuItem(value: '£', child: Text('£ GBP')),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Pet Nutrition Education
          Text(
            'Pet nutrition guide',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          for (final topic in EducationContent.topics)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ExpansionTile(
                title: Text(
                  topic.title,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                subtitle: Text(
                  topic.summary,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                children: [Text(topic.details)],
              ),
            ),
          const SizedBox(height: 18),

          // Reference library metadata
          Text(
            'Ingredient reference library',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.library_books_outlined),
              title: Text(
                'Version ${IngredientRuleLibrary.version} (${IngredientRuleLibrary.rules.length} rules)',
              ),
              subtitle: const Text(
                'Includes references to FDA, ASPCA, AAFCO, and WSAVA guidance. Entries marked "Demo reference" are contextual notes only.',
              ),
              onTap: () => _showRuleLibraryDialog(context),
            ),
          ),
          const SizedBox(height: 18),

          // Privacy & local storage controls
          Text(
            'Privacy & local data',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                const ListTile(
                  leading: Icon(Icons.lock_outline),
                  title: Text('Stored locally on your device'),
                  subtitle: Text(
                    'No account, cloud sync, or external upload is required. Camera & gallery permissions are used only when you scan or select a label photo.',
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.data_object),
                  title: const Text('Preview JSON export'),
                  onTap: () => showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Local Data (JSON)'),
                      content: SizedBox(
                        width: double.maxFinite,
                        child: SingleChildScrollView(
                          child: SelectableText(
                            state.exportJsonSummary(),
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('Close'),
                        ),
                      ],
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.delete_sweep_outlined),
                  title: const Text('Clear scan history'),
                  onTap: () => _confirmAction(
                    context,
                    title: 'Clear scan history?',
                    message:
                        'Deletes all saved food products and scan records from this device.',
                    onConfirm: state.clearAllHistory,
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.delete_forever, color: scheme.error),
                  title: Text(
                    'Delete all local data',
                    style: TextStyle(color: scheme.error),
                  ),
                  onTap: () => _confirmAction(
                    context,
                    title: 'Delete all local data?',
                    message:
                        'Deletes all pet profiles, saved food records, and shortlist entries.',
                    onConfirm: state.clearAllLocalData,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            EducationContent.veterinaryDisclaimer,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmAction(
    BuildContext context, {
    required String title,
    required String message,
    required Future<void> Function() onConfirm,
  }) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    if (ok == true) await onConfirm();
  }

  void _showRuleLibraryDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reference Library Sources'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final rule in IngredientRuleLibrary.rules)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${rule.name}${rule.isDemoData ? ' (Demo)' : ''}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        '${rule.sourceName} • Reviewed: ${rule.lastReviewed} • Evidence: ${rule.evidenceStrength.label}',
                        style: Theme.of(ctx).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
