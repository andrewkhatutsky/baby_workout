import 'exercise.dart';
import 'workout.dart';

class UserProfile {
  final int babyAgeInMonths;
  final bool babyHasNeckControl;
  final Difficulty fitnessLevel;
  final List<String> limitations;
  final int totalWorkoutsCompleted;
  final int totalMinutes;
  final int currentStreak;
  final DateTime? lastWorkoutDate;

  const UserProfile({
    required this.babyAgeInMonths,
    required this.babyHasNeckControl,
    required this.fitnessLevel,
    this.limitations = const [],
    this.totalWorkoutsCompleted = 0,
    this.totalMinutes = 0,
    this.currentStreak = 0,
    this.lastWorkoutDate,
  });

  // Create a copy with updated fields
  UserProfile copyWith({
    int? babyAgeInMonths,
    bool? babyHasNeckControl,
    Difficulty? fitnessLevel,
    List<String>? limitations,
    int? totalWorkoutsCompleted,
    int? totalMinutes,
    int? currentStreak,
    DateTime? lastWorkoutDate,
  }) {
    return UserProfile(
      babyAgeInMonths: babyAgeInMonths ?? this.babyAgeInMonths,
      babyHasNeckControl: babyHasNeckControl ?? this.babyHasNeckControl,
      fitnessLevel: fitnessLevel ?? this.fitnessLevel,
      limitations: limitations ?? this.limitations,
      totalWorkoutsCompleted:
          totalWorkoutsCompleted ?? this.totalWorkoutsCompleted,
      totalMinutes: totalMinutes ?? this.totalMinutes,
      currentStreak: currentStreak ?? this.currentStreak,
      lastWorkoutDate: lastWorkoutDate ?? this.lastWorkoutDate,
    );
  }

  // Update stats after completing a workout
  UserProfile updateAfterWorkout({
    required int workoutDurationMinutes,
    required DateTime completedDate,
  }) {
    // Calculate new streak
    int newStreak = currentStreak;
    if (lastWorkoutDate != null) {
      final daysSinceLastWorkout =
          completedDate.difference(lastWorkoutDate!).inDays;
      if (daysSinceLastWorkout == 1) {
        // Consecutive day - increment streak
        newStreak = currentStreak + 1;
      } else if (daysSinceLastWorkout == 0) {
        // Same day - keep streak
        newStreak = currentStreak;
      } else {
        // Streak broken - restart
        newStreak = 1;
      }
    } else {
      // First workout
      newStreak = 1;
    }

    return copyWith(
      totalWorkoutsCompleted: totalWorkoutsCompleted + 1,
      totalMinutes: totalMinutes + workoutDurationMinutes,
      currentStreak: newStreak,
      lastWorkoutDate: completedDate,
    );
  }

  // Check if user can do a specific workout
  bool canDoWorkout(Workout workout) {
    return workout.isCompatibleWithBaby(
      babyAgeInMonths: babyAgeInMonths,
      babyHasNeckControl: babyHasNeckControl,
    );
  }

  // Convert to JSON for persistence
  Map<String, dynamic> toJson() {
    return {
      'babyAgeInMonths': babyAgeInMonths,
      'babyHasNeckControl': babyHasNeckControl,
      'fitnessLevel': fitnessLevel.name,
      'limitations': limitations,
      'totalWorkoutsCompleted': totalWorkoutsCompleted,
      'totalMinutes': totalMinutes,
      'currentStreak': currentStreak,
      'lastWorkoutDate': lastWorkoutDate?.toIso8601String(),
    };
  }

  // Create from JSON
  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      babyAgeInMonths: json['babyAgeInMonths'] as int,
      babyHasNeckControl: json['babyHasNeckControl'] as bool,
      fitnessLevel: Difficulty.values.firstWhere(
        (e) => e.name == json['fitnessLevel'],
      ),
      limitations: (json['limitations'] as List?)?.cast<String>() ?? [],
      totalWorkoutsCompleted: json['totalWorkoutsCompleted'] as int? ?? 0,
      totalMinutes: json['totalMinutes'] as int? ?? 0,
      currentStreak: json['currentStreak'] as int? ?? 0,
      lastWorkoutDate: json['lastWorkoutDate'] != null
          ? DateTime.parse(json['lastWorkoutDate'] as String)
          : null,
    );
  }

  // Create a default profile for new users
  factory UserProfile.defaultProfile() {
    return const UserProfile(
      babyAgeInMonths: 6,
      babyHasNeckControl: false,
      fitnessLevel: Difficulty.beginner,
      limitations: [],
      totalWorkoutsCompleted: 0,
      totalMinutes: 0,
      currentStreak: 0,
    );
  }

  // Helper to get fitness level label
  String get fitnessLevelLabel {
    switch (fitnessLevel) {
      case Difficulty.beginner:
        return 'Beginner';
      case Difficulty.intermediate:
        return 'Intermediate';
      case Difficulty.advanced:
        return 'Advanced';
    }
  }
}
