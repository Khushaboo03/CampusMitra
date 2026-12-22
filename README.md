# Smart 3D Campus Navigator

Android Flutter application with QR checkpoints, Firebase Auth role dashboards, Cloud Firestore location sync, Unity 3D pathfinding, and a campus chatbot.

## Prerequisites

- Flutter 3.24+ on PATH
- Android SDK (minSdk 21)
- Firebase Android app + `google-services.json`
- Unity 2022.3 LTS export consumed by `flutter_unity_widget`

## Setup

1. Copy your Firebase file to `android/app/google-services.json`.
2. Generate Dart options: `flutterfire configure` (or replace values in `lib/firebase_options.dart`).
3. Export the Unity project as an Android module per [flutter_unity_widget](https://pub.dev/packages/flutter_unity_widget) and place the C# bridge from `unity/FlutterBridge.cs` on a GameObject named `FlutterBridge`.
4. From this folder:

```bash
flutter pub get
flutter run
```

## Firestore collections

Primary collections: `rooms`, `teacher_locations`, `qr_checkpoints`.  
Auth profiles live in `users` (role: Student, Teacher, Administrator).

QR payloads:

- Location checkpoint: `CAMPUS:LOC:<NODE_ID>`
- Teacher room update: `CAMPUS:ROOM:<ROOM_ID>`

Problem Statement: 

## Problem Statement

Students and visitors often find it difficult to locate rooms, teachers, classrooms, and important places inside a large campus.

This project is a mobile application that helps users:

- Find rooms and campus locations easily
- View an interactive 3D campus map
- Navigate from their current location to a destination
- Search for teachers and see their locations
- Check classroom availability
- Scan QR codes placed across the campus
- Get quick help through a chatbot
- Manage campus information based on user roles

In simple words:

**The project solves the problem of confusion and wasted time by providing a smart mobile system for campus navigation and information.**

## Limitations

- Currently works mainly on Android devices.
- Requires a stable internet connection for Firebase login, location updates, and data synchronization.
- The 3D navigation feature depends on accurate and complete Unity campus maps.
- Indoor positioning is not included; the app does not use Bluetooth beacons or indoor GPS.
- QR codes must be placed, maintained, and regularly updated at the correct campus locations.
- Teacher locations depend on manual updates and may not be real-time.
- The chatbot provides predefined responses and cannot understand very complex or context-based questions.
- Classroom availability information depends on the data entered by administrators.
- The app may not work correctly if the campus structure or room information is changed without updating the database.
- Firebase usage may involve cloud service costs when the number of users or data size increases.
- Access to the camera and location services is required for QR scanning and navigation features.
- Large 3D models may increase app size and affect performance on low-end devices.
- The system has not yet been tested extensively with a large number of real users.

## Future Scope

- Add iOS and web application support.
- Integrate GPS, Wi-Fi positioning, or Bluetooth beacons for accurate real-time indoor and outdoor navigation.
- Add live turn-by-turn directions using augmented reality.
- Improve the chatbot using artificial intelligence and natural language processing.
- Add voice-based search and voice navigation.
- Provide real-time teacher availability and automatic timetable updates.
- Add push notifications for class changes, examinations, campus events, and important announcements.
- Support offline maps and caching of frequently used campus information.
- Add multi-language support for students and visitors.
- Add event, parking, cafeteria, hostel, and transportation information.
- Provide an administrator dashboard with usage reports and analytics.
- Improve security using stronger authentication, user verification, and role-based access control.
- Add emergency navigation and safety alerts.
- Enable automated QR code generation and validation.
- Integrate accessibility features such as screen-reader support and high-contrast mode.
- Allow users to save favorite rooms, frequently visited locations, and recent searches.
- Add social features such as student communities or campus-based groups.
- Include live bus tracking and transportation schedules.
- Allow parents or authorized staff to track campus events and resources.
