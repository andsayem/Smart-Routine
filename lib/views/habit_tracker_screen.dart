import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/habit.dart';
import '../providers/theme_provider.dart';
import '../providers/habit_provider.dart';
import '../widgets/glassmorphic_container.dart';
import '../widgets/glowing_background_blob.dart';
import '../widgets/success_celebration.dart';

class HabitTrackerScreen extends StatelessWidget {
  const HabitTrackerScreen({super.key});

  // --- SHOW CREATE / EDIT HABIT DIALOG ---
  void _showHabitDialog(BuildContext context, {Habit? habit}) {
    final isEditing = habit != null;
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final habitProvider = Provider.of<HabitProvider>(context, listen: false);

    final titleController = TextEditingController(text: habit?.title ?? '');
    int selectedIconCode = habit?.iconCode ?? 0xe3fa; // Default water icon
    String selectedFrequency = habit?.frequency ?? 'Daily';

    // List of premium standard icons for selection
    final List<Map<String, dynamic>> pickerIcons = [
      {'code': 0xe3fa, 'name': 'Water'},
      {'code': 0xe243, 'name': 'Workout'},
      {'code': 0xe14d, 'name': 'Book'},
      {'code': 0xf0289, 'name': 'Meditate'},
      {'code': 0xe0e6, 'name': 'Sleep'},
      {'code': 0xe5c7, 'name': 'Diet'},
      {'code': 0xe8f4, 'name': 'Task'},
    ];

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              backgroundColor: themeProvider.scaffoldBackground.withOpacity(0.95),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24.0),
                side: BorderSide(color: themeProvider.glassBorder, width: 1.0),
              ),
              title: Text(
                isEditing ? "Modify Habit" : "Create Custom Habit",
                style: TextStyle(
                  fontFamily: 'Outfit',
                  fontWeight: FontWeight.bold,
                  color: themeProvider.textColor,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title Field
                    TextField(
                      controller: titleController,
                      style: TextStyle(color: themeProvider.textColor, fontFamily: 'Inter'),
                      decoration: InputDecoration(
                        labelText: "Habit Title",
                        labelStyle: TextStyle(color: themeProvider.textSubtitleColor),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16.0),
                          borderSide: BorderSide(color: themeProvider.glassBorder),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16.0),
                          borderSide: BorderSide(color: themeProvider.primaryGradient[0]),
                        ),
                        filled: true,
                        fillColor: themeProvider.scaffoldBackground.withOpacity(0.4),
                      ),
                    ),
                    const SizedBox(height: 16.0),

                    // Icon Picker Selection Grid
                    Text(
                      "Select Beautiful Icon",
                      style: TextStyle(
                        fontFamily: 'Outfit',
                        fontSize: 14.0,
                        fontWeight: FontWeight.bold,
                        color: themeProvider.textColor,
                      ),
                    ),
                    const SizedBox(height: 8.0),
                    SizedBox(
                      height: 50.0,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: pickerIcons.length,
                        itemBuilder: (context, index) {
                          final pIcon = pickerIcons[index];
                          final isSel = pIcon['code'] == selectedIconCode;

                          return GestureDetector(
                            onTap: () {
                              setModalState(() {
                                selectedIconCode = pIcon['code'] as int;
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              margin: const EdgeInsets.only(right: 10.0),
                              width: 48.0,
                              height: 48.0,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: isSel ? LinearGradient(colors: themeProvider.accentGradient) : null,
                                color: isSel ? null : themeProvider.textColor.withOpacity(0.06),
                                border: Border.all(
                                  color: isSel ? Colors.transparent : themeProvider.glassBorder,
                                ),
                              ),
                              child: Icon(
                                IconData(pIcon['code'] as int, fontFamily: 'MaterialIcons'),
                                color: isSel ? Colors.white : themeProvider.textColor.withOpacity(0.6),
                                size: 22,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16.0),

                    // Frequency Pill Dropdown
                    Text(
                      "Frequency Cycle",
                      style: TextStyle(
                        fontFamily: 'Outfit',
                        fontSize: 14.0,
                        fontWeight: FontWeight.bold,
                        color: themeProvider.textColor,
                      ),
                    ),
                    const SizedBox(height: 8.0),
                    Row(
                      children: ['Daily', 'Weekly', 'Monthly'].map((freq) {
                        final isSel = selectedFrequency == freq;
                        return GestureDetector(
                          onTap: () {
                            setModalState(() {
                              selectedFrequency = freq;
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            margin: const EdgeInsets.only(right: 8.0),
                            padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8.0),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              gradient: isSel ? LinearGradient(colors: themeProvider.primaryGradient) : null,
                              color: isSel ? null : themeProvider.textColor.withOpacity(0.06),
                            ),
                            child: Text(
                              freq,
                              style: TextStyle(
                                fontFamily: 'Outfit',
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: isSel ? Colors.white : themeProvider.textColor.withOpacity(0.6),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    "Cancel",
                    style: TextStyle(color: themeProvider.textColor.withOpacity(0.6), fontFamily: 'Outfit'),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    final title = titleController.text.trim();
                    if (title.isEmpty) return;

                    if (isEditing) {
                      habitProvider.updateHabit(habit.id, title, selectedIconCode, selectedFrequency);
                    } else {
                      habitProvider.addHabit(title, selectedIconCode, selectedFrequency);
                    }
                    Navigator.of(context).pop();
                  },
                  child: Text(
                    isEditing ? "Update" : "Create",
                    style: TextStyle(color: themeProvider.primaryGradient[0], fontWeight: FontWeight.bold, fontFamily: 'Outfit'),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final habitProvider = Provider.of<HabitProvider>(context);

    final String todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());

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
                width: 260,
                height: 260,
                color: themeProvider.accentGradient[0].withOpacity(0.12),
                blurRadius: 75,
              ),
            ),
            Positioned(
              bottom: 120,
              left: -60,
              child: GlowingBackgroundBlob(
                width: 250,
                height: 250,
                color: themeProvider.primaryGradient[0].withOpacity(0.1),
                blurRadius: 70,
              ),
            ),

            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12.0),

                    // Title Header with Action Button
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Habit Tracker",
                              style: TextStyle(
                                fontFamily: 'Outfit',
                                fontSize: 28.0,
                                fontWeight: FontWeight.bold,
                                color: themeProvider.textColor,
                              ),
                            ),
                            const SizedBox(height: 4.0),
                            Text(
                              "Form long-term consistency & streaks",
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 13.0,
                                color: themeProvider.textSubtitleColor,
                              ),
                            ),
                          ],
                        ),

                        // Create Habit Button
                        GestureDetector(
                          onTap: () => _showHabitDialog(context),
                          child: GlassmorphicContainer(
                            borderRadius: 16.0,
                            padding: const EdgeInsets.all(10.0),
                            customGradient: themeProvider.primaryGradient,
                            hasGlow: true,
                            child: const Icon(
                              Icons.add_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20.0),

                    // Grid List of active habits
                    Expanded(
                      child: habitProvider.habits.isEmpty
                          ? Center(
                              child: Text(
                                "No active habits. Create one now!",
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 14.0,
                                  color: themeProvider.textSubtitleColor,
                                ),
                              ),
                            )
                          : GridView.builder(
                              physics: const BouncingScrollPhysics(),
                              padding: const EdgeInsets.only(bottom: 120.0),
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 16.0,
                                crossAxisSpacing: 16.0,
                                mainAxisExtent: 175.0,
                              ),
                              itemCount: habitProvider.habits.length,
                              itemBuilder: (context, index) {
                                final habit = habitProvider.habits[index];
                                final isDoneToday = habitProvider.isCompletedToday(habit, todayStr);

                                return GestureDetector(
                                  onLongPress: () {
                                    // Open edit/delete options sheet
                                    _showHabitActions(context, habit);
                                  },
                                  child: GlassmorphicContainer(
                                    borderRadius: 22.0,
                                    padding: const EdgeInsets.all(14.0),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        // Header Row: Icon and Completion check
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            // Icon sphere
                                            Container(
                                              width: 38,
                                              height: 38,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: themeProvider.textColor.withOpacity(0.06),
                                                border: Border.all(color: themeProvider.glassBorder),
                                              ),
                                              child: Icon(
                                                IconData(habit.iconCode, fontFamily: 'MaterialIcons'),
                                                color: themeProvider.primaryGradient[0],
                                                size: 20,
                                              ),
                                            ),

                                            // Tactile quick check
                                            GestureDetector(
                                              onTap: () {
                                                habitProvider.toggleHabit(habit.id, todayStr);
                                                if (!isDoneToday) {
                                                  SuccessCelebration.of(context)?.trigger();
                                                }
                                              },
                                              child: AnimatedContainer(
                                                duration: const Duration(milliseconds: 250),
                                                width: 32,
                                                height: 32,
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  gradient: isDoneToday
                                                      ? LinearGradient(colors: themeProvider.accentGradient)
                                                      : null,
                                                  border: Border.all(
                                                    color: isDoneToday
                                                        ? Colors.transparent
                                                        : themeProvider.textColor.withOpacity(0.2),
                                                    width: 1.5,
                                                  ),
                                                ),
                                                child: isDoneToday
                                                    ? const Icon(Icons.check, color: Colors.white, size: 16)
                                                    : null,
                                              ),
                                            ),
                                          ],
                                        ),

                                        // Habit details
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              habit.title,
                                              style: TextStyle(
                                                fontFamily: 'Outfit',
                                                fontSize: 15.0,
                                                fontWeight: FontWeight.bold,
                                                color: themeProvider.textColor,
                                              ),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 6.0),
                                            
                                            // Streak fire metric
                                            Row(
                                              children: [
                                                const Icon(
                                                  Icons.local_fire_department_rounded,
                                                  color: Colors.orangeAccent,
                                                  size: 16,
                                                ),
                                                const SizedBox(width: 4.0),
                                                Text(
                                                  "${habit.streak} Day Streak",
                                                  style: TextStyle(
                                                    fontFamily: 'Inter',
                                                    fontSize: 12.0,
                                                    fontWeight: FontWeight.w600,
                                                    color: themeProvider.textSubtitleColor,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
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

  // --- ACTIONS BOTTOM SHEET (EDIT / DELETE) ---
  void _showHabitActions(BuildContext context, Habit habit) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final habitProvider = Provider.of<HabitProvider>(context, listen: false);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return GlassmorphicContainer(
          borderRadius: 24.0,
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(2),
                  color: themeProvider.textColor.withOpacity(0.2),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                habit.title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Outfit',
                  fontSize: 18.0,
                  fontWeight: FontWeight.bold,
                  color: themeProvider.textColor,
                ),
              ),
              const SizedBox(height: 18),

              // Edit Tile
              ListTile(
                leading: Icon(Icons.edit_rounded, color: themeProvider.textColor),
                title: Text(
                  "Edit Habit Settings",
                  style: TextStyle(color: themeProvider.textColor, fontFamily: 'Outfit', fontWeight: FontWeight.bold),
                ),
                onTap: () {
                  Navigator.of(context).pop();
                  _showHabitDialog(context, habit: habit);
                },
              ),

              // Delete Tile
              ListTile(
                leading: const Icon(Icons.delete_forever_rounded, color: Colors.redAccent),
                title: const Text(
                  "Permanently Delete Habit",
                  style: TextStyle(color: Colors.redAccent, fontFamily: 'Outfit', fontWeight: FontWeight.bold),
                ),
                onTap: () {
                  habitProvider.deleteHabit(habit.id);
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
