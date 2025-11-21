enum Difficulty {
  beginner,
  intermediate,
  advanced,
}

enum FocusArea {
  fullBody,
  core,
  upperBody,
  lowerBody,
  cardio,
}

class Exercise {
  final String id;
  final String name;
  final String description;
  final int duration; // in seconds
  final int restDuration; // in seconds
  final String babyDistractionTips;
  final Difficulty difficulty;
  final FocusArea focusArea;

  // Baby accommodation flags
  final bool requiresBabyHeld;
  final bool requiresBabyCarrier;
  final bool requiresNeckStability;
  final bool babyCanBeNearby;

  const Exercise({
    required this.id,
    required this.name,
    required this.description,
    required this.duration,
    required this.restDuration,
    required this.babyDistractionTips,
    required this.difficulty,
    required this.focusArea,
    this.requiresBabyHeld = false,
    this.requiresBabyCarrier = false,
    this.requiresNeckStability = false,
    this.babyCanBeNearby = true,
  });

  // Convert to JSON for serialization
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'duration': duration,
      'restDuration': restDuration,
      'babyDistractionTips': babyDistractionTips,
      'difficulty': difficulty.name,
      'focusArea': focusArea.name,
      'requiresBabyHeld': requiresBabyHeld,
      'requiresBabyCarrier': requiresBabyCarrier,
      'requiresNeckStability': requiresNeckStability,
      'babyCanBeNearby': babyCanBeNearby,
    };
  }

  // Create from JSON
  factory Exercise.fromJson(Map<String, dynamic> json) {
    return Exercise(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      duration: json['duration'] as int,
      restDuration: json['restDuration'] as int,
      babyDistractionTips: json['babyDistractionTips'] as String,
      difficulty: Difficulty.values.firstWhere(
        (e) => e.name == json['difficulty'],
      ),
      focusArea: FocusArea.values.firstWhere(
        (e) => e.name == json['focusArea'],
      ),
      requiresBabyHeld: json['requiresBabyHeld'] as bool? ?? false,
      requiresBabyCarrier: json['requiresBabyCarrier'] as bool? ?? false,
      requiresNeckStability: json['requiresNeckStability'] as bool? ?? false,
      babyCanBeNearby: json['babyCanBeNearby'] as bool? ?? true,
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

  // Check if exercise is compatible with baby's capabilities
  bool isCompatibleWithBaby({
    required int babyAgeInMonths,
    required bool babyHasNeckControl,
  }) {
    // If exercise requires neck stability, baby must have neck control
    if (requiresNeckStability && !babyHasNeckControl) {
      return false;
    }

    // Additional age-based checks can be added here if needed
    return true;
  }
}
