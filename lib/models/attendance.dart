class Attendance {
  final int? id;
  final int classId;
  final int studentId;
  final DateTime date;
  final bool isPresent;
  final String? notes;

  Attendance({
    this.id,
    required this.classId,
    required this.studentId,
    required this.date,
    required this.isPresent,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'class_id': classId,
      'student_id': studentId,
      'date': date.toIso8601String(),
      'is_present': isPresent ? 1 : 0,
      'notes': notes,
    };
  }

  factory Attendance.fromMap(Map<String, dynamic> map) {
    return Attendance(
      id: map['id'] as int?,
      classId: map['class_id'] as int,
      studentId: map['student_id'] as int,
      date: DateTime.parse(map['date'] as String),
      isPresent: map['is_present'] == 1,
      notes: map['notes'] as String?,
    );
  }
}
