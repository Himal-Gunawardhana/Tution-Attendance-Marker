import 'package:flutter/material.dart';
import '../models/tuition_class.dart';
import '../models/student.dart';
import '../models/class_student.dart';
import '../services/database_service.dart';
import 'attendance_screen.dart';

class ClassDetailScreen extends StatefulWidget {
  final TuitionClass tuitionClass;

  const ClassDetailScreen({
    super.key,
    required this.tuitionClass,
  });

  @override
  State<ClassDetailScreen> createState() => _ClassDetailScreenState();
}

class _ClassDetailScreenState extends State<ClassDetailScreen> {
  List<Student> _enrolledStudents = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadEnrolledStudents();
  }

  Future<void> _loadEnrolledStudents() async {
    setState(() => _isLoading = true);
    final students = await DatabaseService.instance
        .getStudentsInClass(widget.tuitionClass.id!);
    setState(() {
      _enrolledStudents = students;
      _isLoading = false;
    });
  }

  Future<void> _showAddStudentDialog() async {
    final allStudents = await DatabaseService.instance.getAllStudents();
    final enrolledIds = _enrolledStudents.map((s) => s.id).toSet();
    final availableStudents =
        allStudents.where((s) => !enrolledIds.contains(s.id)).toList();

    if (availableStudents.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('All students are already enrolled in this class'),
          ),
        );
      }
      return;
    }

    Student? selectedStudent;

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add Student to Class'),
          content: DropdownButton<Student>(
            isExpanded: true,
            hint: const Text('Select a student'),
            value: selectedStudent,
            items: availableStudents.map((student) {
              return DropdownMenuItem<Student>(
                value: student,
                child: Text(student.name),
              );
            }).toList(),
            onChanged: (student) {
              setDialogState(() {
                selectedStudent = student;
              });
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: selectedStudent == null
                  ? null
                  : () async {
                      final classStudent = ClassStudent(
                        classId: widget.tuitionClass.id!,
                        studentId: selectedStudent!.id!,
                        enrolledAt: DateTime.now(),
                      );
                      await DatabaseService.instance
                          .enrollStudent(classStudent);
                      if (mounted) {
                        Navigator.pop(context);
                        _loadEnrolledStudents();
                      }
                    },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _removeStudent(Student student) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Student'),
        content: Text(
          'Remove "${student.name}" from this class?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await DatabaseService.instance.removeStudentFromClass(
        widget.tuitionClass.id!,
        student.id!,
      );
      _loadEnrolledStudents();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.tuitionClass.name),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.tuitionClass.name,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.book, size: 20),
                      const SizedBox(width: 8),
                      Text(widget.tuitionClass.subject),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.schedule, size: 20),
                      const SizedBox(width: 8),
                      Text(widget.tuitionClass.schedule),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AttendanceScreen(
                              tuitionClass: widget.tuitionClass,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.checklist),
                      label: const Text('Mark Attendance'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Enrolled Students (${_enrolledStudents.length})',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                TextButton.icon(
                  onPressed: _showAddStudentDialog,
                  icon: const Icon(Icons.add),
                  label: const Text('Add'),
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _enrolledStudents.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.person_add_outlined,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No students enrolled',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Tap Add to enroll students',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[500],
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: _enrolledStudents.length,
                        itemBuilder: (context, index) {
                          final student = _enrolledStudents[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 4,
                            ),
                            child: ListTile(
                              leading: CircleAvatar(
                                child: Text(
                                  student.name[0].toUpperCase(),
                                ),
                              ),
                              title: Text(student.name),
                              subtitle: Text(student.phone),
                              trailing: IconButton(
                                icon: const Icon(
                                  Icons.remove_circle,
                                  color: Colors.red,
                                ),
                                onPressed: () => _removeStudent(student),
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
