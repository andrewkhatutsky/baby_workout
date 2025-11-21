import '../models/exercise.dart';

/// Helper functions for filtering exercises based on various criteria
class ExerciseFilters {
  /// Filter exercises by baby compatibility (SAFETY CRITICAL)
  static List<Exercise> filterByBabyCompatibility({
    required List<Exercise> exercises,
    required int babyAgeInMonths,
    required bool babyHasNeckControl,
  }) {
    return exercises.where((exercise) {
      return exercise.isCompatibleWithBaby(
        babyAgeInMonths: babyAgeInMonths,
        babyHasNeckControl: babyHasNeckControl,
      );
    }).toList();
  }

  /// Filter exercises by difficulty level
  /// Allows mixing in some easier exercises for variety
  static List<Exercise> filterByDifficulty({
    required List<Exercise> exercises,
    required Difficulty difficulty,
  }) {
    // Include exercises at user's level and one level below for variety
    final allowedDifficulties = <Difficulty>[];

    switch (difficulty) {
      case Difficulty.beginner:
        allowedDifficulties.add(Difficulty.beginner);
        break;
      case Difficulty.intermediate:
        allowedDifficulties.add(Difficulty.intermediate);
        allowedDifficulties.add(Difficulty.beginner);
        break;
      case Difficulty.advanced:
        allowedDifficulties.add(Difficulty.advanced);
        allowedDifficulties.add(Difficulty.intermediate);
        break;
    }

    return exercises
        .where((exercise) => allowedDifficulties.contains(exercise.difficulty))
        .toList();
  }

  /// Filter exercises by focus area
  static List<Exercise> filterByFocusArea({
    required List<Exercise> exercises,
    required FocusArea focusArea,
  }) {
    return exercises
        .where((exercise) => exercise.focusArea == focusArea)
        .toList();
  }

  /// Prioritize non-recent exercises, append recent ones at the end
  /// OPTIONAL - For variety, prefer exercises that weren't recently used
  ///
  /// Returns list with non-recent exercises first, recent exercises appended
  /// This allows selection to naturally prefer fresh exercises while still
  /// having fallback options if needed
  static List<Exercise> prioritizeNonRecentExercises({
    required List<Exercise> exercises,
    required List<String> recentExerciseIds,
  }) {
    if (recentExerciseIds.isEmpty) {
      return exercises;
    }

    // Split into non-recent and recent
    final nonRecent = <Exercise>[];
    final recent = <Exercise>[];

    for (final exercise in exercises) {
      if (recentExerciseIds.contains(exercise.id)) {
        recent.add(exercise);
      } else {
        nonRecent.add(exercise);
      }
    }

    // Return non-recent first, then recent as fallback
    return [...nonRecent, ...recent];
  }
}
