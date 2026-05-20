import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/routine_provider.dart';
import '../widgets/glowing_background_blob.dart';
import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 0.95, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _opacityAnimation = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _startTimeout();
  }

  void _startTimeout() {
    Timer(const Duration(milliseconds: 2800), () {
      final routineProvider = Provider.of<RoutineProvider>(context, listen: false);
      
      // If user has completed category onboarding, go straight to main screen.
      // We will create a general MainLayout view that holds bottom nav and swaps pages!
      if (routineProvider.isOnboardingCompleted) {
        Navigator.of(context).pushReplacementNamed('/main');
      } else {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => const OnboardingScreen(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
            transitionDuration: const Duration(milliseconds: 600),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          color: themeProvider.scaffoldBackground,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Ambient background glow circles
            Positioned(
              top: -100,
              left: -50,
              child: GlowingBackgroundBlob(
                width: 250,
                height: 250,
                color: themeProvider.primaryGradient[0].withOpacity(0.15),
                blurRadius: 70,
              ),
            ),
            Positioned(
              bottom: -50,
              right: -50,
              child: GlowingBackgroundBlob(
                width: 300,
                height: 300,
                color: themeProvider.accentGradient[0].withOpacity(0.12),
                blurRadius: 80,
              ),
            ),

            // Pulsing Logo & Name
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ScaleTransition(
                  scale: _scaleAnimation,
                  child: FadeTransition(
                    opacity: _opacityAnimation,
                    child: Container(
                      width: 110,
                      height: 110,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: themeProvider.primaryGradient,
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: themeProvider.primaryGradient[0].withOpacity(0.45),
                            blurRadius: 30,
                            spreadRadius: 2,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.insights_rounded,
                        color: Colors.white,
                        size: 55,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24.0),
                Text(
                  "Smart Routine",
                  style: TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 32.0,
                    fontWeight: FontWeight.bold,
                    color: themeProvider.textColor,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 8.0),
                Text(
                  "Elevate Your Day • Master Your Habits",
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14.0,
                    color: themeProvider.textSubtitleColor,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
