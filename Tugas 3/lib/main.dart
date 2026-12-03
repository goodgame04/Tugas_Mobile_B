import 'package:flutter/material.dart';

import 'screens/dashboard_screen.dart';
import 'screens/guide_screen.dart';
import 'screens/locations_screen.dart';
import 'screens/settings_screen.dart';
import 'state/air_scope_controller.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const AirScopeApp());
}

class AirScopeApp extends StatefulWidget {
  const AirScopeApp({super.key, this.controller});

  final AirScopeController? controller;

  @override
  State<AirScopeApp> createState() => _AirScopeAppState();
}

class _AirScopeAppState extends State<AirScopeApp> {
  late final AirScopeController _controller;
  late final bool _ownsController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? AirScopeController();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'AirScope',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme(),
          darkTheme: AppTheme.darkTheme(),
          themeMode: _controller.themeMode,
          home: Scaffold(
            body: SafeArea(
              child: IndexedStack(
                index: _currentIndex,
                children: [
                  DashboardScreen(
                    controller: _controller,
                    onOpenLocations: () => setState(() => _currentIndex = 1),
                  ),
                  LocationsScreen(
                    controller: _controller,
                    onCitySelected: () => setState(() => _currentIndex = 0),
                  ),
                  const GuideScreen(),
                  SettingsScreen(controller: _controller),
                ],
              ),
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _currentIndex,
              onDestinationSelected: (index) {
                setState(() => _currentIndex = index);
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard_rounded),
                  label: 'Beranda',
                ),
                NavigationDestination(
                  icon: Icon(Icons.location_city_outlined),
                  selectedIcon: Icon(Icons.location_city_rounded),
                  label: 'Lokasi',
                ),
                NavigationDestination(
                  icon: Icon(Icons.menu_book_outlined),
                  selectedIcon: Icon(Icons.menu_book_rounded),
                  label: 'Panduan',
                ),
                NavigationDestination(
                  icon: Icon(Icons.tune_outlined),
                  selectedIcon: Icon(Icons.tune_rounded),
                  label: 'Pengaturan',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
