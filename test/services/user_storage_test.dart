import 'package:flutter_test/flutter_test.dart';
import 'package:baby_workout/models/user_profile.dart';
import 'package:baby_workout/services/user_storage.dart';
import 'package:baby_workout/models/exercise.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('UserStorage', () {
    late UserStorage storage;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      storage = UserStorage();
    });

    tearDown(() async {
      await storage.clearAll();
    });

    test('saveProfile and loadProfile work correctly', () async {
      final profile = const UserProfile(
        babyAgeInMonths: 6,
        babyHasNeckControl: true,
        fitnessLevel: Difficulty.intermediate,
        limitations: ['lower back pain'],
        totalWorkoutsCompleted: 10,
        totalMinutes: 100,
        currentStreak: 5,
      );

      await storage.saveProfile(profile);
      final loaded = await storage.loadProfile();

      expect(loaded, isNotNull);
      expect(loaded!.babyAgeInMonths, 6);
      expect(loaded.babyHasNeckControl, true);
      expect(loaded.fitnessLevel, Difficulty.intermediate);
      expect(loaded.limitations, ['lower back pain']);
      expect(loaded.totalWorkoutsCompleted, 10);
      expect(loaded.totalMinutes, 100);
      expect(loaded.currentStreak, 5);
    });

    test('loadProfile returns null when no profile exists', () async {
      final loaded = await storage.loadProfile();
      expect(loaded, isNull);
    });

    test('saveProfile with lastWorkoutDate preserves date', () async {
      final now = DateTime.now();
      final profile = UserProfile(
        babyAgeInMonths: 6,
        babyHasNeckControl: true,
        fitnessLevel: Difficulty.beginner,
        lastWorkoutDate: now,
      );

      await storage.saveProfile(profile);
      final loaded = await storage.loadProfile();

      expect(loaded, isNotNull);
      expect(loaded!.lastWorkoutDate, isNotNull);
      // Compare timestamps (ignore microseconds)
      expect(
        loaded.lastWorkoutDate!.millisecondsSinceEpoch,
        now.millisecondsSinceEpoch,
      );
    });

    test('updateBabyAge updates only age', () async {
      final profile = const UserProfile(
        babyAgeInMonths: 3,
        babyHasNeckControl: false,
        fitnessLevel: Difficulty.beginner,
      );

      await storage.saveProfile(profile);
      await storage.updateBabyAge(6);

      final loaded = await storage.loadProfile();
      expect(loaded!.babyAgeInMonths, 6);
      expect(loaded.babyHasNeckControl, false); // Unchanged
    });

    test('updateBabyNeckControl updates only neck control', () async {
      final profile = const UserProfile(
        babyAgeInMonths: 3,
        babyHasNeckControl: false,
        fitnessLevel: Difficulty.beginner,
      );

      await storage.saveProfile(profile);
      await storage.updateBabyNeckControl(true);

      final loaded = await storage.loadProfile();
      expect(loaded!.babyHasNeckControl, true);
      expect(loaded.babyAgeInMonths, 3); // Unchanged
    });

    test('updateFitnessLevel updates only fitness level', () async {
      final profile = const UserProfile(
        babyAgeInMonths: 6,
        babyHasNeckControl: true,
        fitnessLevel: Difficulty.beginner,
      );

      await storage.saveProfile(profile);
      await storage.updateFitnessLevel(Difficulty.intermediate);

      final loaded = await storage.loadProfile();
      expect(loaded!.fitnessLevel, Difficulty.intermediate);
      expect(loaded.babyAgeInMonths, 6); // Unchanged
    });

    test('updateLimitations updates only limitations', () async {
      final profile = const UserProfile(
        babyAgeInMonths: 6,
        babyHasNeckControl: true,
        fitnessLevel: Difficulty.beginner,
      );

      await storage.saveProfile(profile);
      await storage.updateLimitations(['knee pain', 'wrist pain']);

      final loaded = await storage.loadProfile();
      expect(loaded!.limitations, ['knee pain', 'wrist pain']);
      expect(loaded.babyAgeInMonths, 6); // Unchanged
    });

    test('updateWorkoutStats updates all workout-related stats', () async {
      final profile = const UserProfile(
        babyAgeInMonths: 6,
        babyHasNeckControl: true,
        fitnessLevel: Difficulty.beginner,
        totalWorkoutsCompleted: 5,
        totalMinutes: 50,
        currentStreak: 2,
      );

      await storage.saveProfile(profile);

      final lastWorkout = DateTime.now();
      await storage.updateWorkoutStats(
        totalWorkoutsCompleted: 6,
        totalMinutes: 60,
        currentStreak: 3,
        lastWorkoutDate: lastWorkout,
      );

      final loaded = await storage.loadProfile();
      expect(loaded!.totalWorkoutsCompleted, 6);
      expect(loaded.totalMinutes, 60);
      expect(loaded.currentStreak, 3);
      expect(loaded.lastWorkoutDate, isNotNull);
    });

    test('hasProfile returns false when no profile exists', () async {
      final exists = await storage.hasProfile();
      expect(exists, false);
    });

    test('hasProfile returns true when profile exists', () async {
      final profile = const UserProfile(
        babyAgeInMonths: 6,
        babyHasNeckControl: true,
        fitnessLevel: Difficulty.beginner,
      );

      await storage.saveProfile(profile);

      final exists = await storage.hasProfile();
      expect(exists, true);
    });

    test('deleteProfile removes all profile data', () async {
      final profile = const UserProfile(
        babyAgeInMonths: 6,
        babyHasNeckControl: true,
        fitnessLevel: Difficulty.beginner,
        totalWorkoutsCompleted: 10,
      );

      await storage.saveProfile(profile);
      await storage.deleteProfile();

      final loaded = await storage.loadProfile();
      expect(loaded, isNull);

      final exists = await storage.hasProfile();
      expect(exists, false);
    });

    test('clearAll removes all data', () async {
      final profile = const UserProfile(
        babyAgeInMonths: 6,
        babyHasNeckControl: true,
        fitnessLevel: Difficulty.beginner,
      );

      await storage.saveProfile(profile);
      await storage.clearAll();

      final loaded = await storage.loadProfile();
      expect(loaded, isNull);
    });

    test('saveProfile handles profile without lastWorkoutDate', () async {
      final profile = const UserProfile(
        babyAgeInMonths: 3,
        babyHasNeckControl: false,
        fitnessLevel: Difficulty.beginner,
      );

      await storage.saveProfile(profile);
      final loaded = await storage.loadProfile();

      expect(loaded, isNotNull);
      expect(loaded!.lastWorkoutDate, isNull);
    });
  });
}
