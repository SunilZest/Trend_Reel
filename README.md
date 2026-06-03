# Trend Reel (Flutter)

A TikTok/Instagram Reels style Flutter app usinrg GetX and Firebase Firestore.

Setup (high level):

1. Install Flutter SDK (see flutter.dev).
2. In this project folder run `flutter pub get`.
3. Configure Firebase for your platforms using FlutterFire CLI:

```bash
dart pub global activate flutterfire_cli
flutterfire configure --project=trend-reel
```

This will generate `lib/firebase_options.dart` and wire native config files. If you prefer manual setup, add `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) as usual.

4. Run the app:

```bash
flutter run
```

Notes:
- This repo includes a placeholder `lib/firebase_options.dart`. Run `flutterfire configure` to replace it with your project configuration.
- The `reels` Firestore collection should contain documents with fields: `id`, `username`, `profileImage`, `videoUrl`, `caption`, `likes`, `comments`, `createdAt`.
