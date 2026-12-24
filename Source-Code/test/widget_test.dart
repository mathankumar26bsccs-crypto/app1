import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:petfood_scanner/app.dart';
import 'package:petfood_scanner/db/app_database.dart';
import 'package:petfood_scanner/state/app_state.dart';

void main() {
  testWidgets('renders 5-tab navigation shell and seeds demo data', (
    WidgetTester tester,
  ) async {
    final repo = InMemoryRepository();
    final state = AppState(repository: repo);
    await state.initialize();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: const PetFoodScannerApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('PetFood Scanner'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Scan'), findsOneWidget);
    expect(find.text('Compare'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);

    // Navigate to History tab
    await tester.tap(find.byIcon(Icons.history_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Saved History'), findsOneWidget);

    // Navigate to Compare tab
    await tester.tap(find.byIcon(Icons.compare_arrows_outlined));
    await tester.pumpAndSettle();
    expect(find.text('No products shortlisted'), findsOneWidget);

    // Navigate to Settings tab
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Settings & Learn'), findsOneWidget);
    expect(find.text('Pet nutrition guide'), findsOneWidget);
  });
}
