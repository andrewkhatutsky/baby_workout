import 'dart:math';
import '../models/exercise.dart';
import '../models/workout.dart';
import '../models/user_profile.dart';
import 'exercise_filters.dart';

/// Service for generating dynamic workouts based on user requirements
class WorkoutGenerator {
  final Random _random;

  WorkoutGenerator({Random? random}) : _random = random ?? Random();

  /// Generate a workout for a user profile
  ///
  /// Parameters:
  /// - [exercises]: Full list of available exercises
  /// - [userProfile]: User's profile with baby capabilities and fitness level
  /// - [focusArea]: Optional specific focus area (defaults to varied)
  /// - [recentExerciseIds]: List of recently used exercise IDs to avoid (for variety)
  /// - [targetExerciseCount]: Target number of exercises (default 7, range 6-8)
  Future<Workout> generateWorkout({
    required List<Exercise> exercises,
    required UserProfile userProfile,
    FocusArea? focusArea,
    List<String> recentExerciseIds = const [],
    int targetExerciseCount = 7,
  }) async {
    // SAFETY FILTERS (required)
    // 1. Filter by baby compatibility
    var filtered = ExerciseFilters.filterByBabyCompatibility(
      exercises: exercises,
      babyAgeInMonths: userProfile.babyAgeInMonths,
      babyHasNeckControl: userProfile.babyHasNeckControl,
    );

    // 2. Filter by difficulty (user's fitness level)
    filtered = ExerciseFilters.filterByDifficulty(
      exercises: filtered,
      difficulty: userProfile.fitnessLevel,
    );

    // 3. Filter by focus area if specified
    if (focusArea != null) {
      filtered = ExerciseFilters.filterByFocusArea(
        exercises: filtered,
        focusArea: focusArea,
      );
    }

    // VARIETY OPTIMIZATION (optional)
    // Prioritize non-recent exercises, but keep recent ones as fallback
    filtered = ExerciseFilters.prioritizeNonRecentExercises(
      exercises: filtered,
      recentExerciseIds: recentExerciseIds,
    );

    // Select exercises for the workout
    final selectedExercises = selectExercises(
      exercises: filtered,
      targetCount: targetExerciseCount,
      focusArea: focusArea,
    );

    // Create and return workout
    return Workout(
      id: _generateWorkoutId(),
      difficulty: userProfile.fitnessLevel,
      focusArea: focusArea ?? _inferFocusArea(selectedExercises),
      exercises: selectedExercises,
      generatedAt: DateTime.now(),
    );
  }

  /// Select exercises for a workout, ensuring variety
  List<Exercise> selectExercises({
    required List<Exercise> exercises,
    required int targetCount,
    FocusArea? focusArea,
  }) {
    if (exercises.isEmpty) {
      throw Exception('No compatible exercises available');
    }

    // Clamp target count to reasonable range (6-8 exercises)
    final count = targetCount.clamp(6, 8);

    if (exercises.length <= count) {
      // Not enough exercises, return all (they're already prioritized by recency)
      return exercises;
    }

    // If focus area is specified, select from that area
    if (focusArea != null) {
      return _selectRandomExercises(exercises, count);
    }

    // For full body workouts, ensure variety across focus areas
    return _selectBalancedExercises(exercises, count);
  }

  /// Select random exercises from the list
  /// Note: List should already be prioritized (non-recent first)
  List<Exercise> _selectRandomExercises(List<Exercise> exercises, int count) {
    // Shuffle to add randomness while maintaining recency priority
    // We shuffle in chunks to prefer earlier (non-recent) exercises
    final selected = <Exercise>[];
    final available = List<Exercise>.from(exercises);

    while (selected.length < count && available.isNotEmpty) {
      // Take from front portion with some randomness
      final maxIndex = min(available.length, 10); // Look at top 10
      final index = _random.nextInt(maxIndex);
      selected.add(available.removeAt(index));
    }

    return selected;
  }

  /// Select exercises balanced across focus areas
  List<Exercise> _selectBalancedExercises(
      List<Exercise> exercises, int count) {
    // Group exercises by focus area (maintaining recency order within groups)
    final Map<FocusArea, List<Exercise>> byFocusArea = {};
    for (final exercise in exercises) {
      byFocusArea.putIfAbsent(exercise.focusArea, () => []).add(exercise);
    }

    final selected = <Exercise>[];
    final focusAreas = byFocusArea.keys.toList()..shuffle(_random);

    // Round-robin through focus areas
    int focusAreaIndex = 0;
    int attempts = 0;
    const maxAttempts = 100; // Prevent infinite loop

    while (selected.length < count && attempts < maxAttempts) {
      final focusArea = focusAreas[focusAreaIndex % focusAreas.length];
      final availableInArea = byFocusArea[focusArea]!
          .where((e) => !selected.contains(e))
          .toList();

      if (availableInArea.isNotEmpty) {
        // Pick from top of list (non-recent preferred) with some randomness
        final maxIndex = min(availableInArea.length, 3);
        final index = _random.nextInt(maxIndex);
        selected.add(availableInArea[index]);
      }

      focusAreaIndex++;
      attempts++;
    }

    return selected;
  }

  /// Infer the focus area from selected exercises
  FocusArea _inferFocusArea(List<Exercise> exercises) {
    if (exercises.isEmpty) return FocusArea.fullBody;

    // Count exercises by focus area
    final Map<FocusArea, int> counts = {};
    for (final exercise in exercises) {
      counts[exercise.focusArea] = (counts[exercise.focusArea] ?? 0) + 1;
    }

    // Return the most common focus area
    final sortedEntries = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    if (sortedEntries.isEmpty) return FocusArea.fullBody;

    // If most common has at least 50% of exercises, use it
    final mostCommon = sortedEntries.first;
    if (mostCommon.value >= exercises.length / 2) {
      return mostCommon.key;
    }

    // Otherwise, it's a mixed workout
    return FocusArea.fullBody;
  }

  /// Generate a unique workout ID
  String _generateWorkoutId() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final randomSuffix = _random.nextInt(10000);
    return 'workout_${timestamp}_$randomSuffix';
  }

  /// Get count of compatible exercises for a user
  /// Useful for determining if workout generation is possible
  int getCompatibleExerciseCount({
    required List<Exercise> exercises,
    required UserProfile userProfile,
    FocusArea? focusArea,
  }) {
    var filtered = ExerciseFilters.filterByBabyCompatibility(
      exercises: exercises,
      babyAgeInMonths: userProfile.babyAgeInMonths,
      babyHasNeckControl: userProfile.babyHasNeckControl,
    );

    filtered = ExerciseFilters.filterByDifficulty(
      exercises: filtered,
      difficulty: userProfile.fitnessLevel,
    );

    if (focusArea != null) {
      filtered = ExerciseFilters.filterByFocusArea(
        exercises: filtered,
        focusArea: focusArea,
      );
    }

    return filtered.length;
  }
}
