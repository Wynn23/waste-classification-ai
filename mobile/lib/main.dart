import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'screens/home_screen.dart';
import 'screens/guide_screen.dart';
import 'screens/history_screen.dart';
import 'screens/settings_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Color(0xFF0B1120),
  ));
  runApp(const WasteAIApp());
}

class WasteAIApp extends StatelessWidget {
  const WasteAIApp({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryEmerald = Color(0xFF059669);
    const darkBg = Color(0xFF0B1120);
    const darkSurface = Color(0xFF111B2E);

    return MaterialApp(
      title: 'WasteAI Mobile',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: darkBg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryEmerald,
          brightness: Brightness.dark,
          primary: primaryEmerald,
          secondary: const Color(0xFF06B6D4),
          surface: darkSurface,
        ),
        textTheme: GoogleFonts.interTextTheme(
          ThemeData.dark().textTheme,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
          systemOverlayStyle: SystemUiOverlayStyle.light,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryEmerald,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            elevation: 4,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF1A2940),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.white.withAlpha(20)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.white.withAlpha(20)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: primaryEmerald, width: 1.5),
          ),
          labelStyle: const TextStyle(color: Color(0xFF94A3B8)),
          hintStyle: const TextStyle(color: Color(0xFF64748B)),
        ),
        dividerColor: Colors.white.withAlpha(12),
      ),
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
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF059669);

    final List<Widget> screens = [
      HomeScreen(
        onNavigateToHistory: () => _navigateToTab(2),
        onNavigateToGuide: () => _navigateToTab(1),
      ),
      const GuideScreen(),
      const HistoryScreen(),
      SettingsScreen(onStateChange: () => setState(() {})),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      extendBody: true,
      bottomNavigationBar: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        decoration: BoxDecoration(
          color: const Color(0xFF1A2940).withAlpha(230),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withAlpha(12)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(60),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
            BoxShadow(
              color: primaryColor.withAlpha(15),
              blurRadius: 30,
              spreadRadius: 2,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: NavigationBar(
            selectedIndex: _currentIndex,
            onDestinationSelected: _navigateToTab,
            indicatorColor: primaryColor.withAlpha(40),
            backgroundColor: Colors.transparent,
            elevation: 0,
            height: 68,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: [
              NavigationDestination(
                icon: Icon(Icons.camera_alt_outlined, color: Colors.white.withAlpha(120)),
                selectedIcon: const Icon(Icons.camera_alt, color: primaryColor),
                label: 'Pemindai',
              ),
              NavigationDestination(
                icon: Icon(Icons.menu_book_outlined, color: Colors.white.withAlpha(120)),
                selectedIcon: const Icon(Icons.menu_book, color: primaryColor),
                label: 'Panduan',
              ),
              NavigationDestination(
                icon: Icon(Icons.history_outlined, color: Colors.white.withAlpha(120)),
                selectedIcon: const Icon(Icons.history, color: primaryColor),
                label: 'Riwayat',
              ),
              NavigationDestination(
                icon: Icon(Icons.settings_outlined, color: Colors.white.withAlpha(120)),
                selectedIcon: const Icon(Icons.settings, color: primaryColor),
                label: 'Pengaturan',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
