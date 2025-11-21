import 'exercise.dart';

class BabyRequirements {
  final bool requiresBabyHeld;
  final bool requiresBabyCarrier;
  final bool requiresNeckStability;

  const BabyRequirements({
    required this.requiresBabyHeld,
    required this.requiresBabyCarrier,
    required this.requiresNeckStability,
  });

  // Check if any accommodation is needed
  bool get hasAnyRequirement =>
      requiresBabyHeld || requiresBabyCarrier || requiresNeckStability;
}

/// A dynamically generated workout composed of exercises
/// Workouts are not pre-defined but generated based on:
/// - Baby's capabilities (age, neck control)
/// - User's fitness level
/// - Desired focus area
class Workout {
  final String id; // Generated ID for tracking
  final Difficulty difficulty;
  final FocusArea focusArea;
  final List<Exercise> exercises;
  final DateTime generatedAt;

  const Workout({
    required this.id,
    required this.difficulty,
    required this.focusArea,
    required this.exercises,
    required this.generatedAt,
  });

  // Get a descriptive name based on focus area and difficulty
  String get name {
    return '${focusAreaLabel} ${difficultyLabel}';
  }

  // Get total duration including rest periods
  int getDuration() {
    int totalSeconds = 0;
    for (var exercise in exercises) {
      totalSeconds += exercise.duration + exercise.restDuration;
    }
    // Subtract the last rest period since workout ends after last exercise
    if (exercises.isNotEmpty) {
      totalSeconds -= exercises.last.restDuration;
    }
    return totalSeconds;
  }

  // Get duration in minutes (rounded)
  int getDurationInMinutes() {
    return (getDuration() / 60).round();
  }

  // Get number of exercises
  int getExerciseCount() {
    return exercises.length;
  }

  // Get baby requirements derived from all exercises in the workout
  BabyRequirements getBabyRequirements() {
    bool requiresBabyHeld = false;
    bool requiresBabyCarrier = false;
    bool requiresNeckStability = false;

    for (var exercise in exercises) {
      if (exercise.requiresBabyHeld) requiresBabyHeld = true;
      if (exercise.requiresBabyCarrier) requiresBabyCarrier = true;
      if (exercise.requiresNeckStability) requiresNeckStability = true;
    }

    return BabyRequirements(
      requiresBabyHeld: requiresBabyHeld,
      requiresBabyCarrier: requiresBabyCarrier,
      requiresNeckStability: requiresNeckStability,
    );
  }

  // Check if workout is compatible with baby's capabilities
  bool isCompatibleWithBaby({
    required int babyAgeInMonths,
    required bool babyHasNeckControl,
  }) {
    // Check if all exercises are compatible
    for (var exercise in exercises) {
      if (!exercise.isCompatibleWithBaby(
        babyAgeInMonths: babyAgeInMonths,
        babyHasNeckControl: babyHasNeckControl,
      )) {
        return false;
      }
    }
    return true;
  }

  // Convert to JSON for serialization
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'difficulty': difficulty.name,
      'focusArea': focusArea.name,
      'exercises': exercises.map((e) => e.toJson()).toList(),
      'generatedAt': generatedAt.toIso8601String(),
    };
  }

  // Create from JSON
  factory Workout.fromJson(Map<String, dynamic> json) {
    return Workout(
      id: json['id'] as String,
      difficulty: Difficulty.values.firstWhere(
        (e) => e.name == json['difficulty'],
      ),
      focusArea: FocusArea.values.firstWhere(
        (e) => e.name == json['focusArea'],
      ),
      exercises: (json['exercises'] as List)
          .map((e) => Exercise.fromJson(e as Map<String, dynamic>))
          .toList(),
      generatedAt: DateTime.parse(json['generatedAt'] as String),
    );
  }

  // Helper to get human-readable difficulty
  String get difficultyLabel {
    switch (difficulty) {
      case Difficulty.beginner:
        return 'Beginner';
      case Difficulty.intermediate:
        return 'Intermediate';
      case Difficulty.advanced:
        return 'Advanced';
    }
  }

  // Helper to get human-readable focus area
  String get focusAreaLabel {
    switch (focusArea) {
      case FocusArea.fullBody:
        return 'Full Body';
      case FocusArea.core:
        return 'Core';
      case FocusArea.upperBody:
        return 'Upper Body';
      case FocusArea.lowerBody:
        return 'Lower Body';
      case FocusArea.cardio:
        return 'Cardio';
    }
  }
}
