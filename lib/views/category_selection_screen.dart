import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/routine_provider.dart';
import '../widgets/glassmorphic_container.dart';
import '../widgets/glowing_background_blob.dart';

class CategorySelectionScreen extends StatelessWidget {
  const CategorySelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final routineProvider = Provider.of<RoutineProvider>(context, listen: false);

    final List<Map<String, dynamic>> categories = [
      {
        'title': 'Student Routine',
        'desc': 'Boost concentration, study cycles, and organize assignments.',
        'icon': Icons.school_rounded,
        'gradient': [const Color(0xFF6A11CB), const Color(0xFF2575FC)],
      },
      {
        'title': 'Job Holder Routine',
        'desc': 'Balance high productivity, team syncs, and office goals.',
        'icon': Icons.business_center_rounded,
        'gradient': [const Color(0xFF373B44), const Color(0xFF4286f4)],
      },
      {
        'title': 'Business Routine',
        'desc': 'Lead operations, review metrics, and network strategically.',
        'icon': Icons.insights_rounded,
        'gradient': [const Color(0xFF11998e), const Color(0xFF38ef7d)],
      },
      {
        'title': 'Freelancer Routine',
        'desc': 'Adapt flexible creative schedules, client syncs, and routines.',
        'icon': Icons.laptop_mac_rounded,
        'gradient': [const Color(0xFFFF5F6D), const Color(0xFFFFC371)],
      },
      {
        'title': 'Gym Routine',
        'desc': 'Structure compounds lifting, HIIT finishers, and nutrition.',
        'icon': Icons.fitness_center_rounded,
        'gradient': [const Color(0xFFf857a6), const Color(0xFFff5858)],
      },
      {
        'title': 'Islamic Routine',
        'desc': 'Perfect 5 daily prayers, reading Quran, and daily Tasbih.',
        'icon': Icons.menu_book_rounded,
        'gradient': [const Color(0xFF00b09b), const Color(0xFF96c93d)],
      },
      {
        'title': 'Custom Routine',
        'desc': 'Design a fully unique routine completely from scratch.',
        'icon': Icons.settings_suggest_rounded,
        'gradient': [const Color(0xFF4e54c8), const Color(0xFF8f94fb)],
      },
    ];

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(color: themeProvider.scaffoldBackground),
        child: Stack(
          children: [
            // Decorative background glows
            Positioned(
              top: -60,
              left: -60,
              child: GlowingBackgroundBlob(
                width: 250,
                height: 250,
                color: themeProvider.primaryGradient[0].withOpacity(0.12),
                blurRadius: 70,
              ),
            ),
            Positioned(
              bottom: -60,
              right: -60,
              child: GlowingBackgroundBlob(
                width: 280,
                height: 280,
                color: themeProvider.accentGradient[0].withOpacity(0.1),
                blurRadius: 75,
              ),
            ),

            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20.0),
                    Text(
                      "Select Your Lifestyle",
                      style: TextStyle(
                        fontFamily: 'Outfit',
                        fontSize: 28.0,
                        fontWeight: FontWeight.bold,
                        color: themeProvider.textColor,
                      ),
                    ),
                    const SizedBox(height: 8.0),
                    Text(
                      "Choose a template to automatically populate customized routines and goal reminders. You can modify these completely later.",
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14.0,
                        color: themeProvider.textSubtitleColor,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 24.0),

                    // Grid Layout
                    Expanded(
                      child: GridView.builder(
                        physics: const BouncingScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 1, // Single column list allows full description visibility beautifully!
                          mainAxisExtent: 115.0,
                          mainAxisSpacing: 16.0,
                        ),
                        itemCount: categories.length,
                        itemBuilder: (context, index) {
                          final cat = categories[index];

                          return GestureDetector(
                            onTap: () async {
                              // Generate presets & save
                              await routineProvider.selectCategoryAndGenerate(cat['title'] as String);
                              
                              // Route to Main screen with transition
                              if (context.mounted) {
                                Navigator.of(context).pushReplacementNamed('/main');
                              }
                            },
                            child: GlassmorphicContainer(
                              borderRadius: 22.0,
                              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                              child: Row(
                                children: [
                                  // Category Gradient Sphere
                                  Container(
                                    width: 60,
                                    height: 60,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      gradient: LinearGradient(
                                        colors: cat['gradient'] as List<Color>,
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: (cat['gradient'] as List<Color>)[0].withOpacity(0.35),
                                          blurRadius: 10,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Icon(
                                      cat['icon'] as IconData,
                                      color: Colors.white,
                                      size: 28,
                                    ),
                                  ),
                                  const SizedBox(width: 16.0),

                                  // Text Description
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          cat['title'] as String,
                                          style: TextStyle(
                                            fontFamily: 'Outfit',
                                            fontSize: 18.0,
                                            fontWeight: FontWeight.bold,
                                            color: themeProvider.textColor,
                                          ),
                                        ),
                                        const SizedBox(height: 4.0),
                                        Text(
                                          cat['desc'] as String,
                                          style: TextStyle(
                                            fontFamily: 'Inter',
                                            fontSize: 12.0,
                                            color: themeProvider.textSubtitleColor,
                                            height: 1.3,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),

                                  // Forward Arrow
                                  Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    size: 16,
                                    color: themeProvider.textColor.withOpacity(0.35),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
