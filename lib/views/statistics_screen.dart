import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../providers/theme_provider.dart';
import '../providers/routine_provider.dart';
import '../providers/habit_provider.dart';
import '../widgets/glassmorphic_container.dart';
import '../widgets/glowing_background_blob.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  // --- HELPER: GET DATA POINTS FOR LAST 7 DAYS ---
  List<double> _getLast7DaysProgress(RoutineProvider routineProvider) {
    final DateFormat dateIdFormatter = DateFormat('yyyy-MM-dd');
    final List<double> progressList = [];

    for (int i = 6; i >= 0; i--) {
      final date = DateTime.now().subtract(Duration(days: i));
      progressList.add(routineProvider.getCompletionProgress(dateIdFormatter.format(date)));
    }
    return progressList;
  }

  List<String> _getLast7DaysLabels() {
    final List<String> labels = [];
    for (int i = 6; i >= 0; i--) {
      final date = DateTime.now().subtract(Duration(days: i));
      labels.add(DateFormat('E').format(date)[0]); // 'M', 'T', 'W'...
    }
    return labels;
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final routineProvider = Provider.of<RoutineProvider>(context);
    final habitProvider = Provider.of<HabitProvider>(context);

    final progressData = _getLast7DaysProgress(routineProvider);
    final labelData = _getLast7DaysLabels();

    // Streaks aggregation
    int totalHabitStreaks = 0;
    int bestHabitStreak = 0;
    for (var h in habitProvider.habits) {
      totalHabitStreaks += h.streak;
      if (h.bestStreak > bestHabitStreak) {
        bestHabitStreak = h.bestStreak;
      }
    }

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(color: themeProvider.scaffoldBackground),
        child: Stack(
          children: [
            // Decorative background glows
            Positioned(
              top: -60,
              right: -60,
              child: GlowingBackgroundBlob(
                width: 250,
                height: 250,
                color: themeProvider.primaryGradient[0].withOpacity(0.12),
                blurRadius: 70,
              ),
            ),
            Positioned(
              bottom: 120,
              left: -60,
              child: GlowingBackgroundBlob(
                width: 250,
                height: 250,
                color: themeProvider.accentGradient[0].withOpacity(0.1),
                blurRadius: 75,
              ),
            ),

            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12.0),

                    // Header Title
                    Text(
                      "Performance Stats",
                      style: TextStyle(
                        fontFamily: 'Outfit',
                        fontSize: 28.0,
                        fontWeight: FontWeight.bold,
                        color: themeProvider.textColor,
                      ),
                    ),
                    const SizedBox(height: 4.0),
                    Text(
                      "Analyze consistency metrics & habits growth",
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13.0,
                        color: themeProvider.textSubtitleColor,
                      ),
                    ),
                    const SizedBox(height: 20.0),

                    // Main Statistics Display
                    Expanded(
                      child: ListView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: 120.0),
                        children: [
                          // 1. Glowing Performance Chart Card
                          GlassmorphicContainer(
                            borderRadius: 24.0,
                            padding: const EdgeInsets.all(18.0),
                            hasGlow: true,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "7-Day Completion Rate",
                                  style: TextStyle(
                                    fontFamily: 'Outfit',
                                    fontSize: 16.0,
                                    fontWeight: FontWeight.bold,
                                    color: themeProvider.textColor,
                                  ),
                                ),
                                const SizedBox(height: 18.0),

                                // Custom Painter Vector Graph
                                SizedBox(
                                  height: 180,
                                  width: double.infinity,
                                  child: CustomPaint(
                                    painter: _PerformanceChartPainter(
                                      progressPoints: progressData,
                                      labels: labelData,
                                      lineGradient: themeProvider.primaryGradient,
                                      glowColor: themeProvider.primaryGradient[0].withOpacity(0.3),
                                      textColor: themeProvider.textColor,
                                      gridColor: themeProvider.textColor.withOpacity(0.08),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18.0),

                          // 2. Streaks Summary Row Cards
                          Row(
                            children: [
                              // Current Streak Metric Card
                              Expanded(
                                child: GlassmorphicContainer(
                                  borderRadius: 20.0,
                                  padding: const EdgeInsets.all(14.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8.0),
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Colors.orangeAccent.withOpacity(0.12),
                                        ),
                                        child: const Icon(
                                          Icons.local_fire_department_rounded,
                                          color: Colors.orangeAccent,
                                          size: 20,
                                        ),
                                      ),
                                      const SizedBox(height: 12.0),
                                      Text(
                                        "Combined Streaks",
                                        style: TextStyle(
                                          fontFamily: 'Outfit',
                                          fontSize: 13.0,
                                          color: themeProvider.textSubtitleColor,
                                        ),
                                      ),
                                      const SizedBox(height: 4.0),
                                      Text(
                                        "$totalHabitStreaks Days",
                                        style: TextStyle(
                                          fontFamily: 'Outfit',
                                          fontSize: 22.0,
                                          fontWeight: FontWeight.bold,
                                          color: themeProvider.textColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16.0),

                              // Best Streak Metric Card
                              Expanded(
                                child: GlassmorphicContainer(
                                  borderRadius: 20.0,
                                  padding: const EdgeInsets.all(14.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8.0),
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Colors.cyanAccent.withOpacity(0.12),
                                        ),
                                        child: const Icon(
                                          Icons.workspace_premium_rounded,
                                          color: Colors.cyanAccent,
                                          size: 20,
                                        ),
                                      ),
                                      const SizedBox(height: 12.0),
                                      Text(
                                        "Best Consistency",
                                        style: TextStyle(
                                          fontFamily: 'Outfit',
                                          fontSize: 13.0,
                                          color: themeProvider.textSubtitleColor,
                                        ),
                                      ),
                                      const SizedBox(height: 4.0),
                                      Text(
                                        "$bestHabitStreak Days",
                                        style: TextStyle(
                                          fontFamily: 'Outfit',
                                          fontSize: 22.0,
                                          fontWeight: FontWeight.bold,
                                          color: themeProvider.textColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18.0),

                          // 3. Category Comparison Rings Panel
                          GlassmorphicContainer(
                            borderRadius: 22.0,
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Habits & Routine Allocation",
                                  style: TextStyle(
                                    fontFamily: 'Outfit',
                                    fontSize: 16.0,
                                    fontWeight: FontWeight.bold,
                                    color: themeProvider.textColor,
                                  ),
                                ),
                                const SizedBox(height: 12.0),
                                _buildProgressAllocationRow(
                                  context,
                                  title: "Daily Habits Tracked",
                                  count: habitProvider.habits.length,
                                  icon: Icons.star_rounded,
                                  color: themeProvider.accentGradient[0],
                                ),
                                const Divider(height: 24, color: Colors.transparent),
                                _buildProgressAllocationRow(
                                  context,
                                  title: "Routine Scheduled Tasks",
                                  count: routineProvider.tasks.length,
                                  icon: Icons.today_rounded,
                                  color: themeProvider.primaryGradient[0],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24.0),
                        ],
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

  Widget _buildProgressAllocationRow(
    BuildContext context, {
    required String title,
    required int count,
    required IconData icon,
    required Color color,
  }) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10.0),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withOpacity(0.12),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        const SizedBox(width: 16.0),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontFamily: 'Outfit',
                  fontWeight: FontWeight.bold,
                  fontSize: 15.0,
                  color: themeProvider.textColor,
                ),
              ),
              const SizedBox(height: 4.0),
              Text(
                "$count items active inside database",
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12.0,
                  color: themeProvider.textSubtitleColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// --- CUSTOM PAINTER: NEON GLOWING PERFORMANCE GRAPH CHART ---
class _PerformanceChartPainter extends CustomPainter {
  final List<double> progressPoints; // Values between 0.0 and 1.0
  final List<String> labels;
  final List<Color> lineGradient;
  final Color glowColor;
  final Color textColor;
  final Color gridColor;

  _PerformanceChartPainter({
    required this.progressPoints,
    required this.labels,
    required this.lineGradient,
    required this.glowColor,
    required this.textColor,
    required this.gridColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (progressPoints.isEmpty) return;

    final double width = size.width;
    final double height = size.height - 24.0; // Reserve space for X-axis labels
    final double stepX = width / (progressPoints.length - 1);

    // Coordinate conversion function
    Offset getPoint(int index) {
      final double x = index * stepX;
      // y is inverted in Flutter, 1.0 progress is top (y = 0), 0.0 progress is bottom (y = height)
      // Cap progress points to 0.05 min so points never align fully on label margins
      final double p = progressPoints[index].clamp(0.02, 1.0);
      final double y = height - (p * height) + 12.0; // pad slightly
      return Offset(x, y);
    }

    // 1. Draw Grid Lines and Y-Axis labels (0%, 50%, 100%)
    final Paint gridPaint = Paint()
      ..color = gridColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final List<double> gridY = [0.0, 0.5, 1.0];
    final textPainter = TextPainter(textDirection: TextDirection.ltr);

    for (var gY in gridY) {
      final double y = height - (gY * height) + 12.0;
      canvas.drawLine(Offset(0, y), Offset(width, y), gridPaint);

      // Label Text
      textPainter.text = TextSpan(
        text: "${(gY * 100).toInt()}%",
        style: TextStyle(
          color: textColor.withOpacity(0.35),
          fontFamily: 'Inter',
          fontSize: 10.0,
          fontWeight: FontWeight.bold,
        ),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(width - 32.0, y - 14.0));
    }

    // 2. Generate smooth bezier curve path or straight connects
    final Path curvePath = Path();
    curvePath.moveTo(getPoint(0).dx, getPoint(0).dy);

    for (int i = 0; i < progressPoints.length - 1; i++) {
      final p1 = getPoint(i);
      final p2 = getPoint(i + 1);
      final controlX = p1.dx + (p2.dx - p1.dx) / 2;
      curvePath.cubicTo(controlX, p1.dy, controlX, p2.dy, p2.dx, p2.dy);
    }

    // 3. Draw Gradient Filled Area under the curve
    final Path fillPath = Path.from(curvePath);
    fillPath.lineTo(width, height + 12.0);
    fillPath.lineTo(0, height + 12.0);
    fillPath.close();

    final Paint fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineGradient[0].withOpacity(0.25),
          lineGradient[0].withOpacity(0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, width, height));

    canvas.drawPath(fillPath, fillPaint);

    // 4. Draw Ambient Glow line behind
    final Paint glowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.0
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6.0);

    glowPaint.shader = LinearGradient(
      colors: lineGradient,
    ).createShader(Rect.fromLTWH(0, 0, width, height));

    canvas.drawPath(curvePath, glowPaint);

    // 5. Draw Core Solid Neon Curve on Top
    final Paint linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    linePaint.shader = LinearGradient(
      colors: lineGradient,
    ).createShader(Rect.fromLTWH(0, 0, width, height));

    canvas.drawPath(curvePath, linePaint);

    // 6. Draw Dots at Point Intersections
    final Paint dotPaint = Paint()..style = PaintingStyle.fill;
    final Paint dotOuterPaint = Paint()..style = PaintingStyle.fill;

    for (int i = 0; i < progressPoints.length; i++) {
      final p = getPoint(i);

      // Glowing outer ring
      dotOuterPaint.color = lineGradient[0].withOpacity(0.4);
      canvas.drawCircle(p, 6.0, dotOuterPaint);

      // Core white dot
      dotPaint.color = Colors.white;
      canvas.drawCircle(p, 3.0, dotPaint);

      // 7. Paint X-Axis Labels (Days)
      textPainter.text = TextSpan(
        text: labels[i],
        style: TextStyle(
          color: textColor.withOpacity(0.65),
          fontFamily: 'Outfit',
          fontSize: 11.0,
          fontWeight: FontWeight.bold,
        ),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(p.dx - (textPainter.width / 2), height + 16.0));
    }
  }

  @override
  bool shouldRepaint(covariant _PerformanceChartPainter oldDelegate) {
    return oldDelegate.progressPoints != progressPoints ||
        oldDelegate.labels != labels ||
        oldDelegate.textColor != textColor;
  }
}
