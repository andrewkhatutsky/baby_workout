# Baby Workout App - Product Specification

## Overview

A mobile fitness app designed for parents to complete quick, effective 10-minute workouts while caring for their babies. The app provides baby-friendly exercises that incorporate or accommodate the presence of a baby.

## Target Users

- New parents (postpartum mothers and fathers)
- Stay-at-home parents
- Parents with limited childcare options
- Parents looking to bond with their baby while staying active

## Core Features

### 1. Dynamic Workout Generation

**10-Minute Workouts**

- Dynamically generated workout routines that last exactly 10 minutes
- Each workout consists of 6-8 exercises selected from an exercise library
- 45-60 seconds per exercise with 15-30 second rest periods
- Workouts are generated based on:
  - User's fitness level (Beginner, Intermediate, Advanced)
  - Desired focus area (Full Body, Core, Upper Body, Lower Body, Cardio)
  - Baby's capabilities (age, neck control)
  - Exercise baby accommodation flags:
    - requiresBabyHeld: Baby must be held during exercise
    - requiresBabyCarrier: Baby should be in carrier
    - requiresNeckStability: Baby needs neck control
    - babyCanBeNearby: Baby can be on mat/nearby

**Exercise Types**

- Baby squats (holding baby)
- Baby overhead presses
- Lunges with baby
- Push-ups (baby underneath or nearby)
- Plank holds (with baby interaction)
- Bridges (baby on hips)
- Wall sits (holding baby)
- Russian twist holding baby
- Dancing cardio (with baby)

### 2. Workout Session

**Pre-Workout**

- Quick safety checklist
- Baby readiness check (fed, clean diaper, happy mood)
- Equipment needed (mat, water, toys for baby)

**During Workout**

- Large, clear exercise demonstrations (video or animated GIF)
- Timer with progress bar
- Visual and audio cues for transitions
- Pause/resume functionality (for baby interruptions)
- Baby distraction tips for each exercise

**Post-Workout**

- Workout completion celebration
- Cool-down stretches (2-3 minutes)
- Progress tracking

### 3. User Profile & Progress

**User Data**

- Baby's age (affects workout recommendations)
- Fitness level
- Any postpartum considerations or physical limitations
- Workout history

**Progress Tracking**

- Total workouts completed
- Total time exercised
- Streak tracking (consecutive days)
- Achievements/badges
- Fitness milestones

## User Interface

### Home Screen

- Quick start: Jump into today's recommended workout
- Flags on workout parameters (baby capabilities)
- Stats summary widget

### Workout Screen

- Full-screen exercise demonstration
- Large, visible timer
- Progress indicator (Exercise X of Y)
- Emergency pause button
- If paused, can resume or abandon

### Profile Screen

- User stats and achievements
- Settings (notifications, baby age, fitness level)
- Workout history calendar
- Goals and streaks

## Technical Requirements

### Platform

- iOS and Android native apps
- Offline-first functionality (all workouts available offline)

### Performance

- Fast app startup (< 2 seconds)
- Smooth exercise transitions
- Minimal battery drain during workouts

### Accessibility

- Large touch targets for easy one-handed operation
- Audio cues for exercise changes (parent doesn't need to look at screen)
- Adjustable text size
- High contrast mode

## MVP Features (Phase 1)

### ✅ Completed
1. **Exercise library with baby accommodation flags** (57 exercises)
   - 23 Beginner, 21 Intermediate, 13 Advanced exercises
   - All exercises include baby distraction tips
   - Safety-focused: No dangerous high-movement exercises with baby nearby
   - JSON-based storage in `lib/data/exercises.json`

2. **Dynamic workout generation** based on baby capabilities and user fitness level
   - Smart filtering by baby neck control requirement (safety critical)
   - Difficulty matching with one-level-below inclusion for variety
   - Focus area targeting (Full Body, Core, Upper/Lower Body, Cardio)
   - Intelligent recency handling: prioritizes fresh exercises, falls back to recent if needed
   - Comprehensive test coverage (26 tests)

3. **Data models** for all core entities
   - Exercise, Workout, UserProfile, WorkoutSession models
   - Full JSON serialization support
   - Baby compatibility checking built-in

4. **Storage layer** for persistence
   - SQLite database for workout history with exercise tracking
   - SharedPreferences for user profile
   - Stores exercise IDs as JSON arrays for true variety tracking
   - Stats calculation: total workouts, minutes, streaks
   - Date-based queries for calendar views
   - 20 comprehensive tests covering all storage operations

### 🚧 In Progress / To Do
5. Basic workout player with timer
6. Simple progress tracking UI (display stats from storage)
7. User profile management UI

## Future Enhancements (Phase 2+)

- Custom workout builder
- Partner workouts (two-parent exercises)
- Nutrition tips for breastfeeding/postpartum
- Community features (share progress, challenges)
- Integration with fitness trackers
- Video demonstrations with real parents and babies
- Music integration
- Postpartum-specific recovery programs
- Diastasis recti safe exercises filter

## Technical Implementation Notes

### Exercise Library Design
- **57 exercises** stored in JSON format for easy editing
- Each exercise includes comprehensive metadata:
  - Timing: duration (45-60s), rest period (15-30s)
  - Classification: difficulty, focus area
  - Baby requirements: 4 boolean flags for different accommodation types
  - Guidance: descriptions and baby distraction tips
- Safety principle: Removed all high-intensity movements with baby nearby (burpees, mountain climbers)
- Exercises prioritize controlled movements when baby is present

### Workout Generation Algorithm
1. **Safety Filters** (required, applied in order):
   - Baby compatibility: Filters by neck control requirement
   - Difficulty matching: User's level + one below for variety
   - Focus area: Optional targeting for specific body areas

2. **Variety Optimization** (optional):
   - Prioritizes non-recent exercises to front of list
   - Falls back to recent exercises only if insufficient fresh options
   - Guarantees all non-recent exercises selected before any recent ones

3. **Exercise Selection**:
   - Targets 6-8 exercises for ~10 minute duration
   - Balanced selection across focus areas for full-body workouts
   - Randomization within priority groups maintains variety

### Storage Layer Architecture

**SQLite Database** (`lib/data/database_helper.dart`):
- Stores workout history with full exercise details
- Exercise IDs stored as JSON arrays for flexibility
- Indexed queries for performance (completed_at, was_completed)
- Methods:
  - `saveWorkout()` - Store completed/abandoned workouts
  - `getRecentExerciseIds()` - Get unique exercise IDs from last N workouts
  - `getTotalCompletedCount()` / `getTotalMinutesExercised()` - Stats
  - `getWorkoutCountForDate()` - For streak calculation
  - `getDatesWithWorkouts()` - For calendar view

**SharedPreferences** (`lib/services/user_storage.dart`):
- User profile persistence (baby age, neck control, fitness level, limitations)
- Workout stats (total completed, total minutes, current streak, last workout date)
- Individual field update methods for efficiency
- Profile existence checking for onboarding flow

### Testing Strategy
- **46 comprehensive tests** covering:
  - Workout generation: Filter correctness (safety critical), recency prioritization
  - Storage layer: CRUD operations, stats calculation, date-based queries
  - Data models: Serialization, compatibility checking
- Fixed random seed for reproducible test results

## Safety Considerations

- Clear disclaimers about consulting healthcare providers
- Postpartum recovery guidelines
- Baby safety tips prominently displayed
- Age-appropriate baby involvement guidelines
- Emergency stop instructions
- Exercise library vetted for baby safety (no dangerous movements near baby)

## Success Metrics

- Daily active users
- Workout completion rate
- User retention (7-day, 30-day)
- Average workouts per week per user
- User satisfaction rating
- App store ratings

## Content Strategy

- Professional fitness trainer collaboration
- Postpartum specialist review
- Pediatrician consultation for baby safety
- Regular content updates (new workouts monthly)

## Design Principles

1. **Simplicity**: Easy to use with one hand or while distracted
2. **Flexibility**: Workouts must be pausable and resumable
3. **Encouragement**: Positive, non-judgmental tone
4. **Realism**: Acknowledge the challenges of parenting
5. **Safety**: Baby and parent safety above all else
