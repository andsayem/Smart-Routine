import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/routine_task.dart';
import '../providers/theme_provider.dart';
import '../providers/routine_provider.dart';
import '../widgets/glassmorphic_container.dart';
import '../widgets/glowing_background_blob.dart';

class AddEditRoutineScreen extends StatefulWidget {
  final RoutineTask? task;

  const AddEditRoutineScreen({super.key, this.task});

  @override
  State<AddEditRoutineScreen> createState() => _AddEditRoutineScreenState();
}

class _AddEditRoutineScreenState extends State<AddEditRoutineScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TimeOfDay _selectedTime;
  late bool _hasReminder;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task?.title ?? '');
    
    // Parse time
    if (widget.task != null) {
      _hasReminder = widget.task!.hasReminder;
      try {
        final parts = widget.task!.time.split(" ");
        final timeParts = parts[0].split(":");
        int hour = int.parse(timeParts[0]);
        final int minute = int.parse(timeParts[1]);
        if (parts[1].toUpperCase() == "PM" && hour != 12) hour += 12;
        if (parts[1].toUpperCase() == "AM" && hour == 12) hour = 0;
        _selectedTime = TimeOfDay(hour: hour, minute: minute);
      } catch (e) {
        _selectedTime = TimeOfDay.now();
      }
    } else {
      _selectedTime = TimeOfDay.now();
      _hasReminder = true;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  // --- TIME PICKER TRIGGER ---
  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (BuildContext context, Widget? child) {
        final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.dark(
              primary: themeProvider.primaryGradient[0],
              onPrimary: Colors.white,
              surface: themeProvider.scaffoldBackground,
              onSurface: themeProvider.textColor,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  // --- SAVE TRIGGER ---
  void _saveForm() {
    if (!_formKey.currentState!.validate()) return;

    final routineProvider = Provider.of<RoutineProvider>(context, listen: false);
    
    // Format TimeOfDay to e.g. "06:00 AM" or "02:30 PM"
    final int hour = _selectedTime.hourOfPeriod == 0 ? 12 : _selectedTime.hourOfPeriod;
    final String minStr = _selectedTime.minute.toString().padLeft(2, '0');
    final String period = _selectedTime.period == DayPeriod.am ? 'AM' : 'PM';
    final String formattedTime = "${hour.toString().padLeft(2, '0')}:$minStr $period";

    if (widget.task != null) {
      // Edit
      routineProvider.updateTask(
        widget.task!.id,
        _titleController.text,
        formattedTime,
        _hasReminder,
      );
    } else {
      // Add new
      routineProvider.addTask(
        _titleController.text,
        formattedTime,
        _hasReminder,
      );
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isEditing = widget.task != null;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_rounded, color: themeProvider.textColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          isEditing ? "Modify Task" : "Add Routine Task",
          style: TextStyle(
            fontFamily: 'Outfit',
            fontWeight: FontWeight.bold,
            color: themeProvider.textColor,
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(color: themeProvider.scaffoldBackground),
        child: Stack(
          children: [
            // Ambient design glows
            Positioned(
              top: -50,
              right: -50,
              child: GlowingBackgroundBlob(
                width: 250,
                height: 250,
                color: themeProvider.primaryGradient[0].withOpacity(0.12),
                blurRadius: 70,
              ),
            ),

            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Form(
                  key: _formKey,
                  child: ListView(
                    physics: const BouncingScrollPhysics(),
                    children: [
                      // Form Glass Container
                      GlassmorphicContainer(
                        borderRadius: 24.0,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Task Details",
                              style: TextStyle(
                                fontFamily: 'Outfit',
                                fontSize: 18.0,
                                fontWeight: FontWeight.bold,
                                color: themeProvider.textColor,
                              ),
                            ),
                            const SizedBox(height: 18.0),

                            // Task Title TextField
                            TextFormField(
                              controller: _titleController,
                              style: TextStyle(color: themeProvider.textColor, fontFamily: 'Inter'),
                              decoration: InputDecoration(
                                labelText: "Task Title",
                                labelStyle: TextStyle(color: themeProvider.textSubtitleColor),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16.0),
                                  borderSide: BorderSide(color: themeProvider.glassBorder),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16.0),
                                  borderSide: BorderSide(color: themeProvider.primaryGradient[0]),
                                ),
                                prefixIcon: Icon(Icons.edit_rounded, color: themeProvider.textSubtitleColor),
                                filled: true,
                                fillColor: themeProvider.scaffoldBackground.withOpacity(0.4),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return "Please enter a task title";
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 18.0),

                            // Time Picker Button
                            GestureDetector(
                              onTap: () => _selectTime(context),
                              child: Container(
                                padding: const EdgeInsets.all(16.0),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16.0),
                                  border: Border.all(color: themeProvider.glassBorder),
                                  color: themeProvider.scaffoldBackground.withOpacity(0.4),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(Icons.access_time_rounded, color: themeProvider.textSubtitleColor),
                                        const SizedBox(width: 12.0),
                                        Text(
                                          "Scheduled Time",
                                          style: TextStyle(
                                            fontFamily: 'Outfit',
                                            fontWeight: FontWeight.w600,
                                            color: themeProvider.textColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      _selectedTime.format(context),
                                      style: TextStyle(
                                        fontFamily: 'Outfit',
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16.0,
                                        color: themeProvider.primaryGradient[0],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 18.0),

                            // Reminder Toggle Switch
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.notifications_active_rounded, color: themeProvider.textSubtitleColor),
                                    const SizedBox(width: 12.0),
                                    Text(
                                      "Trigger System Alarm",
                                      style: TextStyle(
                                        fontFamily: 'Outfit',
                                        fontWeight: FontWeight.w600,
                                        color: themeProvider.textColor,
                                      ),
                                    ),
                                  ],
                                ),
                                Switch(
                                  value: _hasReminder,
                                  onChanged: (val) {
                                    setState(() {
                                      _hasReminder = val;
                                    });
                                  },
                                  activeColor: themeProvider.primaryGradient[0],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 30.0),

                      // Save Button
                      GestureDetector(
                        onTap: _saveForm,
                        child: GlassmorphicContainer(
                          borderRadius: 24.0,
                          padding: const EdgeInsets.symmetric(vertical: 16.0),
                          customGradient: themeProvider.primaryGradient,
                          hasGlow: true,
                          child: Center(
                            child: Text(
                              isEditing ? "Save Adjustments" : "Create Routine Task",
                              style: const TextStyle(
                                fontFamily: 'Outfit',
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
