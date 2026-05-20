import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/routine_provider.dart';
import '../providers/notification_provider.dart';
import '../widgets/glassmorphic_container.dart';
import '../widgets/glowing_background_blob.dart';
import 'category_selection_screen.dart';

class ProfileSettingsScreen extends StatelessWidget {
  const ProfileSettingsScreen({super.key});

  // --- SHOW DUST BIN DATABASE WARNING DIALOG ---
  void _confirmResetData(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final routineProvider = Provider.of<RoutineProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: themeProvider.scaffoldBackground.withOpacity(0.95),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24.0),
            side: BorderSide(color: themeProvider.glassBorder, width: 1.0),
          ),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.redAccent),
              SizedBox(width: 10),
              Text(
                "Purge All Data?",
                style: TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.bold, color: Colors.redAccent),
              ),
            ],
          ),
          content: Text(
            "This will permanently delete all your routines, task completions, streaks, habits history, and settings box cache. This action is irreversible.",
            style: TextStyle(fontFamily: 'Inter', color: themeProvider.textColor, height: 1.4),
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
              onPressed: () async {
                Navigator.of(context).pop();
                // Purge Hive
                await routineProvider.resetAll();
                // Force restart routing to Selection
                if (context.mounted) {
                  Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
                }
              },
              child: const Text(
                "Yes, Purge",
                style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontFamily: 'Outfit'),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final routineProvider = Provider.of<RoutineProvider>(context);
    final notificationProvider = Provider.of<NotificationProvider>(context);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(color: themeProvider.scaffoldBackground),
        child: Stack(
          children: [
            // Ambient design glows
            Positioned(
              top: -60,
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

                    // Title Header
                    Text(
                      "Profile & Settings",
                      style: TextStyle(
                        fontFamily: 'Outfit',
                        fontSize: 28.0,
                        fontWeight: FontWeight.bold,
                        color: themeProvider.textColor,
                      ),
                    ),
                    const SizedBox(height: 4.0),
                    Text(
                      "Customize notifications, preferences & profiles",
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13.0,
                        color: themeProvider.textSubtitleColor,
                      ),
                    ),
                    const SizedBox(height: 20.0),

                    // Scrollable Settings Panel
                    Expanded(
                      child: ListView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: 120.0),
                        children: [
                          // 1. Profile Details Frost Card
                          GlassmorphicContainer(
                            borderRadius: 24.0,
                            padding: const EdgeInsets.all(18.0),
                            child: Row(
                              children: [
                                // Glowing Avatar Initial Card
                                Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(colors: themeProvider.primaryGradient),
                                    boxShadow: [
                                      BoxShadow(
                                        color: themeProvider.primaryGradient[0].withOpacity(0.35),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.person_rounded,
                                      color: Colors.white,
                                      size: 32,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 18.0),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Smart Routine User",
                                        style: TextStyle(
                                          fontFamily: 'Outfit',
                                          fontSize: 18.0,
                                          fontWeight: FontWeight.bold,
                                          color: themeProvider.textColor,
                                        ),
                                      ),
                                      const SizedBox(height: 4.0),
                                      Text(
                                        routineProvider.selectedCategory.isNotEmpty
                                            ? "Lifestyle: ${routineProvider.selectedCategory}"
                                            : "Lifestyle: Not Selected",
                                        style: TextStyle(
                                          fontFamily: 'Inter',
                                          fontSize: 13.0,
                                          color: themeProvider.textSubtitleColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20.0),

                          // 2. Styling Preferences Segment
                          _buildSectionTitle(themeProvider, "App Preferences"),
                          const SizedBox(height: 8.0),
                          GlassmorphicContainer(
                            borderRadius: 20.0,
                            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                            child: Column(
                              children: [
                                // Theme Toggler Switch Tile
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: Icon(
                                    themeProvider.isDarkMode ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                                    color: themeProvider.primaryGradient[0],
                                  ),
                                  title: Text(
                                    "Dark Mode Aesthetics",
                                    style: TextStyle(color: themeProvider.textColor, fontFamily: 'Outfit', fontWeight: FontWeight.w600),
                                  ),
                                  trailing: Switch(
                                    value: themeProvider.isDarkMode,
                                    onChanged: (val) {
                                      themeProvider.toggleTheme();
                                    },
                                    activeColor: themeProvider.primaryGradient[0],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18.0),

                          // 3. System Reminders Segment
                          _buildSectionTitle(themeProvider, "Smart Alarms & Reminders"),
                          const SizedBox(height: 8.0),
                          GlassmorphicContainer(
                            borderRadius: 20.0,
                            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                            child: Column(
                              children: [
                                // Reminders toggle
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: Icon(
                                    notificationProvider.isNotificationsEnabled
                                        ? Icons.notifications_active_rounded
                                        : Icons.notifications_off_rounded,
                                    color: themeProvider.accentGradient[0],
                                  ),
                                  title: Text(
                                    "System Notifications",
                                    style: TextStyle(color: themeProvider.textColor, fontFamily: 'Outfit', fontWeight: FontWeight.w600),
                                  ),
                                  trailing: Switch(
                                    value: notificationProvider.isNotificationsEnabled,
                                    onChanged: (val) {
                                      notificationProvider.toggleNotifications(val);
                                    },
                                    activeColor: themeProvider.accentGradient[0],
                                  ),
                                ),
                                const Divider(height: 8, color: Colors.transparent),

                                // Trigger instant test
                                if (notificationProvider.isNotificationsEnabled)
                                  ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    leading: Icon(Icons.flash_on_rounded, color: themeProvider.primaryGradient[0]),
                                    title: Text(
                                      "Trigger Alarms Test",
                                      style: TextStyle(color: themeProvider.textColor, fontFamily: 'Outfit', fontWeight: FontWeight.w600),
                                    ),
                                    subtitle: Text(
                                      "Trigger an instant test notification sound",
                                      style: TextStyle(color: themeProvider.textSubtitleColor, fontSize: 11),
                                    ),
                                    trailing: Icon(Icons.chevron_right_rounded, color: themeProvider.textColor.withOpacity(0.4)),
                                    onTap: () {
                                      notificationProvider.testNotification();
                                    },
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18.0),

                          // 4. Maintenance / Database resetting
                          _buildSectionTitle(themeProvider, "Database Maintenance"),
                          const SizedBox(height: 8.0),
                          GlassmorphicContainer(
                            borderRadius: 20.0,
                            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                            child: Column(
                              children: [
                                // Rerun selection onboarding
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: Icon(Icons.swap_horizontal_circle_rounded, color: themeProvider.textColor.withOpacity(0.7)),
                                  title: Text(
                                    "Switch Lifestyle Routine",
                                    style: TextStyle(color: themeProvider.textColor, fontFamily: 'Outfit', fontWeight: FontWeight.w600),
                                  ),
                                  subtitle: const Text(
                                    "Re-run selection screen to overwrite with another template",
                                    style: TextStyle(fontSize: 11),
                                  ),
                                  trailing: Icon(Icons.chevron_right_rounded, color: themeProvider.textColor.withOpacity(0.4)),
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (context) => const CategorySelectionScreen(),
                                      ),
                                    );
                                  },
                                ),
                                const Divider(height: 1, color: Colors.black12),

                                // Wipe All cache
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: const Icon(Icons.delete_sweep_rounded, color: Colors.redAccent),
                                  title: const Text(
                                    "Purge All Local Cache",
                                    style: TextStyle(color: Colors.redAccent, fontFamily: 'Outfit', fontWeight: FontWeight.w600),
                                  ),
                                  subtitle: const Text(
                                    "Reset all lists, history, preferences & alarms",
                                    style: TextStyle(color: Colors.redAccent, fontSize: 11),
                                  ),
                                  trailing: const Icon(Icons.chevron_right_rounded, color: Colors.redAccent),
                                  onTap: () => _confirmResetData(context),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 30.0),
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

  Widget _buildSectionTitle(ThemeProvider themeProvider, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4.0, bottom: 4.0),
      child: Text(
        title,
        style: TextStyle(
          fontFamily: 'Outfit',
          fontSize: 14.0,
          fontWeight: FontWeight.bold,
          color: themeProvider.primaryGradient[0],
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
