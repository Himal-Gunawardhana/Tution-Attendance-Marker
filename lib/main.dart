import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const TuitionTrackerApp());
}

class TuitionTrackerApp extends StatelessWidget {
  const TuitionTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tuition Tracker',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
