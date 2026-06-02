# Chiniqish Monitori ❄️

> A cold-hardening habit tracker — follow a structured body-tempering program, watch video lessons, track streaks, and get AI guidance.

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-FFCA28?logo=firebase&logoColor=black)
![Gemini](https://img.shields.io/badge/AI-Gemini-8E75B2?logo=googlegemini&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-green)

Cold-exposure and hardening (*"chiniqish"*) practices are easy to start and easy to quit. Chiniqish Monitori adds the structure that makes the habit stick: a step-by-step program, video lessons, progress charts, and a **Gemini** AI guide — wrapped in a glassmorphism UI with offline caching.

## ✨ Features
- 🧊 Step-by-step **hardening program** with streaks
- 🎥 Video lessons (YouTube + local)
- 📊 Progress charts and percent indicators
- 🤖 **Gemini** AI guidance with Markdown answers
- 🪟 Glassmorphism UI, offline-friendly via Hive

## 🛠️ Tech Stack
- **Language:** Dart · **Framework:** Flutter (Android, web)
- **State:** provider
- **Backend:** Firebase (Auth, Firestore, Storage, Messaging, Remote Config)
- **AI:** google_generative_ai (Gemini)
- **Media:** youtube_player_flutter, video_player, chewie
- **UI:** glassmorphism, percent_indicator, fl_chart, shimmer

## 📁 Project Structure
```
lib/
├── app/            # app shell / root widgets
├── config/         # theme, routes, constants
├── models/
├── services/       # Firebase, AI, video, storage
├── widgets/
├── landing_page/   # web landing
└── main.dart
```

## 🚀 Getting Started
```bash
flutter pub get
flutter run                       # development
flutter build apk --release       # Play Store
flutter build web --release       # then: firebase deploy --only hosting
```

---

<div align="center">

**Powered by [ARZUCODER](https://arzucoder.uz)** ⚡

</div>
