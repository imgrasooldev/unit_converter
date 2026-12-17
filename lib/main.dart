import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_state.dart';
import 'screens/converter_screen.dart';
import 'screens/currency_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/tools_screen.dart';
import 'screens/weather_screen.dart';
import 'theme.dart';
import 'widgets/update_dialog.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(UnitConverterApp(state: AppState(prefs)));
}

class UnitConverterApp extends StatelessWidget {
  const UnitConverterApp({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: ListenableBuilder(
        listenable: state,
        builder: (context, _) => MaterialApp(
          title: 'Unit Converter',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(Brightness.light),
          darkTheme: buildTheme(Brightness.dark),
          themeMode: state.themeMode,
          builder: (context, child) => MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.15,
            child: child!,
          ),
          home: const HomeShell(),
        ),
      ),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onPause: () => AppScope.read(context).commitHistory(),
      onResume: () {
        _refreshOnlineTab(AppScope.read(context).tabIndex);
        _checkForUpdate();
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkForUpdate());
  }

  /// Offers a newer version from the Play Store, if the update file has one.
  Future<void> _checkForUpdate() async {
    final updates = AppScope.read(context).updates;
    final info = await updates.check();
    if (info != null && mounted) {
      await showUpdateDialog(context, info, updates);
    }
  }

  /// Downloads fresh data when an online tab is shown.
  void _refreshOnlineTab(int index) {
    final state = AppScope.read(context);
    if (index == HomeTab.currency) {
      state.currency.refresh();
    } else if (index == HomeTab.weather) {
      state.weather.refresh();
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Scaffold(
      body: IndexedStack(
        index: state.tabIndex,
        children: [
          for (final (index, screen) in const [
            ConverterScreen(),
            CurrencyScreen(),
            WeatherScreen(),
            ToolsScreen(),
            SettingsScreen(),
          ].indexed)
            TickerMode(enabled: index == state.tabIndex, child: screen),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: state.tabIndex,
        onDestinationSelected: (index) {
          state.tap();
          state.selectTab(index);
          _refreshOnlineTab(index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.swap_horiz_rounded),
            selectedIcon: Icon(Icons.swap_horizontal_circle_rounded),
            label: 'Convert',
          ),
          NavigationDestination(
            icon: Icon(Icons.currency_exchange_rounded),
            label: 'Currency',
          ),
          NavigationDestination(
            icon: Icon(Icons.wb_cloudy_outlined),
            selectedIcon: Icon(Icons.wb_cloudy_rounded),
            label: 'Weather',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_rounded),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'Tools',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

/// Bottom navigation tab positions.
abstract final class HomeTab {
  static const convert = 0;
  static const currency = 1;
  static const weather = 2;
  static const tools = 3;
  static const settings = 4;
}
