import 'exercise.dart';
import 'workout.dart';

enum SessionStatus {
  notStarted,
  inProgress,
  paused,
  completed,
  abandoned,
}

/// Represents an active or completed workout session
/// Tracks progress through exercises and handles pause/resume
class WorkoutSession {
  final String id; // Unique session ID
  final Workout workout;
  final DateTime startTime;
  final int currentExerciseIndex;
  final List<int> completedExerciseIndices; // Track which exercises are done
  final SessionStatus status;
  final DateTime? pausedAt;
  final DateTime? completedAt;
  final int totalPausedSeconds; // Track total time spent paused

  const WorkoutSession({
    required this.id,
    required this.workout,
    required this.startTime,
    this.currentExerciseIndex = 0,
    this.completedExerciseIndices = const [],
    this.status = SessionStatus.notStarted,
    this.pausedAt,
    this.completedAt,
    this.totalPausedSeconds = 0,
  });

  // Create a new session for a workout
  factory WorkoutSession.create({
    required String id,
    required Workout workout,
  }) {
    return WorkoutSession(
      id: id,
      workout: workout,
      startTime: DateTime.now(),
      status: SessionStatus.notStarted,
    );
  }

  // Start the session
  WorkoutSession start() {
    return copyWith(
      status: SessionStatus.inProgress,
    );
  }

  // Pause the session
  WorkoutSession pause() {
    if (status != SessionStatus.inProgress) return this;

    return copyWith(
      status: SessionStatus.paused,
      pausedAt: DateTime.now(),
    );
  }

  // Resume the session
  WorkoutSession resume() {
    if (status != SessionStatus.paused || pausedAt == null) return this;

    final pauseDuration = DateTime.now().difference(pausedAt!).inSeconds;

    return copyWith(
      status: SessionStatus.inProgress,
      pausedAt: null,
      totalPausedSeconds: totalPausedSeconds + pauseDuration,
    );
  }

  // Move to next exercise
  WorkoutSession moveToNextExercise() {
    if (currentExerciseIndex >= workout.exercises.length - 1) {
      // Last exercise completed - mark session as complete
      return copyWith(
        completedExerciseIndices: [
          ...completedExerciseIndices,
          currentExerciseIndex,
        ],
        status: SessionStatus.completed,
        completedAt: DateTime.now(),
      );
    }

    return copyWith(
      completedExerciseIndices: [
        ...completedExerciseIndices,
        currentExerciseIndex,
      ],
      currentExerciseIndex: currentExerciseIndex + 1,
    );
  }

  // Abandon the session
  WorkoutSession abandon() {
    return copyWith(
      status: SessionStatus.abandoned,
      completedAt: DateTime.now(),
    );
  }

  // Complete the session
  WorkoutSession complete() {
    return copyWith(
      status: SessionStatus.completed,
      completedAt: DateTime.now(),
    );
  }

  // Get current exercise
  Exercise? get currentExercise {
    if (currentExerciseIndex >= workout.exercises.length) return null;
    return workout.exercises[currentExerciseIndex];
  }

  // Get next exercise (for preview)
  Exercise? get nextExercise {
    final nextIndex = currentExerciseIndex + 1;
    if (nextIndex >= workout.exercises.length) return null;
    return workout.exercises[nextIndex];
  }

  // Get progress percentage
  double get progressPercentage {
    if (workout.exercises.isEmpty) return 0;
    return (completedExerciseIndices.length / workout.exercises.length) * 100;
  }

  // Get actual workout duration (excluding paused time)
  int get actualDurationSeconds {
    if (status == SessionStatus.notStarted) return 0;

    final endTime = completedAt ?? DateTime.now();
    final totalSeconds = endTime.difference(startTime).inSeconds;
    return totalSeconds - totalPausedSeconds;
  }

  // Check if session is active
  bool get isActive =>
      status == SessionStatus.inProgress || status == SessionStatus.paused;

  // Create a copy with updated fields
  WorkoutSession copyWith({
    String? id,
    Workout? workout,
    DateTime? startTime,
    int? currentExerciseIndex,
    List<int>? completedExerciseIndices,
    SessionStatus? status,
    DateTime? pausedAt,
    DateTime? completedAt,
    int? totalPausedSeconds,
  }) {
    return WorkoutSession(
      id: id ?? this.id,
      workout: workout ?? this.workout,
      startTime: startTime ?? this.startTime,
      currentExerciseIndex: currentExerciseIndex ?? this.currentExerciseIndex,
      completedExerciseIndices:
          completedExerciseIndices ?? this.completedExerciseIndices,
      status: status ?? this.status,
      pausedAt: pausedAt,
      completedAt: completedAt,
      totalPausedSeconds: totalPausedSeconds ?? this.totalPausedSeconds,
    );
  }

  // Convert to JSON for persistence
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'workout': workout.toJson(),
      'startTime': startTime.toIso8601String(),
      'currentExerciseIndex': currentExerciseIndex,
      'completedExerciseIndices': completedExerciseIndices,
      'status': status.name,
      'pausedAt': pausedAt?.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'totalPausedSeconds': totalPausedSeconds,
    };
  }

  // Create from JSON
  factory WorkoutSession.fromJson(Map<String, dynamic> json) {
    return WorkoutSession(
      id: json['id'] as String,
      workout: Workout.fromJson(json['workout'] as Map<String, dynamic>),
      startTime: DateTime.parse(json['startTime'] as String),
      currentExerciseIndex: json['currentExerciseIndex'] as int,
      completedExerciseIndices:
          (json['completedExerciseIndices'] as List).cast<int>(),
      status: SessionStatus.values.firstWhere(
        (e) => e.name == json['status'],
      ),
      pausedAt: json['pausedAt'] != null
          ? DateTime.parse(json['pausedAt'] as String)
          : null,
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
      totalPausedSeconds: json['totalPausedSeconds'] as int,
    );
  }
}
