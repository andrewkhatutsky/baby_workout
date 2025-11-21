import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:baby_workout/models/exercise.dart';
import 'package:baby_workout/models/user_profile.dart';
import 'package:baby_workout/models/workout.dart';
import 'package:baby_workout/services/workout_generator.dart';

void main() {
  group('WorkoutGenerator', () {
    late WorkoutGenerator generator;
    late List<Exercise> sampleExercises;
    late UserProfile beginnerProfile;
    late UserProfile intermediateProfile;
    late UserProfile advancedProfile;

    setUp(() {
      // Use fixed seed for reproducible tests
      generator = WorkoutGenerator(random: Random(42));

      // Create sample exercises covering different combinations
      sampleExercises = [
        // Beginner exercises
        const Exercise(
          id: 'beg_full_1',
          name: 'Baby Squats',
          description: 'Squats with baby',
          duration: 45,
          restDuration: 20,
          babyDistractionTips: 'Smile at baby',
          difficulty: Difficulty.beginner,
          focusArea: FocusArea.fullBody,
          requiresNeckStability: true,
        ),
        const Exercise(
          id: 'beg_core_1',
          name: 'Pelvic Tilts',
          description: 'Pelvic tilts',
          duration: 45,
          restDuration: 15,
          babyDistractionTips: 'Sing to baby',
          difficulty: Difficulty.beginner,
          focusArea: FocusArea.core,
          requiresNeckStability: false,
        ),
        const Exercise(
          id: 'beg_upper_1',
          name: 'Wall Push-ups',
          description: 'Push-ups against wall',
          duration: 45,
          restDuration: 20,
          babyDistractionTips: 'Talk to baby',
          difficulty: Difficulty.beginner,
          focusArea: FocusArea.upperBody,
          requiresNeckStability: false,
        ),
        const Exercise(
          id: 'beg_lower_1',
          name: 'Calf Raises',
          description: 'Standing calf raises',
          duration: 45,
          restDuration: 15,
          babyDistractionTips: 'Count out loud',
          difficulty: Difficulty.beginner,
          focusArea: FocusArea.lowerBody,
          requiresNeckStability: false,
        ),
        const Exercise(
          id: 'beg_cardio_1',
          name: 'March in Place',
          description: 'Marching',
          duration: 45,
          restDuration: 15,
          babyDistractionTips: 'March to beat',
          difficulty: Difficulty.beginner,
          focusArea: FocusArea.cardio,
          requiresNeckStability: false,
        ),
        const Exercise(
          id: 'beg_full_2',
          name: 'Standing Rocks',
          description: 'Rock side to side',
          duration: 45,
          restDuration: 15,
          babyDistractionTips: 'Hum softly',
          difficulty: Difficulty.beginner,
          focusArea: FocusArea.fullBody,
          requiresNeckStability: false,
        ),
        const Exercise(
          id: 'beg_core_2',
          name: 'Cat-Cow',
          description: 'Cat-cow stretch',
          duration: 45,
          restDuration: 15,
          babyDistractionTips: 'Make cat sounds',
          difficulty: Difficulty.beginner,
          focusArea: FocusArea.core,
          requiresNeckStability: false,
        ),

        // Intermediate exercises
        const Exercise(
          id: 'int_full_1',
          name: 'Squat to Press',
          description: 'Squat then press',
          duration: 50,
          restDuration: 25,
          babyDistractionTips: 'Count reps',
          difficulty: Difficulty.intermediate,
          focusArea: FocusArea.fullBody,
          requiresNeckStability: true,
        ),
        const Exercise(
          id: 'int_core_1',
          name: 'Plank',
          description: 'Full plank',
          duration: 50,
          restDuration: 25,
          babyDistractionTips: 'Look at baby',
          difficulty: Difficulty.intermediate,
          focusArea: FocusArea.core,
          requiresNeckStability: false,
        ),
        const Exercise(
          id: 'int_upper_1',
          name: 'Push-ups on Knees',
          description: 'Modified push-ups',
          duration: 50,
          restDuration: 20,
          babyDistractionTips: 'Smile at baby',
          difficulty: Difficulty.intermediate,
          focusArea: FocusArea.upperBody,
          requiresNeckStability: false,
        ),
        const Exercise(
          id: 'int_lower_1',
          name: 'Walking Lunges',
          description: 'Lunges with baby',
          duration: 50,
          restDuration: 20,
          babyDistractionTips: 'Walk around room',
          difficulty: Difficulty.intermediate,
          focusArea: FocusArea.lowerBody,
          requiresNeckStability: true,
        ),
        const Exercise(
          id: 'int_cardio_1',
          name: 'High Knees',
          description: 'High knees in carrier',
          duration: 50,
          restDuration: 20,
          babyDistractionTips: 'Baby in carrier',
          difficulty: Difficulty.intermediate,
          focusArea: FocusArea.cardio,
          requiresBabyCarrier: true,
        ),

        // Advanced exercises
        const Exercise(
          id: 'adv_full_1',
          name: 'Thrusters',
          description: 'Squat to overhead',
          duration: 50,
          restDuration: 30,
          babyDistractionTips: 'Explosive movement',
          difficulty: Difficulty.advanced,
          focusArea: FocusArea.fullBody,
          requiresNeckStability: true,
        ),
        const Exercise(
          id: 'adv_core_1',
          name: 'Plank Hold',
          description: 'Advanced plank',
          duration: 60,
          restDuration: 30,
          babyDistractionTips: 'Hold steady',
          difficulty: Difficulty.advanced,
          focusArea: FocusArea.core,
          requiresNeckStability: false,
        ),
        const Exercise(
          id: 'adv_upper_1',
          name: 'Full Push-ups',
          description: 'Standard push-ups',
          duration: 50,
          restDuration: 30,
          babyDistractionTips: 'Baby underneath',
          difficulty: Difficulty.advanced,
          focusArea: FocusArea.upperBody,
          requiresNeckStability: false,
        ),
      ];

      // Create user profiles
      beginnerProfile = const UserProfile(
        babyAgeInMonths: 3,
        babyHasNeckControl: false,
        fitnessLevel: Difficulty.beginner,
      );

      intermediateProfile = const UserProfile(
        babyAgeInMonths: 6,
        babyHasNeckControl: true,
        fitnessLevel: Difficulty.intermediate,
      );

      advancedProfile = const UserProfile(
        babyAgeInMonths: 8,
        babyHasNeckControl: true,
        fitnessLevel: Difficulty.advanced,
      );
    });

    group('generateWorkout', () {
      test('generates workout with correct number of exercises', () async {
        final workout = await generator.generateWorkout(
          exercises: sampleExercises,
          userProfile: beginnerProfile,
          targetExerciseCount: 7,
        );

        expect(workout.exercises.length, lessThanOrEqualTo(7));
        expect(workout.exercises.length, greaterThanOrEqualTo(6));
      });

      test('respects baby neck control requirement', () async {
        final workout = await generator.generateWorkout(
          exercises: sampleExercises,
          userProfile: beginnerProfile, // No neck control
        );

        // No exercises should require neck stability
        expect(
          workout.exercises.every((e) => !e.requiresNeckStability),
          true,
        );
      });

      test('includes exercises when baby has neck control', () async {
        final workout = await generator.generateWorkout(
          exercises: sampleExercises,
          userProfile: intermediateProfile, // Has neck control
        );

        // Can include exercises requiring neck stability
        expect(workout.exercises.isNotEmpty, true);
      });

      test('respects difficulty level', () async {
        final workout = await generator.generateWorkout(
          exercises: sampleExercises,
          userProfile: beginnerProfile,
        );

        // Should only include beginner exercises
        expect(
          workout.exercises.every((e) => e.difficulty == Difficulty.beginner),
          true,
        );
      });

      test('intermediate includes intermediate and beginner', () async {
        final workout = await generator.generateWorkout(
          exercises: sampleExercises,
          userProfile: intermediateProfile,
        );

        // Should include intermediate or beginner
        expect(
          workout.exercises.every((e) =>
              e.difficulty == Difficulty.intermediate ||
              e.difficulty == Difficulty.beginner),
          true,
        );
      });

      test('respects focus area when specified', () async {
        final workout = await generator.generateWorkout(
          exercises: sampleExercises,
          userProfile: intermediateProfile,
          focusArea: FocusArea.core,
        );

        // All exercises should be core
        expect(
          workout.exercises.every((e) => e.focusArea == FocusArea.core),
          true,
        );
      });

      test('prioritizes non-recent exercises', () async {
        final recentIds = ['beg_core_1', 'beg_upper_1', 'beg_lower_1'];

        final workout = await generator.generateWorkout(
          exercises: sampleExercises,
          userProfile: beginnerProfile,
          recentExerciseIds: recentIds,
          targetExerciseCount: 6,
        );

        // Count available non-recent exercises for this profile
        final compatibleExercises = sampleExercises
            .where((e) =>
                e.difficulty == Difficulty.beginner &&
                !e.requiresNeckStability)
            .toList();
        final nonRecentAvailable =
            compatibleExercises.where((e) => !recentIds.contains(e.id)).length;

        // Count recent exercises in the workout
        final recentCount =
            workout.exercises.where((e) => recentIds.contains(e.id)).length;

        // If we have enough non-recent exercises, should not use recent ones
        if (workout.exercises.length <= nonRecentAvailable) {
          expect(recentCount, 0,
              reason:
                  'Should not include recent exercises when enough non-recent available');
        } else {
          // Only use recent if we exhausted non-recent options
          final nonRecentInWorkout = workout.exercises.length - recentCount;
          expect(nonRecentInWorkout, nonRecentAvailable,
              reason:
                  'Should use all non-recent exercises before adding recent ones');
        }
      });

      test('can include recent exercises if needed', () async {
        // Only 3 non-neck exercises available for beginner
        final limitedExercises = sampleExercises
            .where((e) =>
                e.difficulty == Difficulty.beginner && !e.requiresNeckStability)
            .toList();

        final allIds = limitedExercises.map((e) => e.id).toList();

        // Request workout even though all available are "recent"
        final workout = await generator.generateWorkout(
          exercises: sampleExercises,
          userProfile: beginnerProfile,
          recentExerciseIds: allIds,
          targetExerciseCount: 6,
        );

        // Should still generate workout (falls back to recent exercises)
        expect(workout.exercises.isNotEmpty, true);
      });

      test('sets correct workout properties', () async {
        final workout = await generator.generateWorkout(
          exercises: sampleExercises,
          userProfile: intermediateProfile,
          focusArea: FocusArea.core,
        );

        expect(workout.id, isNotEmpty);
        expect(workout.difficulty, Difficulty.intermediate);
        expect(workout.focusArea, FocusArea.core);
        expect(workout.generatedAt, isNotNull);
      });

      test('infers full body when mixed focus areas', () async {
        final workout = await generator.generateWorkout(
          exercises: sampleExercises,
          userProfile: intermediateProfile,
          // No focus area specified - should be mixed
        );

        // If less than 50% are same focus area, should infer fullBody
        final focusCounts = <FocusArea, int>{};
        for (final ex in workout.exercises) {
          focusCounts[ex.focusArea] = (focusCounts[ex.focusArea] ?? 0) + 1;
        }

        final maxCount =
            focusCounts.values.isEmpty ? 0 : focusCounts.values.reduce((a, b) => a > b ? a : b);

        if (maxCount < workout.exercises.length / 2) {
          expect(workout.focusArea, FocusArea.fullBody);
        }
      });

      test('throws when no compatible exercises available', () async {
        // Advanced profile, but only beginner exercises available
        final beginnerOnly = sampleExercises
            .where((e) => e.difficulty == Difficulty.beginner)
            .toList();

        expect(
          () => generator.generateWorkout(
            exercises: beginnerOnly,
            userProfile: advancedProfile, // Advanced won't match beginners
          ),
          throwsException,
        );
      });
    });

    group('getCompatibleExerciseCount', () {
      test('returns correct count for beginner without neck control', () {
        final count = generator.getCompatibleExerciseCount(
          exercises: sampleExercises,
          userProfile: beginnerProfile,
        );

        // Should count beginner exercises without neck stability requirement
        expect(count, greaterThan(0));
      });

      test('returns correct count for intermediate with neck control', () {
        final count = generator.getCompatibleExerciseCount(
          exercises: sampleExercises,
          userProfile: intermediateProfile,
        );

        // Should include intermediate and beginner
        expect(count, greaterThan(0));
      });

      test('returns correct count for specific focus area', () {
        final count = generator.getCompatibleExerciseCount(
          exercises: sampleExercises,
          userProfile: intermediateProfile,
          focusArea: FocusArea.core,
        );

        // Should only count core exercises
        expect(count, greaterThan(0));
      });

      test('returns 0 when no compatible exercises', () {
        // Advanced exercises only
        final advancedOnly = sampleExercises
            .where((e) => e.difficulty == Difficulty.advanced)
            .toList();

        final count = generator.getCompatibleExerciseCount(
          exercises: advancedOnly,
          userProfile: beginnerProfile, // Beginner won't match advanced
        );

        expect(count, 0);
      });
    });
  });
}
