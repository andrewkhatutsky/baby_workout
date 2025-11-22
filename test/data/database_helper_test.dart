import 'package:flutter_test/flutter_test.dart';
import 'package:baby_workout/data/database_helper.dart';
import 'package:baby_workout/models/exercise.dart';
import 'package:baby_workout/models/workout.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Initialize FFI for testing
  sqfliteFfiInit();

  group('DatabaseHelper', () {
    late DatabaseHelper dbHelper;

    setUp(() async {
      // Use in-memory database for testing
      databaseFactory = databaseFactoryFfi;
      dbHelper = DatabaseHelper.instance;
      await dbHelper.deleteAllHistory();
    });

    tearDown(() async {
      await dbHelper.deleteAllHistory();
      await dbHelper.close();
    });

    test('saveWorkout stores workout with exercise IDs', () async {
      final workout = Workout(
        id: 'workout_1',
        difficulty: Difficulty.beginner,
        focusArea: FocusArea.fullBody,
        exercises: [
          const Exercise(
            id: 'ex1',
            name: 'Squats',
            description: 'Squat exercise',
            duration: 45,
            restDuration: 20,
            babyDistractionTips: 'Smile at baby',
            difficulty: Difficulty.beginner,
            focusArea: FocusArea.fullBody,
          ),
          const Exercise(
            id: 'ex2',
            name: 'Planks',
            description: 'Plank exercise',
            duration: 50,
            restDuration: 20,
            babyDistractionTips: 'Talk to baby',
            difficulty: Difficulty.beginner,
            focusArea: FocusArea.core,
          ),
        ],
        generatedAt: DateTime.now(),
      );

      await dbHelper.saveWorkout(
        id: 'session_1',
        workout: workout,
        completedAt: DateTime.now(),
        durationSeconds: 600,
        wasCompleted: true,
        wasAbandoned: false,
      );

      final history = await dbHelper.getAllHistory();
      expect(history.length, 1);
      expect(history[0]['workout_id'], 'workout_1');
      expect(history[0]['exercise_count'], 2);
    });

    test('getRecentExerciseIds returns exercise IDs from recent workouts',
        () async {
      // Create and save multiple workouts
      final workout1 = Workout(
        id: 'workout_1',
        difficulty: Difficulty.beginner,
        focusArea: FocusArea.fullBody,
        exercises: [
          const Exercise(
            id: 'ex1',
            name: 'Exercise 1',
            description: 'Desc',
            duration: 45,
            restDuration: 20,
            babyDistractionTips: 'Tips',
            difficulty: Difficulty.beginner,
            focusArea: FocusArea.fullBody,
          ),
          const Exercise(
            id: 'ex2',
            name: 'Exercise 2',
            description: 'Desc',
            duration: 45,
            restDuration: 20,
            babyDistractionTips: 'Tips',
            difficulty: Difficulty.beginner,
            focusArea: FocusArea.core,
          ),
        ],
        generatedAt: DateTime.now(),
      );

      final workout2 = Workout(
        id: 'workout_2',
        difficulty: Difficulty.beginner,
        focusArea: FocusArea.core,
        exercises: [
          const Exercise(
            id: 'ex3',
            name: 'Exercise 3',
            description: 'Desc',
            duration: 45,
            restDuration: 20,
            babyDistractionTips: 'Tips',
            difficulty: Difficulty.beginner,
            focusArea: FocusArea.core,
          ),
          const Exercise(
            id: 'ex4',
            name: 'Exercise 4',
            description: 'Desc',
            duration: 45,
            restDuration: 20,
            babyDistractionTips: 'Tips',
            difficulty: Difficulty.beginner,
            focusArea: FocusArea.upperBody,
          ),
        ],
        generatedAt: DateTime.now(),
      );

      await dbHelper.saveWorkout(
        id: 'session_1',
        workout: workout1,
        completedAt: DateTime.now().subtract(const Duration(days: 2)),
        durationSeconds: 600,
        wasCompleted: true,
        wasAbandoned: false,
      );

      await dbHelper.saveWorkout(
        id: 'session_2',
        workout: workout2,
        completedAt: DateTime.now().subtract(const Duration(days: 1)),
        durationSeconds: 600,
        wasCompleted: true,
        wasAbandoned: false,
      );

      final recentExerciseIds = await dbHelper.getRecentExerciseIds(lastN: 2);

      // Should contain all 4 unique exercise IDs
      expect(recentExerciseIds.length, 4);
      expect(recentExerciseIds, containsAll(['ex1', 'ex2', 'ex3', 'ex4']));
    });

    test('getTotalCompletedCount returns correct count', () async {
      final workout = Workout(
        id: 'workout_1',
        difficulty: Difficulty.beginner,
        focusArea: FocusArea.fullBody,
        exercises: [
          const Exercise(
            id: 'ex1',
            name: 'Exercise 1',
            description: 'Desc',
            duration: 45,
            restDuration: 20,
            babyDistractionTips: 'Tips',
            difficulty: Difficulty.beginner,
            focusArea: FocusArea.fullBody,
          ),
        ],
        generatedAt: DateTime.now(),
      );

      // Save 2 completed and 1 abandoned
      await dbHelper.saveWorkout(
        id: 'session_1',
        workout: workout,
        completedAt: DateTime.now(),
        durationSeconds: 600,
        wasCompleted: true,
        wasAbandoned: false,
      );

      await dbHelper.saveWorkout(
        id: 'session_2',
        workout: workout,
        completedAt: DateTime.now(),
        durationSeconds: 600,
        wasCompleted: true,
        wasAbandoned: false,
      );

      await dbHelper.saveWorkout(
        id: 'session_3',
        workout: workout,
        completedAt: DateTime.now(),
        durationSeconds: 300,
        wasCompleted: false,
        wasAbandoned: true,
      );

      final count = await dbHelper.getTotalCompletedCount();
      expect(count, 2);
    });

    test('getTotalMinutesExercised calculates correctly', () async {
      final workout = Workout(
        id: 'workout_1',
        difficulty: Difficulty.beginner,
        focusArea: FocusArea.fullBody,
        exercises: [
          const Exercise(
            id: 'ex1',
            name: 'Exercise 1',
            description: 'Desc',
            duration: 45,
            restDuration: 20,
            babyDistractionTips: 'Tips',
            difficulty: Difficulty.beginner,
            focusArea: FocusArea.fullBody,
          ),
        ],
        generatedAt: DateTime.now(),
      );

      // Save workouts with 600 seconds (10 min) and 300 seconds (5 min)
      await dbHelper.saveWorkout(
        id: 'session_1',
        workout: workout,
        completedAt: DateTime.now(),
        durationSeconds: 600,
        wasCompleted: true,
        wasAbandoned: false,
      );

      await dbHelper.saveWorkout(
        id: 'session_2',
        workout: workout,
        completedAt: DateTime.now(),
        durationSeconds: 300,
        wasCompleted: true,
        wasAbandoned: false,
      );

      final totalMinutes = await dbHelper.getTotalMinutesExercised();
      expect(totalMinutes, 15); // 600 + 300 = 900 seconds = 15 minutes
    });

    test('getWorkoutCountForDate returns workouts on specific date', () async {
      final workout = Workout(
        id: 'workout_1',
        difficulty: Difficulty.beginner,
        focusArea: FocusArea.fullBody,
        exercises: [
          const Exercise(
            id: 'ex1',
            name: 'Exercise 1',
            description: 'Desc',
            duration: 45,
            restDuration: 20,
            babyDistractionTips: 'Tips',
            difficulty: Difficulty.beginner,
            focusArea: FocusArea.fullBody,
          ),
        ],
        generatedAt: DateTime.now(),
      );

      final today = DateTime.now();
      final yesterday = today.subtract(const Duration(days: 1));

      await dbHelper.saveWorkout(
        id: 'session_1',
        workout: workout,
        completedAt: today,
        durationSeconds: 600,
        wasCompleted: true,
        wasAbandoned: false,
      );

      await dbHelper.saveWorkout(
        id: 'session_2',
        workout: workout,
        completedAt: today,
        durationSeconds: 600,
        wasCompleted: true,
        wasAbandoned: false,
      );

      await dbHelper.saveWorkout(
        id: 'session_3',
        workout: workout,
        completedAt: yesterday,
        durationSeconds: 600,
        wasCompleted: true,
        wasAbandoned: false,
      );

      final todayCount = await dbHelper.getWorkoutCountForDate(today);
      final yesterdayCount = await dbHelper.getWorkoutCountForDate(yesterday);

      expect(todayCount, 2);
      expect(yesterdayCount, 1);
    });

    test('getCompletedWorkouts filters out abandoned workouts', () async {
      final workout = Workout(
        id: 'workout_1',
        difficulty: Difficulty.beginner,
        focusArea: FocusArea.fullBody,
        exercises: [
          const Exercise(
            id: 'ex1',
            name: 'Exercise 1',
            description: 'Desc',
            duration: 45,
            restDuration: 20,
            babyDistractionTips: 'Tips',
            difficulty: Difficulty.beginner,
            focusArea: FocusArea.fullBody,
          ),
        ],
        generatedAt: DateTime.now(),
      );

      await dbHelper.saveWorkout(
        id: 'session_1',
        workout: workout,
        completedAt: DateTime.now(),
        durationSeconds: 600,
        wasCompleted: true,
        wasAbandoned: false,
      );

      await dbHelper.saveWorkout(
        id: 'session_2',
        workout: workout,
        completedAt: DateTime.now(),
        durationSeconds: 300,
        wasCompleted: false,
        wasAbandoned: true,
      );

      final completed = await dbHelper.getCompletedWorkouts();
      expect(completed.length, 1);
      expect(completed[0]['id'], 'session_1');
    });

    test('deleteAllHistory clears all records', () async {
      final workout = Workout(
        id: 'workout_1',
        difficulty: Difficulty.beginner,
        focusArea: FocusArea.fullBody,
        exercises: [
          const Exercise(
            id: 'ex1',
            name: 'Exercise 1',
            description: 'Desc',
            duration: 45,
            restDuration: 20,
            babyDistractionTips: 'Tips',
            difficulty: Difficulty.beginner,
            focusArea: FocusArea.fullBody,
          ),
        ],
        generatedAt: DateTime.now(),
      );

      await dbHelper.saveWorkout(
        id: 'session_1',
        workout: workout,
        completedAt: DateTime.now(),
        durationSeconds: 600,
        wasCompleted: true,
        wasAbandoned: false,
      );

      await dbHelper.deleteAllHistory();

      final history = await dbHelper.getAllHistory();
      expect(history.isEmpty, true);
    });
  });
}
