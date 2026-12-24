import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'screens/compare_screen.dart';
import 'screens/history_screen.dart';
import 'screens/home_screen.dart';
import 'screens/scan_screen.dart';
import 'screens/settings_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

class PetFoodScannerApp extends StatelessWidget {
  const PetFoodScannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.select<AppState, ThemeMode>((s) => s.themeMode);
    return MaterialApp(
      title: 'PetFood Scanner',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      home: const _AppShell(),
    );
  }
}

class _AppShell extends StatelessWidget {
  const _AppShell();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    if (state.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    const pages = [
      HomeScreen(),
      ScanScreen(),
      CompareScreen(),
      HistoryScreen(),
      SettingsScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: state.currentTab,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: state.currentTab,
        onDestinationSelected: state.setTab,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          const NavigationDestination(
            icon: Icon(Icons.document_scanner_outlined),
            selectedIcon: Icon(Icons.document_scanner),
            label: 'Scan',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: state.compareIds.isNotEmpty,
              label: Text('${state.compareIds.length}'),
              child: const Icon(Icons.compare_arrows_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: state.compareIds.isNotEmpty,
              label: Text('${state.compareIds.length}'),
              child: const Icon(Icons.compare_arrows),
            ),
            label: 'Compare',
          ),
          const NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'History',
          ),
          const NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
