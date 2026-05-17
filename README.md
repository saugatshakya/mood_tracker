# Mood Tracker

A Flutter web app for logging and visualizing daily moods.

Log how you're feeling each day and see your week at a glance with a 7-day timeline. Moods are drawn as hand-crafted face expressions using CustomPainter, persisted to the browser via SharedPreferences, and deployed on Vercel.

## Features

- **3 mood states** — Happy, Neutral, Sad with distinct animated face expressions
- **7-day timeline** — Horizontal scrollable view of your week with spin + glow tap animations
- **Mood selector** — Large animated face with progress ring and bottom sheet picker
- **Persistent data** — Entries stored in localStorage via SharedPreferences
- **Demo data** — 7 days of sample moods seeded on first launch so the timeline is never empty

## Tech Stack

| Layer | Choice |
|---|---|
| Framework | Flutter (web) |
| State | Provider + ChangeNotifier |
| Persistence | SharedPreferences |
| Typography | Fredoka (body), Righteous (display) |
| Deployment | Vercel |

## Getting Started

```bash
flutter pub get
flutter run -d chrome
```

## Tests

11 tests covering the provider layer (last7 date matching, upsert, overwrite) and widget integration (7-day simulation with injectable clock, tap animations, empty/filled tile states):

```bash
flutter test
```

## Live

https://moodtracker-eight-rho.vercel.app

## Deployment

```bash
flutter build web
vercel --prod
```
