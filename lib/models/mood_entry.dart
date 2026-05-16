enum Mood { happy, neutral, sad }

extension MoodColor on Mood {
  int get jsonValue => index;
  static Mood fromJsonValue(int value) => Mood.values[value];
}

class MoodEntry {
  final DateTime date;
  final Mood mood;

  MoodEntry({required this.date, required this.mood});

  factory MoodEntry.fromJson(Map<String, dynamic> json) {
    return MoodEntry(
      date: DateTime.parse(json['date'] as String),
      mood: Mood.values[json['mood'] as int],
    );
  }

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'mood': mood.index,
      };
}
