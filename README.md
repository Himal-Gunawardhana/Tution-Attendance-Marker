# Tuition Tracker

A Flutter mobile application for tracking student attendance in tuition classes.

## Features

- **Class Management**: Add, view, and delete tuition classes with details like subject and schedule
- **Student Management**: Add and manage student information including name, phone, and email
- **Student Enrollment**: Assign students to specific classes
- **Attendance Tracking**: Mark daily attendance for students in each class with visual indicators
- **Data Backup**: Export all data to a JSON file for backup
- **Data Restore**: Import previously exported data to restore or transfer data
- **Local Storage**: All data is stored locally using SQLite database

## Getting Started

### Prerequisites

- Flutter SDK (3.0.0 or higher)
- Android Studio or VS Code with Flutter extensions
- An Android/iOS device or emulator

### Installation

1. Clone or download this repository

2. Navigate to the project directory:
   ```bash
   cd "Tution Tracker"
   ```

3. Get Flutter dependencies:
   ```bash
   flutter pub get
   ```

4. Run the app:
   ```bash
   flutter run
   ```

## How to Use

### Adding Classes

1. Navigate to the "Classes" tab
2. Tap the "+" button
3. Enter class name, subject, and schedule
4. Tap "Add"

### Adding Students

1. Navigate to the "Students" tab
2. Tap the "+" button
3. Enter student name, phone, and email
4. Tap "Add"

### Enrolling Students in Classes

1. Navigate to the "Classes" tab
2. Tap on a class to view details
3. Tap the "Add" button under "Enrolled Students"
4. Select a student from the dropdown
5. Tap "Add"

### Marking Attendance

1. Navigate to the "Classes" tab
2. Tap on a class
3. Tap "Mark Attendance"
4. Select the date (defaults to today)
5. Toggle the switch or tap on each student to mark present/absent
6. Attendance is saved automatically

### Exporting Data

1. Navigate to the "Data" tab
2. Tap "Export Data"
3. The app will create a JSON backup file and show you the location
4. On Android, the file is typically saved to `/storage/emulated/0/Android/data/com.example.tuition_tracker/files/`

### Importing Data

1. Navigate to the "Data" tab
2. Tap "Import Data"
3. Select a previously exported JSON file
4. Confirm the import (this will replace all existing data)

## Project Structure

```
lib/
├── main.dart                          # App entry point
├── models/                            # Data models
│   ├── student.dart
│   ├── tuition_class.dart
│   ├── class_student.dart
│   └── attendance.dart
├── services/                          # Business logic
│   └── database_service.dart
└── screens/                           # UI screens
    ├── home_screen.dart
    ├── classes_screen.dart
    ├── students_screen.dart
    ├── class_detail_screen.dart
    ├── attendance_screen.dart
    └── data_management_screen.dart
```

## Dependencies

- **sqflite**: Local SQLite database
- **path_provider**: Access to device directories
- **file_picker**: Pick files for import
- **permission_handler**: Handle storage permissions
- **intl**: Date formatting

## Database Schema

The app uses SQLite with the following tables:

- **students**: Student information
- **classes**: Tuition class details
- **class_students**: Many-to-many relationship between classes and students
- **attendance**: Attendance records

## Permissions

The app requires storage permissions to export and import data:
- `READ_EXTERNAL_STORAGE`
- `WRITE_EXTERNAL_STORAGE`
- `MANAGE_EXTERNAL_STORAGE` (Android 11+)

## Future Enhancements

Potential features for future versions:
- Attendance reports and statistics
- SMS/Email notifications to parents
- Payment tracking
- Cloud backup integration
- Multi-device sync
- Custom attendance notes
- Export to PDF/Excel

## License

This project is open source and available for personal and educational use.

## Support

For issues or questions, please create an issue in the repository.
