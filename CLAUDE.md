# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Baby Workout is a Flutter mobile app designed for parents to complete quick, effective 10-minute workouts while caring for their babies. The app provides baby-friendly exercises that incorporate or accommodate the presence of a baby.

See SPEC.md for complete product specification including target users, core features, and MVP requirements.

## Development Commands

### Setup
```bash
flutter pub get                    # Install dependencies
```

### Running the App
```bash
flutter run                        # Run on connected device/emulator
flutter run -d chrome              # Run in Chrome browser
flutter run -d ios                 # Run on iOS simulator
flutter run -d android             # Run on Android emulator
```

### Testing
```bash
flutter test                       # Run all tests
flutter test test/path/to/file_test.dart    # Run specific test file
flutter test --coverage            # Run tests with coverage report
```

### Code Quality
```bash
flutter analyze                    # Run static analysis
flutter format .                   # Format all Dart files
flutter format lib/                # Format specific directory
```

### Building
```bash
flutter build apk                  # Build Android APK
flutter build appbundle            # Build Android App Bundle
flutter build ios                  # Build iOS app
flutter build web                  # Build web app
```

### Cleaning
```bash
flutter clean                      # Remove build artifacts
flutter pub get                    # Reinstall after clean
```

## Application Architecture

### Core Design Principles
1. **Simplicity**: Easy to use with one hand or while distracted - no browsing, direct workout access
2. **Flexibility**: Workouts must be pausable and resumable (critical for parent interruptions)
3. **Offline-first**: All workouts available offline
4. **Safety**: Baby and parent safety above all else

### Key Requirements
- Fast app startup (< 2 seconds target)
- Large touch targets for one-handed operation
- Audio cues for exercise changes (parent doesn't need to look at screen)
- Minimal battery drain during workouts

### MVP Features (Phase 1)
- Exercise library with baby accommodation flags
- Dynamic workout generation based on baby capabilities and user fitness level
- Direct workout access (no library browsing - recommended workout on home screen)
- Basic workout player with timer
- Simple progress tracking (workouts completed)
- User profile with baby age and neck control status

### Technical Architecture

**State Management**: Provider
- Simple, well-documented, sufficient for MVP scope
- Easy to migrate if needed in future

**Data Storage**:
- `shared_preferences`: User settings (baby age, fitness level, neck control status)
- `sqflite`: Workout history and progress tracking
- In-memory JSON: Exercise library (seed data for exercises with baby accommodation flags)
- Workouts are dynamically generated, not pre-defined

**Project Structure**:
```
lib/
├── main.dart
├── models/
│   ├── exercise.dart              # Exercise with baby accommodation flags
│   ├── workout.dart               # Workout with derived baby requirements
│   ├── user_profile.dart          # User + baby info + stats
│   └── workout_session.dart       # Active session state
├── data/
│   ├── exercise_data.dart         # Exercise library seed data
│   └── database_helper.dart       # SQLite for history
├── services/
│   └── workout_generator.dart     # Dynamic workout generation logic
├── providers/
│   ├── user_provider.dart         # User profile + baby capabilities
│   ├── workout_provider.dart      # Workout recommendations
│   └── session_provider.dart      # Timer + session state
├── screens/
│   ├── home_screen.dart           # Quick start + stats
│   ├── workout_player_screen.dart # Timer + exercise display
│   └── profile_screen.dart        # Settings + history
├── widgets/
│   ├── exercise_display.dart
│   ├── timer_display.dart
│   ├── stats_summary.dart
│   └── workout_card.dart
└── utils/
    ├── audio_cues.dart
    └── constants.dart
```

**Key Dependencies**:
- `provider`: State management
- `shared_preferences`: User settings persistence
- `sqflite`: Workout history database
- `path_provider`: Database paths
- `audioplayers`: Audio cues for transitions

### Data Models

**Exercise Model** (`models/exercise.dart`):
- Properties: id, name, description, duration, restDuration, babyDistrationTips, difficulty, focusArea
- Baby accommodation flags: requiresBabyHeld, requiresBabyCarrier, requiresNeckStability, babyCanBeNearby

**Workout Model** (`models/workout.dart`):
- Properties: id, difficulty, focusArea, exercises[], generatedAt
- Workouts are dynamically generated, not pre-defined
- Baby accommodation flags: derived from exercises (workout is compatible if baby meets all exercise requirements)
- Methods: getDuration(), getExerciseCount(), getBabyRequirements(), name (computed from difficulty + focus area)

**User Profile Model** (`models/user_profile.dart`):
- Properties: babyAge (months), babyHasNeckControl (bool), fitnessLevel, limitations[], totalWorkoutsCompleted, totalMinutes, currentStreak
- Methods: updateStats(), incrementWorkouts(), canDoWorkout(workout)

**Workout Session Model** (`models/workout_session.dart`):
- Properties: workoutId, startTime, completedExercises[], isPaused, currentExerciseIndex
- Methods: pause(), resume(), complete(), abandon()

### Dynamic Workout Generation Logic
- Filter exercise library by baby requirements (age, neck control)
- Match exercise difficulty to user fitness level
- Select 6-8 exercises for desired focus area
- Generate 10-minute workout from compatible exercises
- Rotate exercises to provide variety
- Avoid recently used exercises
- No browsing UI - system generates and recommends "Today's Workout" on home screen

### Workout Structure
- Each workout: exactly 10 minutes
- 6-8 exercises per workout
- 45-60 seconds per exercise with 15-30 second rest periods
- Categories: Difficulty (Beginner/Intermediate/Advanced), Focus area (Full Body/Core/Upper Body/Lower Body/Cardio)
- Baby accommodation flags per exercise: held, carrier, neck stability required, nearby only

### User Flow
1. **Home Screen**: See recommended workout + baby requirement icons + stats → Tap "Start Workout"
2. **Workout Player**: Large timer + exercise display → Pause if needed → Complete workout
3. **Completion**: Celebration + stats → Return home
4. **Profile**: View history, update baby age/capabilities, see achievements

### Safety Considerations
- Clear disclaimers about consulting healthcare providers
- Postpartum recovery guidelines prominently displayed
- Baby safety tips and age-appropriate involvement guidelines
- Emergency pause functionality is critical
- Baby accommodation flags ensure workouts match baby's developmental stage

## Project Configuration

- **SDK**: Dart 3.10.0+
- **Linting**: Uses `package:flutter_lints/flutter.yaml`
- **Platform Support**: iOS, Android, Web, Linux, macOS, Windows
