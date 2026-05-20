import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/custom_bottom_nav.dart';
import '../widgets/success_celebration.dart';
import 'home_dashboard_screen.dart';
import 'habit_tracker_screen.dart';
import 'prayer_time_screen.dart';
import 'statistics_screen.dart';
import 'profile_settings_screen.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    HomeDashboardScreen(),
    HabitTrackerScreen(),
    PrayerTimeScreen(),
    StatisticsScreen(),
    ProfileSettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      // Keep background aligned with Dark/Light modes
      backgroundColor: themeProvider.scaffoldBackground,
      body: SuccessCelebration(
        child: Stack(
          children: [
            // Active view page
            IndexedStack(
              index: _currentIndex,
              children: _screens,
            ),

            // Floating Bottom Nav Bar aligned on top
            Align(
              alignment: Alignment.bottomCenter,
              child: CustomBottomNav(
                currentIndex: _currentIndex,
                onTap: (index) {
                  setState(() {
                    _currentIndex = index;
                  });
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
