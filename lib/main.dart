import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/step_provider.dart';
import 'providers/theme_provider.dart';
import 'theme/app_theme.dart';
import 'views/dashboard_page.dart';
import 'views/history_page.dart';
import 'views/analytics_page.dart';
import 'views/profile_page.dart';
import 'widgets/error_boundary.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService().init();
  runApp(
    MintoErrorBoundary(
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider(create: (_) => StepProvider()),
        ],
        child: const MintoApp(),
      ),
    ),
  );
}

class MintoApp extends StatelessWidget {
  const MintoApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    
    return MaterialApp(
      title: 'Minto',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(themeProvider.accentColor),
      darkTheme: AppTheme.darkTheme(themeProvider.accentColor),
      themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: const MainScaffold(),
    );
  }
}

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const DashboardPage(),
    const HistoryPage(),
    const AnalyticsPage(),
    const ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return Scaffold(
      extendBody: true, // This allows the body to extend behind the bottom navigation bar
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: themeProvider.isDarkMode
                ? [
                    Colors.black,
                    Colors.black,
                    themeProvider.accentColor.withValues(alpha: 0.1),
                    Colors.black,
                  ]
                : [
                    Colors.white,
                    Colors.white,
                    themeProvider.accentColor.withValues(alpha: 0.1),
                    Colors.white,
                  ],
            stops: const [0.0, 0.3, 0.7, 1.0],
          ),
        ),
        child: IndexedStack(
          index: _selectedIndex,
          children: _pages,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        indicatorColor: themeProvider.accentColor.withValues(alpha: 0.1),
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.calendar_today_outlined), selectedIcon: Icon(Icons.calendar_today), label: 'History'),
          NavigationDestination(icon: Icon(Icons.bar_chart_outlined), selectedIcon: Icon(Icons.bar_chart), label: 'Analytics'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
