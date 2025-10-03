# Phase 2 Implementation Plan - Essential User Features

## Current State Analysis
✅ **Completed Infrastructure:**
- 6 comprehensive data models with JSON serialization
- 3 core services (LocalStorage, Auth, Workout)
- 3 Riverpod providers for state management
- 10 sample exercises + 6 workout templates
- Basic app shell with navigation tabs

🔄 **Current UI State:** All tabs show placeholder "Coming Soon" screens

## Phase 2 Implementation Strategy

### **Priority Order & Dependencies**
1. **User Onboarding** (Foundation) - Required for all other features
2. **Exercise Library** (Data Display) - Uses existing exercise data
3. **Workout Templates** (Data Display) - Uses existing workout data
4. **Workout Tracking** (Interactive) - Builds on templates
5. **Progress Logging** (Data Input) - Simple weight tracking

### **Implementation Plan**

## **Sprint 1: User Onboarding & Foundation (3-4 screens)**

### 1.1 User Profile Setup Screen
- **File**: `lib/screens/auth/profile_setup_screen.dart`
- **Features**: Form with user details (name, age, height, weight, goals)
- **Integration**: Uses `AuthProvider` and `UserProfileFormProvider`
- **Navigation**: Replaces splash screen for new users

### 1.2 Onboarding Flow Screens
- **Files**: `lib/screens/auth/welcome_screen.dart`, `onboarding_screen.dart`
- **Features**: Welcome message, app intro, goal selection
- **Flow**: Welcome → Profile Setup → Main App

### 1.3 App Initialization Logic
- **Modify**: `lib/main.dart` and `lib/screens/splash_screen.dart`
- **Logic**: Check if user exists → show onboarding vs main app
- **Integration**: Uses `AuthService.hasUserData()`

## **Sprint 2: Exercise Library (2-3 screens)**

### 2.1 Exercise Library Screen
- **File**: `lib/screens/workout/exercise_library_screen.dart`
- **Features**:
  - Grid/list view of exercises with images
  - Search bar with real-time filtering
  - Category filters (muscle groups, equipment, difficulty)
  - Exercise cards showing name, type, difficulty
- **Integration**: Uses `ExerciseProvider` and `filteredExercisesProvider`

### 2.2 Exercise Detail Screen
- **File**: `lib/screens/workout/exercise_detail_screen.dart`
- **Features**:
  - Full exercise description and instructions
  - Step-by-step instructions list
  - Muscle groups targeted (visual indicators)
  - Equipment needed, difficulty level
  - "Add to Favorites" functionality
- **Integration**: Uses `exerciseByIdProvider`

### 2.3 Exercise Filter Bottom Sheet
- **File**: `lib/widgets/workout/exercise_filter_sheet.dart`
- **Features**: Filter by muscle groups, equipment, difficulty, type
- **Integration**: Updates `ExerciseFiltersProvider`

## **Sprint 3: Workout Templates Browser (2 screens)**

### 3.1 Workout Templates Screen
- **File**: `lib/screens/workout/workout_templates_screen.dart`
- **Features**:
  - Card layout showing workout previews
  - Filter by difficulty, duration, equipment
  - Quick stats (duration, exercises count, difficulty)
  - Search functionality
- **Integration**: Uses `WorkoutProvider` and `filteredWorkoutTemplatesProvider`

### 3.2 Workout Template Detail Screen
- **File**: `lib/screens/workout/workout_template_detail_screen.dart`
- **Features**:
  - Complete workout overview
  - Exercise list with sets/reps/weights
  - Estimated duration and calories
  - Equipment needed checklist
  - "Start Workout" button
- **Integration**: Uses `workoutTemplateByIdProvider`

## **Sprint 4: Basic Workout Tracking (3-4 screens)**

### 4.1 Active Workout Session Screen
- **File**: `lib/screens/workout/active_workout_screen.dart`
- **Features**:
  - Current exercise display
  - Set completion logging (reps, weight)
  - Next/previous exercise navigation
  - Workout timer
  - Exercise instructions quick view
- **Integration**: Uses `CurrentWorkoutSessionProvider`

### 4.2 Rest Timer Screen/Bottom Sheet
- **File**: `lib/widgets/workout/rest_timer_widget.dart`
- **Features**:
  - Countdown timer with progress indicator
  - Skip rest button
  - Next exercise preview
- **Integration**: Uses `RestTimerProvider`

### 4.3 Workout Summary Screen
- **File**: `lib/screens/workout/workout_summary_screen.dart`
- **Features**:
  - Completed workout statistics
  - Sets/reps/weight summary
  - Duration and calories burned
  - Workout rating (1-5 stars)
  - Save workout button
- **Integration**: Uses workout completion data

### 4.4 Workout History Screen
- **File**: `lib/screens/workout/workout_history_screen.dart`
- **Features**:
  - List of past workouts
  - Basic filtering (date, workout type)
  - Workout cards with key stats
- **Integration**: Uses `userWorkoutSessionsProvider`

## **Sprint 5: Simple Progress Logging (2 screens)**

### 5.1 Progress Logging Screen
- **File**: `lib/screens/progress/progress_logging_screen.dart`
- **Features**:
  - Weight input form with date picker
  - Progress chart (simple line chart)
  - Recent weight entries list
  - Quick weight logging widget
- **Integration**: Uses progress providers (to be created)

### 5.2 Progress History Screen
- **File**: `lib/screens/progress/progress_history_screen.dart`
- **Features**:
  - Historical weight data
  - Basic progress metrics
  - Goal tracking (if target weight set)

## **Navigation & Routing Updates**

### Update Existing Tab Structure
- **Workout Tab**: Navigate to Exercise Library → Templates → Active Workout
- **Progress Tab**: Show Progress Logging screen
- **Profile Tab**: Show user profile with edit capability

### Add Named Routes
- **Update**: `lib/main.dart`
- **Routes**: All new screens with proper navigation flow
- **Deep Linking**: Support for direct navigation to specific screens

## **Shared Widgets & Components**

### New Reusable Widgets
- `ExerciseCard` - Display exercise preview
- `WorkoutCard` - Display workout template preview
- `SetLogWidget` - Log individual sets in workouts
- `FilterChips` - Reusable filter UI components
- `ProgressChart` - Simple weight progress chart
- `LoadingStates` - Consistent loading indicators
- `EmptyStates` - Consistent empty state screens

## **Provider Enhancements**

### Additional Providers Needed
- `ProgressProvider` - For weight and measurement tracking
- `NavigationProvider` - For complex navigation state
- `OnboardingProvider` - For onboarding flow state

## **Success Metrics for Phase 2**
- ✅ Users can complete onboarding and create profile
- ✅ Users can browse and search exercise library
- ✅ Users can view and select workout templates
- ✅ Users can start, track, and complete basic workouts
- ✅ Users can log weight and view progress over time

## **Estimated Timeline**
- **Sprint 1 (Onboarding)**: 2-3 days
- **Sprint 2 (Exercise Library)**: 3-4 days
- **Sprint 3 (Workout Templates)**: 2-3 days
- **Sprint 4 (Workout Tracking)**: 4-5 days
- **Sprint 5 (Progress Logging)**: 2-3 days

**Total Phase 2 Duration**: ~2-3 weeks

## **Technical Considerations**
- All screens will integrate with existing providers
- Focus on Material Design 3 consistency
- Responsive design for different screen sizes
- Error handling and loading states for all async operations
- Form validation for user inputs

---
*Created: September 24, 2025*
*Status: Ready to implement*