import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/workout_model.dart';
import '../models/exercise_model.dart';
import '../services/local_storage_service.dart';

// Custom Workout State
class CustomWorkoutState {
  final List<WorkoutTemplate> workouts;
  final bool isLoading;
  final String? error;

  const CustomWorkoutState({
    this.workouts = const [],
    this.isLoading = false,
    this.error,
  });

  CustomWorkoutState copyWith({
    List<WorkoutTemplate>? workouts,
    bool? isLoading,
    String? error,
  }) {
    return CustomWorkoutState(
      workouts: workouts ?? this.workouts,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

// Custom Workout Notifier
class CustomWorkoutNotifier extends StateNotifier<CustomWorkoutState> {
  final LocalStorageService _storageService = LocalStorageService();

  CustomWorkoutNotifier() : super(const CustomWorkoutState()) {
    loadCustomWorkouts();
  }

  Future<void> loadCustomWorkouts() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final workouts = await _storageService.loadCustomWorkouts();
      state = state.copyWith(
        workouts: workouts,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<bool> saveWorkout(WorkoutTemplate workout) async {
    try {
      await _storageService.saveCustomWorkout(workout);

      final updatedWorkouts = List<WorkoutTemplate>.from(state.workouts);
      final existingIndex = updatedWorkouts.indexWhere((w) => w.id == workout.id);

      if (existingIndex != -1) {
        updatedWorkouts[existingIndex] = workout;
      } else {
        updatedWorkouts.add(workout);
      }

      state = state.copyWith(workouts: updatedWorkouts);
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  Future<bool> deleteWorkout(String workoutId) async {
    try {
      await _storageService.deleteCustomWorkout(workoutId);

      final updatedWorkouts = state.workouts.where((w) => w.id != workoutId).toList();
      state = state.copyWith(workouts: updatedWorkouts);
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  WorkoutTemplate? getWorkoutById(String id) {
    try {
      return state.workouts.firstWhere((workout) => workout.id == id);
    } catch (e) {
      return null;
    }
  }

  List<WorkoutTemplate> getWorkoutsByType(WorkoutType type) {
    return state.workouts.where((workout) => workout.type == type).toList();
  }

  List<WorkoutTemplate> getWorkoutsByDifficulty(DifficultyLevel difficulty) {
    return state.workouts.where((workout) => workout.difficulty == difficulty).toList();
  }
}

// Provider
final customWorkoutProvider = StateNotifierProvider<CustomWorkoutNotifier, CustomWorkoutState>((ref) {
  return CustomWorkoutNotifier();
});

// Convenience providers
final customWorkoutsListProvider = Provider<List<WorkoutTemplate>>((ref) {
  return ref.watch(customWorkoutProvider).workouts;
});

final customWorkoutsLoadingProvider = Provider<bool>((ref) {
  return ref.watch(customWorkoutProvider).isLoading;
});

final customWorkoutsErrorProvider = Provider<String?>((ref) {
  return ref.watch(customWorkoutProvider).error;
});