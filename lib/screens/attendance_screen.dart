import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/tuition_class.dart';
import '../models/student.dart';
import '../models/attendance.dart';
import '../services/database_service.dart';

class AttendanceScreen extends StatefulWidget {
  final TuitionClass tuitionClass;

  const AttendanceScreen({
    super.key,
    required this.tuitionClass,
  });

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  DateTime _selectedDate = DateTime.now();
  List<Student> _students = [];
  Map<int, Attendance?> _attendanceMap = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    final students = await DatabaseService.instance
        .getStudentsInClass(widget.tuitionClass.id!);
    final attendanceList = await DatabaseService.instance
        .getAttendanceForClass(widget.tuitionClass.id!, _selectedDate);
    
    final Map<int, Attendance?> attendanceMap = {};
    for (var student in students) {
      attendanceMap[student.id!] = attendanceList.firstWhere(
        (a) => a.studentId == student.id,
        orElse: () => Attendance(
          classId: widget.tuitionClass.id!,
          studentId: student.id!,
          date: _selectedDate,
          isPresent: false,
        ),
      );
    }

    setState(() {
      _students = students;
      _attendanceMap = attendanceMap;
      _isLoading = false;
    });
  }

  Future<void> _toggleAttendance(Student student, bool isPresent) async {
    final currentAttendance = _attendanceMap[student.id!];
    
    if (currentAttendance?.id != null) {
      // Update existing attendance
      final updated = Attendance(
        id: currentAttendance!.id,
        classId: widget.tuitionClass.id!,
        studentId: student.id!,
        date: _selectedDate,
        isPresent: isPresent,
      );
      await DatabaseService.instance.updateAttendance(updated);
      setState(() {
        _attendanceMap[student.id!] = updated;
      });
    } else {
      // Create new attendance
      final newAttendance = Attendance(
        classId: widget.tuitionClass.id!,
        studentId: student.id!,
        date: _selectedDate,
        isPresent: isPresent,
      );
      final created = await DatabaseService.instance.createAttendance(newAttendance);
      setState(() {
        _attendanceMap[student.id!] = created;
      });
    }
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormatter = DateFormat('EEEE, MMMM d, y');
    final presentCount = _attendanceMap.values
        .where((a) => a?.isPresent == true)
        .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mark Attendance'),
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
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  InkWell(
                    onTap: _selectDate,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              dateFormatter.format(_selectedDate),
                              style: const TextStyle(fontSize: 16),
                            ),
                          ),
                          const Icon(Icons.arrow_drop_down),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatCard(
                        'Total',
                        _students.length.toString(),
                        Colors.blue,
                      ),
                      _buildStatCard(
                        'Present',
                        presentCount.toString(),
                        Colors.green,
                      ),
                      _buildStatCard(
                        'Absent',
                        (_students.length - presentCount).toString(),
                        Colors.red,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _students.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.people_outline,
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
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: _students.length,
                        itemBuilder: (context, index) {
                          final student = _students[index];
                          final attendance = _attendanceMap[student.id!];
                          final isPresent = attendance?.isPresent ?? false;

                          return Card(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 4,
                            ),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: isPresent
                                    ? Colors.green
                                    : Colors.grey,
                                child: Text(
                                  student.name[0].toUpperCase(),
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ),
                              title: Text(student.name),
                              subtitle: Text(
                                isPresent ? 'Present' : 'Absent',
                                style: TextStyle(
                                  color: isPresent ? Colors.green : Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              trailing: Switch(
                                value: isPresent,
                                onChanged: (value) {
                                  _toggleAttendance(student, value);
                                },
                                activeColor: Colors.green,
                              ),
                              onTap: () {
                                _toggleAttendance(student, !isPresent);
                              },
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }
}
