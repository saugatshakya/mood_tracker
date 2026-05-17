import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mood_tracker/main.dart';
import 'package:mood_tracker/models/mood_entry.dart';
import 'package:mood_tracker/providers/mood_provider.dart';
import 'package:mood_tracker/widgets/timeline_tile.dart';
import 'package:mood_tracker/theme/app_theme.dart';

/// MoodSelector has a repeating pulse animation that never settles.
/// Use pump() with a short frame instead of pumpAndSettle().
Future<void> pumpFrame(WidgetTester tester) => tester.pump(const Duration(milliseconds: 50));

void main() {
  group('MoodProvider — last7', () {
    test('returns 7 slots, all null when no entries', () {
      final provider = MoodProvider(now: () => DateTime(2026, 5, 9));
      final last7 = provider.last7;
      expect(last7.length, 7);
      expect(last7.whereType<MoodEntry>().length, 0);
    });

    test('fills one slot after addEntry', () async {
      SharedPreferences.setMockInitialValues({});
      final provider = MoodProvider(now: () => DateTime(2026, 5, 9));
      await provider.addEntry(Mood.happy);
      final last7 = provider.last7;
      expect(last7.length, 7);
      expect(last7.whereType<MoodEntry>().length, 1);
      // May 9 → i=0 → index 6
      expect(last7[6]!.mood, Mood.happy);
      expect(last7[6]!.date.day, 9);
    });

    test('fills correct slot for any date', () async {
      SharedPreferences.setMockInitialValues({});
      final provider = MoodProvider(now: () => DateTime(2026, 5, 13));
      await provider.addEntry(Mood.sad);
      final last7 = provider.last7;
      // May 13 → i=0 → index 6
      expect(last7[6]!.mood, Mood.sad);
      expect(last7[6]!.date.day, 13);
    });

    test('overwrites same day entry', () async {
      SharedPreferences.setMockInitialValues({});
      final provider = MoodProvider(now: () => DateTime(2026, 5, 9));
      await provider.addEntry(Mood.happy);
      await provider.addEntry(Mood.sad);
      final last7 = provider.last7;
      expect(last7.whereType<MoodEntry>().length, 1);
      expect(last7[6]!.mood, Mood.sad);
    });

    test('last7Dates returns correct sequence', () {
      final provider = MoodProvider(now: () => DateTime(2026, 5, 9));
      final dates = provider.last7Dates;
      expect(dates.length, 7);
      expect(dates[0].day, 3);  // May 3
      expect(dates[6].day, 9);  // May 9
    });
  });

  group('7-day simulation', () {
    late DateTime fakeNow;
    late MoodProvider provider;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      fakeNow = DateTime(2026, 5, 9); // Saturday
      provider = MoodProvider(now: () => fakeNow);
    });

    Future<void> advanceDay() async {
      fakeNow = fakeNow.add(const Duration(days: 1));
    }

    Future<void> pumpApp(WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider.value(
            value: provider,
            child: const MoodTrackerScreen(),
          ),
        ),
      );
      await pumpFrame(tester);
    }

    testWidgets('Day 1 — Saturday: log Happy', (tester) async {
      await pumpApp(tester);
      expect(find.byType(TimelineTile), findsNWidgets(7));

      await provider.addEntry(Mood.happy);
      await pumpFrame(tester);

      // 1 entry filled
      expect(provider.last7.whereType<MoodEntry>().length, 1);
      expect(provider.last7[6]!.mood, Mood.happy);
    });

    testWidgets('Full 7 days — every slot fills with correct mood', (tester) async {
      await pumpApp(tester);

      final moods = [
        Mood.happy,
        Mood.neutral,
        Mood.sad,
        Mood.happy,
        Mood.neutral,
        Mood.sad,
        Mood.happy,
      ];

      for (int day = 0; day < 7; day++) {
        await provider.addEntry(moods[day]);
        await pumpFrame(tester);

        // Always 7 tiles, filled count = day + 1
        expect(find.byType(TimelineTile), findsNWidgets(7));
        expect(
          provider.last7.whereType<MoodEntry>().length,
          day + 1,
          reason: 'Day ${day + 1}: expected ${day + 1} filled entries',
        );

        if (day < 6) {
          await advanceDay();
          await pumpApp(tester);
        }
      }

      // All 7 filled — verify each slot's mood matches
      final last7 = provider.last7;
      for (int i = 0; i < 7; i++) {
        expect(last7[i], isNotNull, reason: 'Slot $i should have an entry');
        expect(last7[i]!.mood, moods[i]);
        expect(moodColor(last7[i]!.mood), isNotNull);
      }
    });

    testWidgets('Tap a past tile triggers pop animation', (tester) async {
      await pumpApp(tester);

      await provider.addEntry(Mood.happy);
      await advanceDay();
      await provider.addEntry(Mood.neutral);
      await advanceDay();
      await provider.addEntry(Mood.sad);
      await pumpFrame(tester);

      final tile = find.byType(TimelineTile).first;
      expect(tile, findsOneWidget);
      await tester.tap(tile);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await pumpFrame(tester);
    });

    testWidgets('Overwrite today — same day, new mood', (tester) async {
      await pumpApp(tester);

      await provider.addEntry(Mood.happy);
      await pumpFrame(tester);
      expect(provider.last7[6]!.mood, Mood.happy);

      await provider.addEntry(Mood.sad);
      await pumpFrame(tester);
      expect(provider.last7[6]!.mood, Mood.sad);
      expect(provider.last7.whereType<MoodEntry>().length, 1);
    });

    testWidgets('Empty tiles show dash icon, filled show CustomPaint', (tester) async {
      await pumpApp(tester);
      // All 7 empty
      expect(find.byIcon(Icons.remove), findsNWidgets(7));

      await provider.addEntry(Mood.happy);
      await pumpFrame(tester);
      // 6 empty, 1 filled
      expect(find.byIcon(Icons.remove), findsNWidgets(6));
      expect(find.byType(CustomPaint), findsWidgets);
    });
  });
}
