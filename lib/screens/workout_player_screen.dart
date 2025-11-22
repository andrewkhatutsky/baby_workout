import 'package:flutter/material.dart';

class WorkoutPlayerScreen extends StatelessWidget {
  const WorkoutPlayerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Workout'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.pause),
            onPressed: () {
              // TODO: Pause workout
            },
            tooltip: 'Pause',
          ),
        ],
      ),
      body: const Center(
        child: Text('Workout Player - Exercise Display & Timer Goes Here'),
      ),
    );
  }
}
