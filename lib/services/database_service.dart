import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/student.dart';
import '../models/tuition_class.dart';
import '../models/class_student.dart';
import '../models/attendance.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('tuition_tracker.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const intType = 'INTEGER NOT NULL';

    await db.execute('''
      CREATE TABLE students (
        id $idType,
        name $textType,
        phone $textType,
        email $textType,
        created_at $textType
      )
    ''');

    await db.execute('''
      CREATE TABLE classes (
        id $idType,
        name $textType,
        subject $textType,
        schedule $textType,
        created_at $textType
      )
    ''');

    await db.execute('''
      CREATE TABLE class_students (
        id $idType,
        class_id $intType,
        student_id $intType,
        enrolled_at $textType,
        FOREIGN KEY (class_id) REFERENCES classes (id) ON DELETE CASCADE,
        FOREIGN KEY (student_id) REFERENCES students (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE attendance (
        id $idType,
        class_id $intType,
        student_id $intType,
        date $textType,
        is_present $intType,
        notes TEXT,
        FOREIGN KEY (class_id) REFERENCES classes (id) ON DELETE CASCADE,
        FOREIGN KEY (student_id) REFERENCES students (id) ON DELETE CASCADE
      )
    ''');
  }

  // Student operations
  Future<Student> createStudent(Student student) async {
    final db = await database;
    final id = await db.insert('students', student.toMap());
    return student.copyWith(id: id);
  }

  Future<List<Student>> getAllStudents() async {
    final db = await database;
    final result = await db.query('students', orderBy: 'name ASC');
    return result.map((map) => Student.fromMap(map)).toList();
  }

  Future<Student?> getStudent(int id) async {
    final db = await database;
    final maps = await db.query(
      'students',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Student.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateStudent(Student student) async {
    final db = await database;
    return db.update(
      'students',
      student.toMap(),
      where: 'id = ?',
      whereArgs: [student.id],
    );
  }

  Future<int> deleteStudent(int id) async {
    final db = await database;
    return await db.delete(
      'students',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Class operations
  Future<TuitionClass> createClass(TuitionClass tuitionClass) async {
    final db = await database;
    final id = await db.insert('classes', tuitionClass.toMap());
    return tuitionClass.copyWith(id: id);
  }

  Future<List<TuitionClass>> getAllClasses() async {
    final db = await database;
    final result = await db.query('classes', orderBy: 'name ASC');
    return result.map((map) => TuitionClass.fromMap(map)).toList();
  }

  Future<TuitionClass?> getClass(int id) async {
    final db = await database;
    final maps = await db.query(
      'classes',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return TuitionClass.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateClass(TuitionClass tuitionClass) async {
    final db = await database;
    return db.update(
      'classes',
      tuitionClass.toMap(),
      where: 'id = ?',
      whereArgs: [tuitionClass.id],
    );
  }

  Future<int> deleteClass(int id) async {
    final db = await database;
    return await db.delete(
      'classes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Class-Student operations
  Future<ClassStudent> enrollStudent(ClassStudent classStudent) async {
    final db = await database;
    final id = await db.insert('class_students', classStudent.toMap());
    return ClassStudent(
      id: id,
      classId: classStudent.classId,
      studentId: classStudent.studentId,
      enrolledAt: classStudent.enrolledAt,
    );
  }

  Future<List<Student>> getStudentsInClass(int classId) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT s.* FROM students s
      INNER JOIN class_students cs ON s.id = cs.student_id
      WHERE cs.class_id = ?
      ORDER BY s.name ASC
    ''', [classId]);
    return result.map((map) => Student.fromMap(map)).toList();
  }

  Future<List<TuitionClass>> getClassesForStudent(int studentId) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT c.* FROM classes c
      INNER JOIN class_students cs ON c.id = cs.class_id
      WHERE cs.student_id = ?
      ORDER BY c.name ASC
    ''', [studentId]);
    return result.map((map) => TuitionClass.fromMap(map)).toList();
  }

  Future<int> removeStudentFromClass(int classId, int studentId) async {
    final db = await database;
    return await db.delete(
      'class_students',
      where: 'class_id = ? AND student_id = ?',
      whereArgs: [classId, studentId],
    );
  }

  // Attendance operations
  Future<Attendance> createAttendance(Attendance attendance) async {
    final db = await database;
    final id = await db.insert('attendance', attendance.toMap());
    return Attendance(
      id: id,
      classId: attendance.classId,
      studentId: attendance.studentId,
      date: attendance.date,
      isPresent: attendance.isPresent,
      notes: attendance.notes,
    );
  }

  Future<List<Attendance>> getAttendanceForClass(int classId, DateTime date) async {
    final db = await database;
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);
    
    final result = await db.query(
      'attendance',
      where: 'class_id = ? AND date >= ? AND date <= ?',
      whereArgs: [classId, startOfDay.toIso8601String(), endOfDay.toIso8601String()],
    );
    return result.map((map) => Attendance.fromMap(map)).toList();
  }

  Future<List<Attendance>> getAttendanceForStudent(int studentId) async {
    final db = await database;
    final result = await db.query(
      'attendance',
      where: 'student_id = ?',
      whereArgs: [studentId],
      orderBy: 'date DESC',
    );
    return result.map((map) => Attendance.fromMap(map)).toList();
  }

  Future<int> updateAttendance(Attendance attendance) async {
    final db = await database;
    return db.update(
      'attendance',
      attendance.toMap(),
      where: 'id = ?',
      whereArgs: [attendance.id],
    );
  }

  Future<int> deleteAttendance(int id) async {
    final db = await database;
    return await db.delete(
      'attendance',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Export all data as JSON
  Future<Map<String, dynamic>> exportData() async {
    final db = await database;
    
    final students = await db.query('students');
    final classes = await db.query('classes');
    final classStudents = await db.query('class_students');
    final attendance = await db.query('attendance');

    return {
      'students': students,
      'classes': classes,
      'class_students': classStudents,
      'attendance': attendance,
      'exported_at': DateTime.now().toIso8601String(),
    };
  }

  // Import data from JSON
  Future<void> importData(Map<String, dynamic> data) async {
    final db = await database;
    
    await db.delete('attendance');
    await db.delete('class_students');
    await db.delete('students');
    await db.delete('classes');

    if (data['students'] != null) {
      for (var student in data['students']) {
        await db.insert('students', student);
      }
    }

    if (data['classes'] != null) {
      for (var classData in data['classes']) {
        await db.insert('classes', classData);
      }
    }

    if (data['class_students'] != null) {
      for (var cs in data['class_students']) {
        await db.insert('class_students', cs);
      }
    }

    if (data['attendance'] != null) {
      for (var att in data['attendance']) {
        await db.insert('attendance', att);
      }
    }
  }

  Future close() async {
    final db = await database;
    db.close();
  }
}
