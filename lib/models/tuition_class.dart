class TuitionClass {
  final int? id;
  final String name;
  final String subject;
  final String schedule;
  final DateTime createdAt;

  TuitionClass({
    this.id,
    required this.name,
    required this.subject,
    required this.schedule,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'subject': subject,
      'schedule': schedule,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory TuitionClass.fromMap(Map<String, dynamic> map) {
    return TuitionClass(
      id: map['id'] as int?,
      name: map['name'] as String,
      subject: map['subject'] as String,
      schedule: map['schedule'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  TuitionClass copyWith({
    int? id,
    String? name,
    String? subject,
    String? schedule,
    DateTime? createdAt,
  }) {
    return TuitionClass(
      id: id ?? this.id,
      name: name ?? this.name,
      subject: subject ?? this.subject,
      schedule: schedule ?? this.schedule,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
