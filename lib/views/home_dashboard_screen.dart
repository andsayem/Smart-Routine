import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/theme_provider.dart';
import '../providers/routine_provider.dart';
import '../models/quote.dart';
import '../widgets/glassmorphic_container.dart';
import '../widgets/animated_progress_ring.dart';
import '../widgets/glowing_background_blob.dart';
import '../widgets/task_card.dart';
import '../widgets/success_celebration.dart';
import 'add_edit_routine_screen.dart';

class HomeDashboardScreen extends StatefulWidget {
  const HomeDashboardScreen({super.key});

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  DateTime _selectedDate = DateTime.now();
  late Quote _dailyQuote;

  @override
  void initState() {
    super.initState();
    _dailyQuote = Quote.getDailyQuote();
  }

  // --- HELPER: GET LIST OF 7 DAYS FOR WEEK BAR ---
  List<DateTime> _getWeekDays() {
    final DateTime now = DateTime.now();
    // Start from Monday of the current week
    final int currentWeekday = now.weekday;
    final DateTime startOfWeek = now.subtract(Duration(days: currentWeekday - 1));

    return List.generate(7, (index) => startOfWeek.add(Duration(days: index)));
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final routineProvider = Provider.of<RoutineProvider>(context);

    final DateFormat dateIdFormatter = DateFormat('yyyy-MM-dd');
    final String selectedDateStr = dateIdFormatter.format(_selectedDate);

    final double progress = routineProvider.getCompletionProgress(selectedDateStr);
    final int completedCount = routineProvider.getCompletedCount(selectedDateStr);
    final int totalCount = routineProvider.tasks.length;

    final weekDays = _getWeekDays();

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(color: themeProvider.scaffoldBackground),
        child: Stack(
          children: [
            // Floating Neon Ambient Glows
            Positioned(
              top: -50,
              left: -50,
              child: GlowingBackgroundBlob(
                width: 260,
                height: 260,
                color: themeProvider.primaryGradient[0].withOpacity(0.12),
                blurRadius: 70,
              ),
            ),
            Positioned(
              top: 250,
              right: -50,
              child: GlowingBackgroundBlob(
                width: 240,
                height: 240,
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

                    // 1. Sleek Dashboard Title & Category Pill
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Smart Routine",
                              style: TextStyle(
                                fontFamily: 'Outfit',
                                fontSize: 28.0,
                                fontWeight: FontWeight.bold,
                                color: themeProvider.textColor,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Welcome back, track your progress!",
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 13.0,
                                color: themeProvider.textSubtitleColor,
                              ),
                            ),
                          ],
                        ),

                        // Active Category Tag Pill
                        if (routineProvider.selectedCategory.isNotEmpty)
                          GlassmorphicContainer(
                            borderRadius: 14.0,
                            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
                            child: Text(
                              routineProvider.selectedCategory.split(' ')[0], // Icon or first word
                              style: TextStyle(
                                fontFamily: 'Outfit',
                                fontSize: 13.0,
                                fontWeight: FontWeight.bold,
                                color: themeProvider.textColor,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16.0),

                    // 2. Sliding Week Calendar Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(weekDays.length, (index) {
                        final date = weekDays[index];
                        final isSelected = dateIdFormatter.format(date) == selectedDateStr;
                        final isToday = dateIdFormatter.format(date) == dateIdFormatter.format(DateTime.now());

                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedDate = date;
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            width: 44.0,
                            height: 70.0,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(15.0),
                              gradient: isSelected
                                  ? LinearGradient(
                                      colors: themeProvider.primaryGradient,
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    )
                                  : null,
                              color: isSelected
                                  ? null
                                  : themeProvider.isDarkMode
                                      ? Colors.white.withOpacity(0.04)
                                      : Colors.black.withOpacity(0.03),
                              border: Border.all(
                                color: isSelected
                                    ? Colors.transparent
                                    : isToday
                                        ? themeProvider.primaryGradient[0].withOpacity(0.4)
                                        : themeProvider.glassBorder,
                                width: 1.0,
                              ),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: themeProvider.primaryGradient[0].withOpacity(0.35),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  DateFormat('E').format(date)[0], // M, T, W...
                                  style: TextStyle(
                                    fontFamily: 'Outfit',
                                    fontSize: 12.0,
                                    fontWeight: FontWeight.bold,
                                    color: isSelected
                                        ? Colors.white
                                        : themeProvider.textColor.withOpacity(0.5),
                                  ),
                                ),
                                const SizedBox(height: 6.0),
                                Text(
                                  DateFormat('d').format(date),
                                  style: TextStyle(
                                    fontFamily: 'Outfit',
                                    fontSize: 15.0,
                                    fontWeight: FontWeight.bold,
                                    color: isSelected ? Colors.white : themeProvider.textColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 18.0),

                    // 3. Floating Glass Circular Progress Ring Panel
                    GlassmorphicContainer(
                      borderRadius: 24.0,
                      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
                      child: Row(
                        children: [
                          AnimatedProgressRing(
                            progress: progress,
                            size: 110.0,
                            strokeWidth: 11.0,
                            centerChild: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "${(progress * 100).toInt()}%",
                                  style: TextStyle(
                                    fontFamily: 'Outfit',
                                    fontSize: 22.0,
                                    fontWeight: FontWeight.bold,
                                    color: themeProvider.textColor,
                                  ),
                                ),
                                Text(
                                  "Done",
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 10.0,
                                    color: themeProvider.textSubtitleColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 24.0),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Daily Completion",
                                  style: TextStyle(
                                    fontFamily: 'Outfit',
                                    fontSize: 18.0,
                                    fontWeight: FontWeight.bold,
                                    color: themeProvider.textColor,
                                  ),
                                ),
                                const SizedBox(height: 6.0),
                                Text(
                                  "You have completed $completedCount out of $totalCount tasks scheduled for today.",
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 13.0,
                                    color: themeProvider.textSubtitleColor,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18.0),

                    // 4. Checklist Header with Quick Add Button
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Today's Routine",
                          style: TextStyle(
                            fontFamily: 'Outfit',
                            fontSize: 20.0,
                            fontWeight: FontWeight.bold,
                            color: themeProvider.textColor,
                          ),
                        ),
                        // Quick Add Button
                        GestureDetector(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => const AddEditRoutineScreen(),
                              ),
                            );
                          },
                          child: GlassmorphicContainer(
                            borderRadius: 12.0,
                            padding: const EdgeInsets.all(8.0),
                            child: Icon(
                              Icons.add_rounded,
                              color: themeProvider.textColor,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10.0),

                    // 5. Checklist Tasks Scrollview
                    Expanded(
                      child: totalCount == 0
                          ? Center(
                              child: Text(
                                "No routine scheduled. Tap '+' to add a task!",
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 14.0,
                                  color: themeProvider.textSubtitleColor,
                                ),
                              ),
                            )
                          : ListView.builder(
                              physics: const BouncingScrollPhysics(),
                              padding: const EdgeInsets.only(bottom: 120.0),
                              itemCount: totalCount + 1, // Include Quote Card at the bottom!
                              itemBuilder: (context, index) {
                                if (index == totalCount) {
                                  // 6. Beautiful Glowing Quote Card at the bottom of the list
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8.0, bottom: 20.0),
                                    child: GlassmorphicContainer(
                                      borderRadius: 20.0,
                                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
                                      hasGlow: true,
                                      child: Column(
                                        children: [
                                          Icon(
                                            Icons.format_quote_rounded,
                                            size: 28,
                                            color: themeProvider.primaryGradient[0].withOpacity(0.8),
                                          ),
                                          const SizedBox(height: 8.0),
                                          Text(
                                            "\"${_dailyQuote.text}\"",
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontFamily: 'Outfit',
                                              fontSize: 14.0,
                                              fontStyle: FontStyle.italic,
                                              color: themeProvider.textColor,
                                              height: 1.4,
                                            ),
                                          ),
                                          const SizedBox(height: 6.0),
                                          Text(
                                            "— ${_dailyQuote.author}",
                                            style: TextStyle(
                                              fontFamily: 'Inter',
                                              fontSize: 12.0,
                                              fontWeight: FontWeight.bold,
                                              color: themeProvider.textSubtitleColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }

                                final task = routineProvider.tasks[index];
                                final isCompleted = task.completedDates.contains(selectedDateStr);

                                return TaskCard(
                                  task: task,
                                  isCompleted: isCompleted,
                                  onToggle: () {
                                    routineProvider.toggleTaskCompletion(task.id, selectedDateStr);
                                    // If toggled to completed, play the starburst overlay animation!
                                    if (!isCompleted) {
                                      SuccessCelebration.of(context)?.trigger();
                                    }
                                  },
                                  onEdit: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (context) => AddEditRoutineScreen(task: task),
                                      ),
                                    );
                                  },
                                  onDelete: () {
                                    routineProvider.deleteTask(task.id);
                                  },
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
