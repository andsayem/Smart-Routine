import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/glassmorphic_container.dart';
import '../widgets/glowing_background_blob.dart';
import 'category_selection_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, dynamic>> _slides = [
    {
      'icon': Icons.today_rounded,
      'title': 'Design Your Perfect Day',
      'desc': 'Curate personalized, highly detailed routines tailored to your lifestyle. Stay structured, focused, and stress-free.',
    },
    {
      'icon': Icons.local_fire_department_rounded,
      'title': 'Form Atomic Habits',
      'desc': 'Track healthy habits, build long-term consistency, and celebrate visual streaks with motivational achievements.',
    },
    {
      'icon': Icons.alarm_on_rounded,
      'title': 'Precision Alarms & Prayers',
      'desc': 'Never miss a beat with smart alarms. Perfect your Islamic prayer routine with precise offline astronomical time tables.',
    },
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(color: themeProvider.scaffoldBackground),
        child: Stack(
          children: [
            // Ambient design glows
            Positioned(
              top: -80,
              right: -80,
              child: GlowingBackgroundBlob(
                width: 280,
                height: 280,
                color: themeProvider.primaryGradient[0].withOpacity(0.12),
                blurRadius: 70,
              ),
            ),
            Positioned(
              bottom: -80,
              left: -80,
              child: GlowingBackgroundBlob(
                width: 280,
                height: 280,
                color: themeProvider.accentGradient[0].withOpacity(0.12),
                blurRadius: 70,
              ),
            ),

            // Page Viewer
            SafeArea(
              child: Column(
                children: [
                  // Skip Button
                  Align(
                    alignment: Alignment.topRight,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 16.0, top: 8.0),
                      child: TextButton(
                        onPressed: _goToCategorySelection,
                        child: Text(
                          "Skip",
                          style: TextStyle(
                            fontFamily: 'Outfit',
                            fontSize: 16,
                            color: themeProvider.textColor.withOpacity(0.6),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Slides Content
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      onPageChanged: (index) {
                        setState(() {
                          _currentPage = index;
                        });
                      },
                      itemCount: _slides.length,
                      itemBuilder: (context, index) {
                        final slide = _slides[index];

                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Glassmorphic Glowing Icon Sphere
                              GlassmorphicContainer(
                                borderRadius: 40.0,
                                padding: const EdgeInsets.all(32.0),
                                hasGlow: true,
                                child: Icon(
                                  slide['icon'] as IconData,
                                  color: Colors.white,
                                  size: 70,
                                ),
                              ),
                              const SizedBox(height: 50.0),

                              // Text Panel
                              Text(
                                slide['title'] as String,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Outfit',
                                  fontSize: 28.0,
                                  fontWeight: FontWeight.bold,
                                  color: themeProvider.textColor,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 16.0),
                              Text(
                                slide['desc'] as String,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 15.0,
                                  color: themeProvider.textSubtitleColor,
                                  height: 1.6,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),

                  // Bottom Page Navigation Bar
                  Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Slide Dot Indicators
                        Row(
                          children: List.generate(_slides.length, (index) {
                            final isCurrent = index == _currentPage;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 350),
                              margin: const EdgeInsets.only(right: 6.0),
                              width: isCurrent ? 24.0 : 8.0,
                              height: 8.0,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(4),
                                gradient: isCurrent
                                    ? LinearGradient(colors: themeProvider.primaryGradient)
                                    : null,
                                color: isCurrent
                                    ? null
                                    : themeProvider.textColor.withOpacity(0.15),
                              ),
                            );
                          }),
                        ),

                        // Action Button (Next / Get Started)
                        GestureDetector(
                          onTap: _onNextPressed,
                          child: GlassmorphicContainer(
                            borderRadius: 24.0,
                            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 14.0),
                            customGradient: themeProvider.primaryGradient,
                            child: Row(
                              children: [
                                Text(
                                  _currentPage == _slides.length - 1
                                      ? "Get Started"
                                      : "Next",
                                  style: const TextStyle(
                                    fontFamily: 'Outfit',
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Icon(
                                  Icons.arrow_forward_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onNextPressed() {
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _goToCategorySelection();
    }
  }

  void _goToCategorySelection() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => const CategorySelectionScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }
}
