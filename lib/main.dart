import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/workout_player_screen.dart';
import 'screens/profile_screen.dart';

void main() {
  runApp(const BabyWorkoutApp());
}

class BabyWorkoutApp extends StatelessWidget {
  const BabyWorkoutApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Baby Workout',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/workout': (context) => const WorkoutPlayerScreen(),
        '/profile': (context) => const ProfileScreen(),
      },
    );
  }
}
