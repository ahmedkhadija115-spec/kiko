# KIKO CARE

KIKO CARE is a responsive Flutter Hospital Management System with Firebase
Authentication and Cloud Firestore.

## Firebase setup

The project is configured for Firebase project `kiko-5d79a`. The FlutterFire
Web options are generated in `lib/firebase_options.dart`.

From the project directory, install and configure the FlutterFire dependencies:

```powershell
flutter pub add firebase_core firebase_auth cloud_firestore
dart pub global activate flutterfire_cli
flutterfire configure --project=kiko-5d79a --platforms=web
```

If the Firebase CLI is not authenticated:

```powershell
firebase login
```

Deploy the included Firestore rules:

```powershell
firebase deploy --only firestore:rules --project kiko-5d79a
```

Email/Password sign-in must be enabled in Firebase Authentication. The
`kiko-5d79a` project has this provider enabled.

Run the application in Chrome:

```powershell
flutter run -d chrome
```

The app uses FlutterFire Dart packages only; no Firebase JavaScript SDK is used
inside Dart files.
