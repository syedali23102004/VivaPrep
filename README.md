# VivaPrep

VivaPrep is a Flutter app that helps computer science students prepare for viva and quiz-based exams. Students pick a subject, take a timed multiple-choice quiz, review their answers, and track their progress over time.

## Features

- **Authentication:** register and log in with email and password, or sign in with Google (Firebase Authentication)
- **16 subjects** with built-in question banks:
  - Data Structures, Algorithms, OOP, DBMS, Operating Systems, Computer Networks
  - Software Engineering, Artificial Intelligence, Discrete Mathematics, Theory of Automata
  - Programming Fundamentals (C/C++), Python Programming, Web Development, Mobile App Development
  - Computer Organization & Architecture, Information Security
- **Quiz flow:** choose a subject, answer questions, see your result, and review correct and incorrect answers
- **Progress tracking:** quiz attempts are saved to your account and shown in the Progress tab
- **Student classes:** join a class using a join code
- **Dark mode:** theme preference is saved on the device
- **Cross-platform:** Android, iOS, web, Windows, macOS and Linux (Flutter)

## App structure

The student area has five tabs: **Home**, **Practice**, **Classes**, **Progress** and **Profile**.

```
lib/
├── data/          # question banks and subject list
├── models/        # Question, QuizAttempt, ClassRoom, ClassMember
├── screens/       # login, register, home and student screens
├── services/      # Firebase auth, attempts, classes
├── theme/         # colors, text styles, light/dark themes
├── utils/         # auth helpers, progress calculator, join codes
└── widgets/       # reusable buttons, text fields, learning widgets
test/              # unit and widget tests
```

## Getting started

### Requirements

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable channel)
- A Firebase project with **Authentication** (Email/Password and Google) and **Cloud Firestore** enabled

### Setup

1. Clone the repository:
   ```bash
   git clone https://github.com/syedali23102004/VivaPrep.git
   cd VivaPrep
   ```
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Connect your own Firebase project. The easiest way is the FlutterFire CLI, which generates `lib/firebase_options.dart`:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
4. For Android, place your `google-services.json` in `android/app/`. This file is not committed to the repository.
5. Deploy the Firestore rules from `firestore.rules` to your Firebase project.
6. Run the app:
   ```bash
   flutter run -d chrome     # web
   flutter run               # connected Android/iOS device or emulator
   ```

Google sign-in on Android needs your SHA-1 fingerprint added in the Firebase console.

## Testing

Run static analysis and the full test suite:

```bash
flutter analyze
flutter test
```

The tests cover:

- Email, password and name validation
- Authentication service behavior and the login and register screens (Firebase is mocked, so no internet is needed)
- Quiz screen behavior and score calculation
- Progress calculation
- Question bank integrity
- Class and join code logic

Google sign-in and live Firestore reads and writes are not covered by the automated tests and should be checked manually on a real device or browser.

## Tech stack

- Flutter and Dart
- Firebase Authentication
- Cloud Firestore
- shared_preferences (theme setting)

## Author

Syed Ali — [@syedali23102004](https://github.com/syedali23102004)
