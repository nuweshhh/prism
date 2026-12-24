import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:home_widget/home_widget.dart';
import 'screens/attendance_screen.dart';
import 'screens/manage_screen.dart';
import 'screens/routine_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/tasks_screen.dart';
import 'services/notification_service.dart';
import 'services/widget_service.dart';
import 'state/prism_store.dart';
import 'theme/prism_theme.dart';
import 'widgets/liquid_glass.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
    ),
  );
  final store = PrismStore();
  await store.init();
  await NotificationService.instance.init();
  await HomeWidget.registerInteractivityCallback(prismWidgetCallback);
  await WidgetService.syncAll(store);
  runApp(PrismApp(store: store));
}

class PrismApp extends StatefulWidget {
  const PrismApp({super.key, required this.store});
  final PrismStore store;

  @override
  State<PrismApp> createState() => _PrismAppState();
}

class _PrismAppState extends State<PrismApp> {
  int _tabIndex = 0;

  static const _navItems = [
    GlassNavItem(
      label: 'Routine',
      icon: Icons.calendar_today_outlined,
      activeIcon: Icons.calendar_today_rounded,
    ),
    GlassNavItem(
      label: 'Attendance',
      icon: Icons.donut_large_outlined,
      activeIcon: Icons.donut_large_rounded,
    ),
    GlassNavItem(
      label: 'Tasks',
      icon: Icons.check_circle_outline_rounded,
      activeIcon: Icons.check_circle_rounded,
    ),
    GlassNavItem(
      label: 'Manage',
      icon: Icons.tune_outlined,
      activeIcon: Icons.tune_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final s = widget.store.settings;
        return MaterialApp(
          title: 'Prism',
          debugShowCheckedModeBanner: false,
          themeMode: s.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          theme: buildPrismTheme(s.themePreset, Brightness.light),
          darkTheme: buildPrismTheme(s.themePreset, Brightness.dark),
          home: Builder(
            builder: (context) => Scaffold(
              extendBody: true,
              body: AmbientBackground(
                child: IndexedStack(
                  index: _tabIndex,
                  children: [
                    SafeArea(
                      bottom: false,
                      child: RoutineScreen(
                        store: widget.store,
                        onOpenSettings: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => SettingsScreen(store: widget.store),
                          ),
                        ),
                      ),
                    ),
                    AttendanceScreen(store: widget.store),
                    TasksScreen(store: widget.store),
                    ManageScreen(store: widget.store),
                  ],
                ),
              ),
              bottomNavigationBar: GlassNavBar(
                items: _navItems,
                currentIndex: _tabIndex,
                onTap: (i) => setState(() => _tabIndex = i),
              ),
            ),
          ),
        );
      },
    );
  }
}