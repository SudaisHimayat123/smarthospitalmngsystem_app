# Firebase setup for Smart Hospital Management System

The app is wired to initialize Firebase with a safe placeholder configuration so it can build and run in development.

## What is already configured
- Firebase Core initialization in the app entrypoint
- Firebase options for Android, iOS, macOS, Windows, and Web
- Google services config for Android
- Firebase auth, Firestore, Storage, and image picker dependencies

## To connect to a real Firebase project
1. Create a Firebase project in the Firebase console.
2. Register the Android, iOS, and Web apps.
3. Download the real Google services files:
   - Android: android/app/google-services.json
   - iOS: ios/Runner/GoogleService-Info.plist
4. Replace the placeholder values in lib/firebase_options.dart with the values from your project.
5. Enable Authentication, Firestore, and Storage in Firebase Console.
6. Run:
   - flutter pub get
   - flutter run
