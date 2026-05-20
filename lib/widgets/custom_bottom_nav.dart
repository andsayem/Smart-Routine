import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import 'glassmorphic_container.dart';

class CustomBottomNav extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const CustomBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    final List<Map<String, dynamic>> items = [
      {'icon': Icons.grid_view_rounded, 'label': 'Home'},
      {'icon': Icons.star_rounded, 'label': 'Habits'},
      {'icon': Icons.menu_book_rounded, 'label': 'Prayers'},
      {'icon': Icons.analytics_rounded, 'label': 'Stats'},
      {'icon': Icons.settings_rounded, 'label': 'Settings'},
    ];

    final double bottomPadding = MediaQuery.of(context).padding.bottom;
    final double bottomMargin = bottomPadding > 0 ? bottomPadding + 6.0 : 20.0;

    return Container(
      padding: EdgeInsets.only(left: 16, right: 16, bottom: bottomMargin, top: 4),
      color: Colors.transparent,
      child: GlassmorphicContainer(
        borderRadius: 30.0,
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(items.length, (index) {
            final isSelected = index == currentIndex;
            final item = items[index];

            return GestureDetector(
              onTap: () => onTap(index),
              behavior: HitTestBehavior.opaque,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: isSelected
                      ? LinearGradient(
                          colors: [
                            themeProvider.primaryGradient[0].withOpacity(0.2),
                            themeProvider.primaryGradient[1].withOpacity(0.05),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : null,
                  border: isSelected
                      ? Border.all(
                          color: themeProvider.primaryGradient[0].withOpacity(0.3),
                          width: 1.0,
                        )
                      : null,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedScale(
                      scale: isSelected ? 1.2 : 1.0,
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOutBack,
                      child: Icon(
                        item['icon'] as IconData,
                        color: isSelected
                            ? themeProvider.textColor
                            : themeProvider.textColor.withOpacity(0.4),
                        size: 24,
                      ),
                    ),
                    const SizedBox(height: 4),
                    AnimatedOpacity(
                      opacity: isSelected ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 200),
                      child: Text(
                        item['label'] as String,
                        style: TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: themeProvider.textColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
