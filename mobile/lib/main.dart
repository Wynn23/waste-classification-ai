import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'data/datasources/auth_remote_data_source.dart';
import 'data/datasources/local_data_source.dart';
import 'data/datasources/waste_remote_data_source.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'data/repositories/settings_repository_impl.dart';
import 'data/repositories/waste_repository_impl.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/repositories/settings_repository.dart';
import 'domain/repositories/waste_repository.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/history_provider.dart';
import 'presentation/providers/scan_provider.dart';
import 'presentation/providers/settings_provider.dart';
import 'presentation/screens/guide_screen.dart';
import 'presentation/screens/history_screen.dart';
import 'presentation/screens/home_screen.dart';
import 'presentation/screens/settings_screen.dart';
import 'presentation/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemNavigationBarColor: AppColors.concrete,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));

  final localDataSource = LocalDataSource();
  final wasteRepository = WasteRepositoryImpl(
    WasteRemoteDataSource(localDataSource),
  );
  final authRepository = AuthRepositoryImpl(
    AuthRemoteDataSource(localDataSource),
    localDataSource,
  );
  final settingsRepository = SettingsRepositoryImpl(localDataSource);

  runApp(
    MultiProvider(
      providers: [
        Provider<WasteRepository>.value(value: wasteRepository),
        Provider<AuthRepository>.value(value: authRepository),
        Provider<SettingsRepository>.value(value: settingsRepository),
        ChangeNotifierProvider(create: (_) => ScanProvider(wasteRepository)),
        ChangeNotifierProvider(create: (_) => HistoryProvider(wasteRepository)),
        ChangeNotifierProvider(
          create: (_) => AuthProvider(authRepository)..loadSavedProfile(),
        ),
        ChangeNotifierProvider(
          create: (_) => SettingsProvider(settingsRepository, wasteRepository)
            ..load(),
        ),
      ],
      child: const WasteAIApp(),
    ),
  );
}

class WasteAIApp extends StatelessWidget {
  const WasteAIApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WasteAI',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const MainNavigationScreen(),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  void _navigateToTab(int index) {
    setState(() => _currentIndex = index);
    if (index == 0) {
      context.read<SettingsProvider>().refreshHealth();
    } else if (index == 2) {
      context.read<HistoryProvider>().load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(
        onNavigateToHistory: () => _navigateToTab(2),
        onNavigateToGuide: () => _navigateToTab(1),
      ),
      const GuideScreen(),
      const HistoryScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: screens),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          decoration: const BoxDecoration(
            color: AppColors.panel,
            border: Border(top: BorderSide(color: AppColors.ink, width: 2)),
          ),
          child: SizedBox(
            height: 64,
            child: Row(
              children: [
                _NavItem(
                  icon: Icons.camera_alt_outlined,
                  activeIcon: Icons.camera_alt,
                  label: 'Pemindai',
                  active: _currentIndex == 0,
                  onTap: () => _navigateToTab(0),
                ),
                _NavItem(
                  icon: Icons.menu_book_outlined,
                  activeIcon: Icons.menu_book,
                  label: 'Panduan',
                  active: _currentIndex == 1,
                  onTap: () => _navigateToTab(1),
                ),
                _NavItem(
                  icon: Icons.history_outlined,
                  activeIcon: Icons.history,
                  label: 'Riwayat',
                  active: _currentIndex == 2,
                  onTap: () => _navigateToTab(2),
                ),
                _NavItem(
                  icon: Icons.settings_outlined,
                  activeIcon: Icons.settings,
                  label: 'Pengaturan',
                  active: _currentIndex == 3,
                  onTap: () => _navigateToTab(3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.ink : AppColors.inkSoft;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        splashColor: AppColors.signal.withAlpha(50),
        highlightColor: AppColors.signal.withAlpha(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 30,
              height: 26,
              decoration: BoxDecoration(
                color: active ? AppColors.signal : Colors.transparent,
                border: Border.all(
                  color: active ? AppColors.ink : Colors.transparent,
                  width: 1.5,
                ),
              ),
              child: Icon(active ? activeIcon : icon, size: 18, color: color),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: appText(
                size: 10,
                weight: active ? FontWeight.w800 : FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
