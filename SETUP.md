# Setup Guide - Tuition Tracker

## Quick Start Guide

### Step 1: Verify Flutter Installation

Make sure you have Flutter installed on your system. Open a terminal and run:

```bash
flutter --version
```

If Flutter is not installed, download it from [flutter.dev](https://flutter.dev/docs/get-started/install)

### Step 2: Navigate to Project Directory

```bash
cd "/Users/himalgunawardhana/Documents/dev/Tution Tracker"
```

### Step 3: Get Dependencies (Already Done)

The dependencies have already been installed, but if you need to refresh them:

```bash
flutter pub get
```

### Step 4: Check Connected Devices

Make sure you have either:
- An Android/iOS device connected via USB with USB debugging enabled, OR
- An Android emulator running, OR
- An iOS simulator running (macOS only)

Check available devices:

```bash
flutter devices
```

### Step 5: Run the App

To run the app on a connected device or emulator:

```bash
flutter run
```

To run in release mode (faster performance):

```bash
flutter run --release
```

## Building the App

### Build APK for Android

To build an APK file for distribution:

```bash
flutter build apk --release
```

The APK will be located at: `build/app/outputs/flutter-apk/app-release.apk`

### Build App Bundle for Google Play Store

```bash
flutter build appbundle --release
```

The app bundle will be located at: `build/app/outputs/bundle/release/app-release.aab`

### Build for iOS (macOS only)

```bash
flutter build ios --release
```

## Troubleshooting

### Android Issues

1. **Gradle build fails**: Make sure you have Java JDK 11 or higher installed
2. **Permission denied**: Enable storage permissions in phone settings
3. **App crashes on startup**: Check Android version (minimum API 21 / Android 5.0)

### Common Flutter Issues

1. **Dependencies conflict**: Run `flutter pub upgrade --major-versions`
2. **Build errors**: Run `flutter clean` then `flutter pub get`
3. **Hot reload not working**: Stop the app and run `flutter run` again

### Testing Import/Export on Android

1. Export data creates a file in the app's external storage directory
2. To access exported files, use a file manager app or connect to computer via USB
3. The export path is typically: `/storage/emulated/0/Android/data/com.example.tuition_tracker/files/`

## App Features Overview

### 1. Classes Tab
- View all tuition classes
- Add new classes with name, subject, and schedule
- Delete existing classes
- Tap on a class to view details and enrolled students

### 2. Students Tab
- View all registered students
- Add new students with name, phone, and email
- Delete students from the system

### 3. Class Details
- View students enrolled in a specific class
- Add students to the class
- Remove students from the class
- Navigate to attendance marking

### 4. Attendance Marking
- Select a date to mark attendance
- Toggle student presence/absence with a switch
- View present/absent count
- Attendance is automatically saved

### 5. Data Management
- Export all data to a JSON backup file
- Import data from a previously exported file
- Warning: Import replaces all existing data

## Database Structure

The app uses SQLite database with these tables:

- **students**: Student information (id, name, phone, email, created_at)
- **classes**: Class details (id, name, subject, schedule, created_at)
- **class_students**: Links students to classes (id, class_id, student_id, enrolled_at)
- **attendance**: Attendance records (id, class_id, student_id, date, is_present, notes)

## Development Tips

### Hot Reload
Press `r` in the terminal while the app is running to hot reload changes

### Full Restart
Press `R` in the terminal for a full restart

### Debug Mode
Run with `flutter run` to enable debug mode with performance overlay

### View Logs
```bash
flutter logs
```

## Next Steps

1. Test the app thoroughly on your device
2. Customize the app icon (replace files in `android/app/src/main/res/mipmap-*/`)
3. Update the package name in `android/app/build.gradle` if needed
4. Configure signing for release builds (for Play Store distribution)

## Need Help?

If you encounter any issues:
1. Check the Flutter documentation: https://flutter.dev/docs
2. Review the README.md file for feature descriptions
3. Check console output for error messages

Enjoy using Tuition Tracker!
