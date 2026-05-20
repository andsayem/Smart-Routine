import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/prayer_provider.dart';
import '../widgets/glassmorphic_container.dart';
import '../widgets/glowing_background_blob.dart';
import '../widgets/success_celebration.dart';

class PrayerTimeScreen extends StatefulWidget {
  const PrayerTimeScreen({super.key});

  @override
  State<PrayerTimeScreen> createState() => _PrayerTimeScreenState();
}

class _PrayerTimeScreenState extends State<PrayerTimeScreen> {
  Timer? _timer;
  String _countdownStr = "Calculating...";
  String _nextPrayerName = "";

  @override
  void initState() {
    super.initState();
    _startCountdownTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // --- LIVE TIMER PARSING NEXT PRAYER COUNTDOWN ---
  void _startCountdownTimer() {
    _timer = Timer.periodic(const Duration(seconds: 30), (timer) {
      _updateCountdown();
    });
    // Run immediately on init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateCountdown();
    });
  }

  void _updateCountdown() {
    final prayerProvider = Provider.of<PrayerProvider>(context, listen: false);
    final state = prayerProvider.currentState;
    if (state == null || state.prayers.isEmpty) return;

    final now = DateTime.now();
    final currentMinutes = now.hour * 60 + now.minute;

    int parseTimeToMinutes(String timeStr) {
      try {
        final parts = timeStr.split(" ");
        final timeParts = parts[0].split(":");
        int hour = int.parse(timeParts[0]);
        final int minute = int.parse(timeParts[1]);

        if (parts[1].toUpperCase() == "PM" && hour != 12) hour += 12;
        if (parts[1].toUpperCase() == "AM" && hour == 12) hour = 0;

        return hour * 60 + minute;
      } catch (e) {
        return 0;
      }
    }

    String nextName = "";
    int minDiff = 99999;

    for (var p in state.prayers) {
      if (p.name == "Sunrise") continue; // Sunrise is astronomical, not a ritual prayer prayer!
      final pMin = parseTimeToMinutes(p.time);
      final diff = pMin - currentMinutes;

      if (diff > 0 && diff < minDiff) {
        minDiff = diff;
        nextName = p.name;
      }
    }

    // If no prayer is ahead today, the next prayer is Fajr tomorrow!
    if (nextName.isEmpty) {
      final fajr = state.prayers.firstWhere((p) => p.name == "Fajr");
      final fajrMin = parseTimeToMinutes(fajr.time);
      minDiff = (1440 - currentMinutes) + fajrMin; // time until midnight + time to Fajr
      nextName = "Fajr";
    }

    final hours = minDiff ~/ 60;
    final minutes = minDiff % 60;

    if (mounted) {
      setState(() {
        _nextPrayerName = nextName;
        _countdownStr = hours > 0 ? "${hours}h ${minutes}m" : "${minutes}m";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final prayerProvider = Provider.of<PrayerProvider>(context);
    final state = prayerProvider.currentState;

    // Emerald-Gold Themed linear gradients for beautiful Islamic visuals
    final List<Color> islamicColors = themeProvider.isDarkMode
        ? [const Color(0xFF0F3A20).withOpacity(0.65), const Color(0xFF071F10).withOpacity(0.45)]
        : [const Color(0xFFE8F5E9).withOpacity(0.75), const Color(0xFFC8E6C9).withOpacity(0.55)];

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
                width: 260,
                height: 260,
                color: const Color(0xFF00FF87).withOpacity(0.08), // Emerald Green glow!
                blurRadius: 80,
              ),
            ),
            Positioned(
              bottom: 80,
              right: -60,
              child: GlowingBackgroundBlob(
                width: 250,
                height: 250,
                color: const Color(0xFFFFD700).withOpacity(0.06), // Gold glow!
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Prayers & Alarms",
                              style: TextStyle(
                                fontFamily: 'Outfit',
                                fontSize: 28.0,
                                fontWeight: FontWeight.bold,
                                color: themeProvider.textColor,
                              ),
                            ),
                            const SizedBox(height: 4.0),
                            Text(
                              "Stay aligned with your spiritual routine",
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 13.0,
                                color: themeProvider.textSubtitleColor,
                              ),
                            ),
                          ],
                        ),
                        // Moon crescent icon
                        Icon(
                          Icons.brightness_3_rounded,
                          color: const Color(0xFFFFD700).withOpacity(0.9), // Gold color
                          size: 26,
                        ),
                      ],
                    ),
                    const SizedBox(height: 18.0),

                    // Live Countdown Panel
                    if (_nextPrayerName.isNotEmpty)
                      GlassmorphicContainer(
                        borderRadius: 22.0,
                        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 14.0),
                        customGradient: islamicColors,
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFFFFD700).withOpacity(0.15),
                              ),
                              child: const Icon(
                                Icons.hourglass_top_rounded,
                                color: Color(0xFFFFD700),
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 18.0),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Next Prayer Alert",
                                  style: TextStyle(
                                    fontFamily: 'Outfit',
                                    fontSize: 14.0,
                                    color: themeProvider.textColor.withOpacity(0.65),
                                  ),
                                ),
                                const SizedBox(height: 4.0),
                                Row(
                                  children: [
                                    Text(
                                      _nextPrayerName,
                                      style: TextStyle(
                                        fontFamily: 'Outfit',
                                        fontSize: 20.0,
                                        fontWeight: FontWeight.bold,
                                        color: themeProvider.textColor,
                                      ),
                                    ),
                                    Text(
                                      " in ",
                                      style: TextStyle(
                                        fontFamily: 'Inter',
                                        fontSize: 16.0,
                                        color: themeProvider.textColor.withOpacity(0.7),
                                      ),
                                    ),
                                    Text(
                                      _countdownStr,
                                      style: const TextStyle(
                                        fontFamily: 'Outfit',
                                        fontSize: 20.0,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFFFFD700), // Glowing Gold
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 16.0),

                    // Main scrollable rows + Tasbih Panel
                    Expanded(
                      child: ListView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: 120.0),
                        children: [
                          // 1. Prayer Rows
                          if (state != null)
                            ...state.prayers.map((prayer) {
                              final isCompleted = prayer.isCompleted;
                              final isMuted = prayer.isMuted;

                              return Container(
                                margin: const EdgeInsets.only(bottom: 10.0),
                                child: GlassmorphicContainer(
                                  borderRadius: 18.0,
                                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                                  child: Row(
                                    children: [
                                      // 1. Tactile check
                                      GestureDetector(
                                        onTap: () {
                                          prayerProvider.togglePrayer(prayer.name);
                                          if (!isCompleted) {
                                            SuccessCelebration.of(context)?.trigger();
                                          }
                                        },
                                        child: AnimatedContainer(
                                          duration: const Duration(milliseconds: 250),
                                          width: 26,
                                          height: 26,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            gradient: isCompleted
                                                ? const LinearGradient(colors: [Color(0xFF00FF87), Color(0xFF60EFA0)])
                                                : null,
                                            border: Border.all(
                                              color: isCompleted
                                                  ? Colors.transparent
                                                  : themeProvider.textColor.withOpacity(0.2),
                                              width: 1.5,
                                            ),
                                          ),
                                          child: isCompleted
                                              ? const Icon(Icons.check, color: Colors.white, size: 14)
                                              : null,
                                        ),
                                      ),
                                      const SizedBox(width: 16.0),

                                      // 2. Prayer Name & Time
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              prayer.name,
                                              style: TextStyle(
                                                fontFamily: 'Outfit',
                                                fontSize: 16.0,
                                                fontWeight: FontWeight.bold,
                                                color: themeProvider.textColor,
                                              ),
                                            ),
                                            const SizedBox(height: 2.0),
                                            Text(
                                              prayer.time,
                                              style: TextStyle(
                                                fontFamily: 'Inter',
                                                fontSize: 13.0,
                                                color: themeProvider.textSubtitleColor,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),

                                      // 3. Audio Alarm Mute Selector
                                      IconButton(
                                        icon: Icon(
                                          isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                                          color: isMuted
                                              ? themeProvider.textColor.withOpacity(0.3)
                                              : themeProvider.primaryGradient[0].withOpacity(0.8),
                                        ),
                                        onPressed: () {
                                          prayerProvider.toggleMute(prayer.name);
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                          const SizedBox(height: 12.0),

                          // 2. Digital Tasbih Counter Panel
                          if (state != null)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 24.0),
                              child: GlassmorphicContainer(
                                borderRadius: 24.0,
                                hasGlow: true,
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          "📿 Digital Tasbih Counter",
                                          style: TextStyle(
                                            fontFamily: 'Outfit',
                                            fontSize: 16.0,
                                            fontWeight: FontWeight.bold,
                                            color: themeProvider.textColor,
                                          ),
                                        ),
                                        
                                        // Target selector options (33 / 100)
                                        Row(
                                          children: [33, 100].map((targ) {
                                            final isSel = state.tasbihTarget == targ;
                                            return GestureDetector(
                                              onTap: () {
                                                prayerProvider.changeTasbihTarget(targ);
                                              },
                                              child: Container(
                                                margin: const EdgeInsets.only(left: 8.0),
                                                padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
                                                decoration: BoxDecoration(
                                                  borderRadius: BorderRadius.circular(10),
                                                  gradient: isSel ? const LinearGradient(colors: [Color(0xFF00FF87), Color(0xFF60EFA0)]) : null,
                                                  color: isSel ? null : themeProvider.textColor.withOpacity(0.06),
                                                ),
                                                child: Text(
                                                  targ.toString(),
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.bold,
                                                    color: isSel ? Colors.white : themeProvider.textColor.withOpacity(0.6),
                                                  ),
                                                ),
                                              ),
                                            );
                                          }).toList(),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 18.0),

                                    // Large Tasbih Click Ring (Spring Pop)
                                    GestureDetector(
                                      onTap: () {
                                        prayerProvider.incrementTasbih();
                                        // Trigger small starburst celebration on complete!
                                        if (state.tasbihCount == state.tasbihTarget - 1) {
                                          SuccessCelebration.of(context)?.trigger();
                                        }
                                      },
                                      child: Container(
                                        width: 140,
                                        height: 140,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          gradient: LinearGradient(
                                            colors: themeProvider.isDarkMode
                                                ? [const Color(0xFF1B4D2F), const Color(0xFF0F3A20)]
                                                : [const Color(0xFFC8E6C9), const Color(0xFFA5D6A7)],
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: const Color(0xFF00FF87).withOpacity(0.2),
                                              blurRadius: 20,
                                              spreadRadius: 1,
                                            ),
                                          ],
                                          border: Border.all(color: const Color(0xFF00FF87).withOpacity(0.4), width: 3),
                                        ),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              state.tasbihCount.toString(),
                                              style: TextStyle(
                                                fontFamily: 'Outfit',
                                                fontSize: 38.0,
                                                fontWeight: FontWeight.bold,
                                                color: themeProvider.textColor,
                                              ),
                                            ),
                                            Text(
                                              "of ${state.tasbihTarget}",
                                              style: TextStyle(
                                                fontFamily: 'Inter',
                                                fontSize: 12.0,
                                                color: themeProvider.textSubtitleColor,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 16.0),

                                    // Reset Button
                                    TextButton.icon(
                                      icon: Icon(Icons.refresh_rounded, size: 16, color: themeProvider.textColor.withOpacity(0.5)),
                                      label: Text(
                                        "Reset Counter",
                                        style: TextStyle(
                                          fontFamily: 'Outfit',
                                          fontWeight: FontWeight.bold,
                                          color: themeProvider.textColor.withOpacity(0.6),
                                        ),
                                      ),
                                      onPressed: () {
                                        prayerProvider.resetTasbih();
                                      },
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
            ),
          ],
        ),
      ),
    );
  }
}
