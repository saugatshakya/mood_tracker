import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/mood_entry.dart';

class MoodProvider extends ChangeNotifier {
  final DateTime Function() _now;
  List<MoodEntry> _entries = [];

  MoodProvider({DateTime Function()? now}) : _now = now ?? (() => DateTime.now());

  List<MoodEntry> get entries => List.unmodifiable(_entries);

  List<DateTime> get last7Dates {
    final today = _now();
    return List.generate(7, (i) => DateTime(today.year, today.month, today.day - (6 - i)));
  }

  List<MoodEntry?> get last7 {
    final today = _now();
    final result = <MoodEntry?>[];
    for (int i = 6; i >= 0; i--) {
      final date = DateTime(today.year, today.month, today.day - i);
      final entry = _entries.cast<MoodEntry?>().firstWhere(
            (e) =>
                e!.date.year == date.year &&
                e.date.month == date.month &&
                e.date.day == date.day,
            orElse: () => null,
          );
      result.add(entry);
    }
    return result;
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('mood_entries');
    if (raw != null) {
      final list = jsonDecode(raw) as List<dynamic>;
      _entries = list
          .map((e) => MoodEntry.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    _fillMissingDays();
    await _save();
    notifyListeners();
  }

  void _fillMissingDays() {
    final today = _now();
    final moods = [Mood.happy, Mood.neutral, Mood.sad, Mood.happy, Mood.neutral, Mood.sad, Mood.happy];
    for (int i = 6; i >= 0; i--) {
      final date = DateTime(today.year, today.month, today.day - i);
      final exists = _entries.any(
        (e) =>
            e.date.year == date.year &&
            e.date.month == date.month &&
            e.date.day == date.day,
      );
      if (!exists) {
        _entries.add(MoodEntry(date: date, mood: moods[6 - i]));
      }
    }
  }

  Future<void> addEntry(Mood mood) async {
    final today = _now();
    final date = DateTime(today.year, today.month, today.day);
    _entries.removeWhere(
      (e) =>
          e.date.year == date.year &&
          e.date.month == date.month &&
          e.date.day == date.day,
    );
    _entries.add(MoodEntry(date: date, mood: mood));
    await _save();
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(_entries.map((e) => e.toJson()).toList());
    await prefs.setString('mood_entries', raw);
  }
}
