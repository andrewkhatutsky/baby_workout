import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/workout.dart';

/// SQLite database helper for workout history
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('baby_workout.db');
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

  Future<void> _createDB(Database db, int version) async {
    const idType = 'TEXT PRIMARY KEY';
    const textType = 'TEXT NOT NULL';
    const intType = 'INTEGER NOT NULL';
    const boolType = 'INTEGER NOT NULL'; // SQLite uses INTEGER for boolean

    // Workout history table
    await db.execute('''
      CREATE TABLE workout_history (
        id $idType,
        workout_id $textType,
        difficulty $textType,
        focus_area $textType,
        exercise_ids $textType,
        completed_at $textType,
        duration_seconds $intType,
        exercise_count $intType,
        was_completed $boolType,
        was_abandoned $boolType
      )
    ''');

    // Create index on completed_at for faster queries
    await db.execute('''
      CREATE INDEX idx_completed_at
      ON workout_history(completed_at DESC)
    ''');

    // Create index on was_completed for filtering
    await db.execute('''
      CREATE INDEX idx_was_completed
      ON workout_history(was_completed)
    ''');
  }

  /// Save a completed workout to history
  Future<void> saveWorkout({
    required String id,
    required Workout workout,
    required DateTime completedAt,
    required int durationSeconds,
    required bool wasCompleted,
    required bool wasAbandoned,
  }) async {
    final db = await database;

    // Convert exercise IDs to JSON array
    final exerciseIds = workout.exercises.map((e) => e.id).toList();
    final exerciseIdsJson = jsonEncode(exerciseIds);

    await db.insert(
      'workout_history',
      {
        'id': id,
        'workout_id': workout.id,
        'difficulty': workout.difficulty.name,
        'focus_area': workout.focusArea.name,
        'exercise_ids': exerciseIdsJson,
        'completed_at': completedAt.toIso8601String(),
        'duration_seconds': durationSeconds,
        'exercise_count': workout.exercises.length,
        'was_completed': wasCompleted ? 1 : 0,
        'was_abandoned': wasAbandoned ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Get all workout history, most recent first
  Future<List<Map<String, dynamic>>> getAllHistory({int? limit}) async {
    final db = await database;

    return await db.query(
      'workout_history',
      orderBy: 'completed_at DESC',
      limit: limit,
    );
  }

  /// Get completed workouts only
  Future<List<Map<String, dynamic>>> getCompletedWorkouts(
      {int? limit}) async {
    final db = await database;

    return await db.query(
      'workout_history',
      where: 'was_completed = ?',
      whereArgs: [1],
      orderBy: 'completed_at DESC',
      limit: limit,
    );
  }

  /// Get workout history for a specific date range
  Future<List<Map<String, dynamic>>> getHistoryByDateRange({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final db = await database;

    return await db.query(
      'workout_history',
      where: 'completed_at >= ? AND completed_at <= ?',
      whereArgs: [
        startDate.toIso8601String(),
        endDate.toIso8601String(),
      ],
      orderBy: 'completed_at DESC',
    );
  }

  /// Get total completed workout count
  Future<int> getTotalCompletedCount() async {
    final db = await database;

    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM workout_history WHERE was_completed = 1',
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Get total minutes exercised (from completed workouts)
  Future<int> getTotalMinutesExercised() async {
    final db = await database;

    final result = await db.rawQuery(
      'SELECT SUM(duration_seconds) as total FROM workout_history WHERE was_completed = 1',
    );

    final totalSeconds = Sqflite.firstIntValue(result) ?? 0;
    return (totalSeconds / 60).round();
  }

  /// Get recently used exercise IDs from last N workouts
  Future<List<String>> getRecentExerciseIds({int lastN = 5}) async {
    final db = await database;

    final results = await db.query(
      'workout_history',
      columns: ['exercise_ids'],
      where: 'was_completed = ?',
      whereArgs: [1],
      orderBy: 'completed_at DESC',
      limit: lastN,
    );

    // Flatten all exercise IDs from recent workouts
    final allExerciseIds = <String>{};
    for (final row in results) {
      final exerciseIdsJson = row['exercise_ids'] as String;
      final exerciseIds = (jsonDecode(exerciseIdsJson) as List)
          .map((e) => e as String)
          .toList();
      allExerciseIds.addAll(exerciseIds);
    }

    return allExerciseIds.toList();
  }

  /// Get workout history with parsed exercise IDs
  Future<List<Map<String, dynamic>>> getHistoryWithExercises(
      {int? limit}) async {
    final history = await getAllHistory(limit: limit);

    // Parse exercise_ids JSON for each workout
    return history.map((workout) {
      final exerciseIdsJson = workout['exercise_ids'] as String;
      final exerciseIds =
          (jsonDecode(exerciseIdsJson) as List).cast<String>();

      return {
        ...workout,
        'exercise_ids_parsed': exerciseIds,
      };
    }).toList();
  }

  /// Get workout count for a specific date (for streak calculation)
  Future<int> getWorkoutCountForDate(DateTime date) async {
    final db = await database;

    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay =
        DateTime(date.year, date.month, date.day, 23, 59, 59, 999);

    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM workout_history WHERE was_completed = 1 AND completed_at >= ? AND completed_at <= ?',
      [
        startOfDay.toIso8601String(),
        endOfDay.toIso8601String(),
      ],
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Get dates with completed workouts (for calendar view)
  Future<List<DateTime>> getDatesWithWorkouts() async {
    final db = await database;

    final results = await db.query(
      'workout_history',
      columns: ['completed_at'],
      where: 'was_completed = ?',
      whereArgs: [1],
      orderBy: 'completed_at DESC',
    );

    return results
        .map((row) => DateTime.parse(row['completed_at'] as String))
        .toList();
  }

  /// Delete all workout history (for testing or reset)
  Future<void> deleteAllHistory() async {
    final db = await database;
    await db.delete('workout_history');
  }

  /// Close the database
  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}
