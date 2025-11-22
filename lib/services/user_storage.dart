import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_profile.dart';
import '../models/exercise.dart';

/// Storage service for user profile using SharedPreferences
class UserStorage {
  static const String _keyBabyAgeInMonths = 'baby_age_in_months';
  static const String _keyBabyHasNeckControl = 'baby_has_neck_control';
  static const String _keyFitnessLevel = 'fitness_level';
  static const String _keyLimitations = 'limitations';
  static const String _keyTotalWorkoutsCompleted = 'total_workouts_completed';
  static const String _keyTotalMinutes = 'total_minutes';
  static const String _keyCurrentStreak = 'current_streak';
  static const String _keyLastWorkoutDate = 'last_workout_date';

  /// Save user profile to storage
  Future<void> saveProfile(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt(_keyBabyAgeInMonths, profile.babyAgeInMonths);
    await prefs.setBool(_keyBabyHasNeckControl, profile.babyHasNeckControl);
    await prefs.setString(_keyFitnessLevel, profile.fitnessLevel.name);
    await prefs.setStringList(_keyLimitations, profile.limitations);
    await prefs.setInt(
        _keyTotalWorkoutsCompleted, profile.totalWorkoutsCompleted);
    await prefs.setInt(_keyTotalMinutes, profile.totalMinutes);
    await prefs.setInt(_keyCurrentStreak, profile.currentStreak);

    if (profile.lastWorkoutDate != null) {
      await prefs.setString(
        _keyLastWorkoutDate,
        profile.lastWorkoutDate!.toIso8601String(),
      );
    } else {
      await prefs.remove(_keyLastWorkoutDate);
    }
  }

  /// Load user profile from storage
  /// Returns null if no profile exists
  Future<UserProfile?> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();

    // Check if profile exists
    if (!prefs.containsKey(_keyBabyAgeInMonths)) {
      return null;
    }

    final babyAgeInMonths = prefs.getInt(_keyBabyAgeInMonths)!;
    final babyHasNeckControl = prefs.getBool(_keyBabyHasNeckControl) ?? false;
    final fitnessLevelName = prefs.getString(_keyFitnessLevel) ?? 'beginner';
    final limitations = prefs.getStringList(_keyLimitations) ?? [];
    final totalWorkoutsCompleted =
        prefs.getInt(_keyTotalWorkoutsCompleted) ?? 0;
    final totalMinutes = prefs.getInt(_keyTotalMinutes) ?? 0;
    final currentStreak = prefs.getInt(_keyCurrentStreak) ?? 0;
    final lastWorkoutDateString = prefs.getString(_keyLastWorkoutDate);

    // Parse fitness level
    final fitnessLevel = Difficulty.values.firstWhere(
      (d) => d.name == fitnessLevelName,
      orElse: () => Difficulty.beginner,
    );

    // Parse last workout date
    DateTime? lastWorkoutDate;
    if (lastWorkoutDateString != null) {
      lastWorkoutDate = DateTime.parse(lastWorkoutDateString);
    }

    return UserProfile(
      babyAgeInMonths: babyAgeInMonths,
      babyHasNeckControl: babyHasNeckControl,
      fitnessLevel: fitnessLevel,
      limitations: limitations,
      totalWorkoutsCompleted: totalWorkoutsCompleted,
      totalMinutes: totalMinutes,
      currentStreak: currentStreak,
      lastWorkoutDate: lastWorkoutDate,
    );
  }

  /// Update baby age
  Future<void> updateBabyAge(int ageInMonths) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyBabyAgeInMonths, ageInMonths);
  }

  /// Update baby neck control status
  Future<void> updateBabyNeckControl(bool hasNeckControl) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyBabyHasNeckControl, hasNeckControl);
  }

  /// Update fitness level
  Future<void> updateFitnessLevel(Difficulty fitnessLevel) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyFitnessLevel, fitnessLevel.name);
  }

  /// Update limitations
  Future<void> updateLimitations(List<String> limitations) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_keyLimitations, limitations);
  }

  /// Update workout stats (after completing a workout)
  Future<void> updateWorkoutStats({
    required int totalWorkoutsCompleted,
    required int totalMinutes,
    required int currentStreak,
    required DateTime lastWorkoutDate,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt(_keyTotalWorkoutsCompleted, totalWorkoutsCompleted);
    await prefs.setInt(_keyTotalMinutes, totalMinutes);
    await prefs.setInt(_keyCurrentStreak, currentStreak);
    await prefs.setString(
      _keyLastWorkoutDate,
      lastWorkoutDate.toIso8601String(),
    );
  }

  /// Check if profile exists
  Future<bool> hasProfile() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_keyBabyAgeInMonths);
  }

  /// Clear all user data (for testing or reset)
  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  /// Delete profile
  Future<void> deleteProfile() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_keyBabyAgeInMonths);
    await prefs.remove(_keyBabyHasNeckControl);
    await prefs.remove(_keyFitnessLevel);
    await prefs.remove(_keyLimitations);
    await prefs.remove(_keyTotalWorkoutsCompleted);
    await prefs.remove(_keyTotalMinutes);
    await prefs.remove(_keyCurrentStreak);
    await prefs.remove(_keyLastWorkoutDate);
  }
}
