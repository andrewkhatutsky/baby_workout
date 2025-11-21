import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/exercise.dart';

/// Loads exercises from the JSON data file
class ExerciseLoader {
  static List<Exercise>? _cachedExercises;

  /// Load all exercises from JSON file
  static Future<List<Exercise>> loadExercises() async {
    // Return cached exercises if already loaded
    if (_cachedExercises != null) {
      return _cachedExercises!;
    }

    // Load JSON file from assets
    final String jsonString =
        await rootBundle.loadString('lib/data/exercises.json');

    // Parse JSON
    final Map<String, dynamic> jsonData = json.decode(jsonString);
    final List<dynamic> exercisesJson = jsonData['exercises'] as List;

    // Convert to Exercise objects
    _cachedExercises = exercisesJson
        .map((json) => Exercise.fromJson(json as Map<String, dynamic>))
        .toList();

    return _cachedExercises!;
  }

  /// Clear the cache (useful for testing)
  static void clearCache() {
    _cachedExercises = null;
  }
}
