# Exam Starter

Flutter + Firebase starter (Android, iOS).

## Setup
    flutter pub get
    firebase login
    dart pub global activate flutterfire_cli
    flutterfire configure --platforms=android,ios
    flutter run

In the Firebase console, enable Authentication (Email/Password) and create a Firestore database.

    firebase deploy --only firestore:rules --project YOUR_PROJECT_ID
