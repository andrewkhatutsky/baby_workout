import 'package:flutter_test/flutter_test.dart';
import 'package:baby_workout/models/exercise.dart';
import 'package:baby_workout/services/exercise_filters.dart';

void main() {
  group('ExerciseFilters', () {
    // Sample exercises for testing
    late List<Exercise> sampleExercises;

    setUp(() {
      sampleExercises = [
        const Exercise(
          id: 'ex1',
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
          id: 'ex2',
          name: 'Plank',
          description: 'Plank hold',
          duration: 50,
          restDuration: 20,
          babyDistractionTips: 'Talk to baby',
          difficulty: Difficulty.intermediate,
          focusArea: FocusArea.core,
          requiresNeckStability: false,
        ),
        const Exercise(
          id: 'ex3',
          name: 'Push-ups',
          description: 'Full push-ups',
          duration: 50,
          restDuration: 25,
          babyDistractionTips: 'Look at baby',
          difficulty: Difficulty.advanced,
          focusArea: FocusArea.upperBody,
          requiresNeckStability: false,
        ),
        const Exercise(
          id: 'ex4',
          name: 'Wall Push-ups',
          description: 'Push-ups against wall',
          duration: 45,
          restDuration: 15,
          babyDistractionTips: 'Sing to baby',
          difficulty: Difficulty.beginner,
          focusArea: FocusArea.upperBody,
          requiresNeckStability: false,
        ),
        const Exercise(
          id: 'ex5',
          name: 'Overhead Press',
          description: 'Press baby overhead',
          duration: 50,
          restDuration: 20,
          babyDistractionTips: 'Count reps',
          difficulty: Difficulty.intermediate,
          focusArea: FocusArea.fullBody,
          requiresNeckStability: true,
        ),
      ];
    });

    group('filterByBabyCompatibility', () {
      test('filters out exercises requiring neck stability when baby lacks it',
          () {
        final result = ExerciseFilters.filterByBabyCompatibility(
          exercises: sampleExercises,
          babyAgeInMonths: 3,
          babyHasNeckControl: false,
        );

        // Should exclude ex1 and ex5 (require neck stability)
        expect(result.length, 3);
        expect(result.any((e) => e.id == 'ex1'), false);
        expect(result.any((e) => e.id == 'ex5'), false);
        expect(result.any((e) => e.id == 'ex2'), true);
        expect(result.any((e) => e.id == 'ex3'), true);
        expect(result.any((e) => e.id == 'ex4'), true);
      });

      test('includes all exercises when baby has neck control', () {
        final result = ExerciseFilters.filterByBabyCompatibility(
          exercises: sampleExercises,
          babyAgeInMonths: 6,
          babyHasNeckControl: true,
        );

        expect(result.length, sampleExercises.length);
      });
    });

    group('filterByDifficulty', () {
      test('beginner level includes only beginner exercises', () {
        final result = ExerciseFilters.filterByDifficulty(
          exercises: sampleExercises,
          difficulty: Difficulty.beginner,
        );

        expect(result.length, 2);
        expect(result.every((e) => e.difficulty == Difficulty.beginner), true);
      });

      test('intermediate level includes intermediate and beginner', () {
        final result = ExerciseFilters.filterByDifficulty(
          exercises: sampleExercises,
          difficulty: Difficulty.intermediate,
        );

        expect(result.length, 4); // 2 beginner + 2 intermediate
        expect(
          result.every((e) =>
              e.difficulty == Difficulty.intermediate ||
              e.difficulty == Difficulty.beginner),
          true,
        );
      });

      test('advanced level includes advanced and intermediate', () {
        final result = ExerciseFilters.filterByDifficulty(
          exercises: sampleExercises,
          difficulty: Difficulty.advanced,
        );

        expect(result.length, 3); // 2 intermediate + 1 advanced
        expect(
          result.every((e) =>
              e.difficulty == Difficulty.advanced ||
              e.difficulty == Difficulty.intermediate),
          true,
        );
      });
    });

    group('filterByFocusArea', () {
      test('filters exercises by focus area correctly', () {
        final result = ExerciseFilters.filterByFocusArea(
          exercises: sampleExercises,
          focusArea: FocusArea.upperBody,
        );

        expect(result.length, 2);
        expect(result.every((e) => e.focusArea == FocusArea.upperBody), true);
      });

      test('returns empty list when no exercises match focus area', () {
        final result = ExerciseFilters.filterByFocusArea(
          exercises: sampleExercises,
          focusArea: FocusArea.cardio,
        );

        expect(result.isEmpty, true);
      });
    });

    group('prioritizeNonRecentExercises', () {
      test('returns all exercises when no recent IDs provided', () {
        final result = ExerciseFilters.prioritizeNonRecentExercises(
          exercises: sampleExercises,
          recentExerciseIds: [],
        );

        expect(result.length, sampleExercises.length);
      });

      test('places non-recent exercises first', () {
        final result = ExerciseFilters.prioritizeNonRecentExercises(
          exercises: sampleExercises,
          recentExerciseIds: ['ex2', 'ex4'],
        );

        expect(result.length, sampleExercises.length);

        // First 3 should be non-recent (ex1, ex3, ex5)
        expect(result[0].id, isNot(anyOf('ex2', 'ex4')));
        expect(result[1].id, isNot(anyOf('ex2', 'ex4')));
        expect(result[2].id, isNot(anyOf('ex2', 'ex4')));

        // Last 2 should be recent (ex2, ex4)
        final lastTwo = result.skip(3).toList();
        expect(lastTwo.any((e) => e.id == 'ex2'), true);
        expect(lastTwo.any((e) => e.id == 'ex4'), true);
      });

      test('handles all exercises being recent', () {
        final allIds = sampleExercises.map((e) => e.id).toList();
        final result = ExerciseFilters.prioritizeNonRecentExercises(
          exercises: sampleExercises,
          recentExerciseIds: allIds,
        );

        // Should still return all exercises (as recent)
        expect(result.length, sampleExercises.length);
      });

      test('handles no exercises being recent', () {
        final result = ExerciseFilters.prioritizeNonRecentExercises(
          exercises: sampleExercises,
          recentExerciseIds: ['nonexistent1', 'nonexistent2'],
        );

        // Should return all exercises (as non-recent)
        expect(result.length, sampleExercises.length);
      });
    });
  });
}
