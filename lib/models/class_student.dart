class ClassStudent {
  final int? id;
  final int classId;
  final int studentId;
  final DateTime enrolledAt;

  ClassStudent({
    this.id,
    required this.classId,
    required this.studentId,
    required this.enrolledAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'class_id': classId,
      'student_id': studentId,
      'enrolled_at': enrolledAt.toIso8601String(),
    };
  }

  factory ClassStudent.fromMap(Map<String, dynamic> map) {
    return ClassStudent(
      id: map['id'] as int?,
      classId: map['class_id'] as int,
      studentId: map['student_id'] as int,
      enrolledAt: DateTime.parse(map['enrolled_at'] as String),
    );
  }
}
