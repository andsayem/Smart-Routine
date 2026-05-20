import 'package:flutter/material.dart';
import '../services/database_service.dart';

class ThemeProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService();
  bool _isDarkMode = true; // Dark mode is default for premium cyberpunk/glassmorphic look!

  bool get isDarkMode => _isDarkMode;

  ThemeProvider() {
    _isDarkMode = _db.getSetting('is_dark_mode', true) as bool;
  }

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    await _db.saveSetting('is_dark_mode', _isDarkMode);
    notifyListeners();
  }

  // --- Theme Styling Constants ---
  List<Color> get primaryGradient => [
        const Color(0xFF8A2387), // Velvet Violet
        const Color(0xFFE94057), // Neon Coral
        const Color(0xFFF27121), // Sunset Orange
      ];

  List<Color> get accentGradient => [
        const Color(0xFF00c6ff), // Electric Cyan
        const Color(0xFF0072ff), // Neon Blue
      ];

  List<Color> get cardGradient => _isDarkMode
      ? [
          const Color(0xFF1E1E2E).withOpacity(0.55),
          const Color(0xFF11111E).withOpacity(0.35),
        ]
      : [
          const Color(0xFFFFFFFF).withOpacity(0.65),
          const Color(0xFFF3F3FA).withOpacity(0.45),
        ];

  Color get borderGlowColor => _isDarkMode
      ? const Color(0xFF8A2387).withOpacity(0.2)
      : const Color(0xFF0072ff).withOpacity(0.15);

  Color get scaffoldBackground => _isDarkMode
      ? const Color(0xFF0A0A12) // Very deep navy-black
      : const Color(0xFFF4F6FC); // Crisp modern light blue-gray

  Color get textColor => _isDarkMode ? Colors.white : const Color(0xFF1E1E30);
  Color get textSubtitleColor => _isDarkMode ? const Color(0xFF9E9EAF) : const Color(0xFF6E6E82);

  Color get glassBorder => _isDarkMode
      ? Colors.white.withOpacity(0.08)
      : Colors.black.withOpacity(0.06);

  Color get glassHighlight => _isDarkMode
      ? Colors.white.withOpacity(0.05)
      : Colors.white.withOpacity(0.2);

  ThemeData get currentTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: _isDarkMode ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: scaffoldBackground,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF8A2387),
        brightness: _isDarkMode ? Brightness.dark : Brightness.light,
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.bold),
        titleLarge: TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.w600),
        bodyLarge: TextStyle(fontFamily: 'Inter'),
        bodyMedium: TextStyle(fontFamily: 'Inter'),
      ),
    );
  }
}
