import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/mood_entry.dart';

Color moodColor(Mood mood) => switch (mood) {
      Mood.happy => const Color(0xFFFF6B6B),
      Mood.neutral => const Color(0xFF5C6BC0),
      Mood.sad => const Color(0xFF9575CD),
    };

Color moodBackground(Mood mood) => switch (mood) {
      Mood.happy => const Color(0xFFFFF0F0),
      Mood.neutral => const Color(0xFFF0F2FF),
      Mood.sad => const Color(0xFFF8F0FF),
    };

String moodLabel(Mood mood) => switch (mood) {
      Mood.happy => 'Happy',
      Mood.neutral => 'Neutral',
      Mood.sad => 'Sad',
    };

String moodEmoji(Mood mood) => switch (mood) {
      Mood.happy => '😊',
      Mood.neutral => '😐',
      Mood.sad => '😢',
    };

String moodDescription(Mood mood) => switch (mood) {
      Mood.happy => 'Feeling great and positive',
      Mood.neutral => 'Just an ordinary day',
      Mood.sad => 'Could be better',
    };

class AppTheme {
  static const _seedColor = Color(0xFF5C6BC0);

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorSchemeSeed: _seedColor,
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
        textTheme: GoogleFonts.fredokaTextTheme(),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
          backgroundColor: Colors.transparent,
          foregroundColor: Color(0xFF2D3142),
        ),
        cardTheme: CardThemeData(
          elevation: 2,
          shadowColor: Colors.black.withAlpha(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
      );
}
