import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'db/app_database.dart';
import 'services/preferences_service.dart';
import 'state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repo = await openAppRepository();
  final prefs = await PreferencesService.load();
  final appState = AppState(repository: repo, preferences: prefs);
  await appState.initialize();

  runApp(
    ChangeNotifierProvider.value(
      value: appState,
      child: const PetFoodScannerApp(),
    ),
  );
}
