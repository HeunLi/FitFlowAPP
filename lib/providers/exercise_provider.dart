import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/exercise_model.dart';
import '../services/workout_service.dart';

// Workout Service Provider
final workoutServiceProvider = Provider<WorkoutService>((ref) {
  return WorkoutService();
});

// All Exercises Provider
final exercisesProvider = FutureProvider<List<ExerciseModel>>((ref) async {
  final workoutService = ref.read(workoutServiceProvider);
  return await workoutService.getExercises();
});

// Filtered Exercises Provider
final filteredExercisesProvider = FutureProvider<List<ExerciseModel>>((ref) async {
  final workoutService = ref.read(workoutServiceProvider);
  final filters = ref.watch(exerciseFiltersProvider);

  return await workoutService.getExercises(
    searchQuery: filters.searchQuery?.isNotEmpty == true ? filters.searchQuery : null,
    muscleGroups: filters.muscleGroups.isNotEmpty ? filters.muscleGroups : null,
    type: filters.exerciseType,
    difficulty: filters.difficulty,
    equipment: filters.equipment.isNotEmpty ? filters.equipment : null,
  );
});

// Exercise by ID Provider
final exerciseByIdProvider = FutureProvider.family<ExerciseModel?, String>((ref, id) async {
  final workoutService = ref.read(workoutServiceProvider);
  return await workoutService.getExerciseById(id);
});

// Exercise Filters Provider
final exerciseFiltersProvider = StateNotifierProvider<ExerciseFiltersNotifier, ExerciseFilters>((ref) {
  return ExerciseFiltersNotifier();
});

// Exercise Categories Provider (for UI organization)
final exerciseCategoriesProvider = Provider<Map<String, List<ExerciseModel>>>((ref) {
  final exercises = ref.watch(filteredExercisesProvider);

  return exercises.when(
    data: (exerciseList) {
      final categories = <String, List<ExerciseModel>>{};

      for (final exercise in exerciseList) {
        final primaryMuscle = exercise.primaryMuscles.isNotEmpty
            ? exercise.primaryMuscles.first
            : MuscleGroup.fullBody;

        final categoryName = _formatMuscleGroupName(primaryMuscle.name);

        categories[categoryName] = categories[categoryName] ?? [];
        categories[categoryName]!.add(exercise);
      }

      // Sort categories alphabetically and exercises by name
      final sortedCategories = <String, List<ExerciseModel>>{};
      final sortedKeys = categories.keys.toList()..sort();

      for (final key in sortedKeys) {
        categories[key]!.sort((a, b) => a.name.compareTo(b.name));
        sortedCategories[key] = categories[key]!;
      }

      return sortedCategories;
    },
    loading: () => <String, List<ExerciseModel>>{},
    error: (_, __) => <String, List<ExerciseModel>>{},
  );
});

// Muscle Groups Provider (for filter UI)
final availableMuscleGroupsProvider = Provider<List<MuscleGroup>>((ref) {
  return MuscleGroup.values;
});

// Equipment Types Provider (for filter UI)
final availableEquipmentTypesProvider = Provider<List<EquipmentType>>((ref) {
  return EquipmentType.values;
});

// Exercise Filters State
class ExerciseFilters {
  final String? searchQuery;
  final List<MuscleGroup> muscleGroups;
  final ExerciseType? exerciseType;
  final DifficultyLevel? difficulty;
  final List<EquipmentType> equipment;

  const ExerciseFilters({
    this.searchQuery,
    this.muscleGroups = const [],
    this.exerciseType,
    this.difficulty,
    this.equipment = const [],
  });

  ExerciseFilters copyWith({
    String? searchQuery,
    List<MuscleGroup>? muscleGroups,
    ExerciseType? exerciseType,
    DifficultyLevel? difficulty,
    List<EquipmentType>? equipment,
  }) {
    return ExerciseFilters(
      searchQuery: searchQuery ?? this.searchQuery,
      muscleGroups: muscleGroups ?? this.muscleGroups,
      exerciseType: exerciseType ?? this.exerciseType,
      difficulty: difficulty ?? this.difficulty,
      equipment: equipment ?? this.equipment,
    );
  }

  bool get hasActiveFilters {
    return searchQuery?.isNotEmpty == true ||
        muscleGroups.isNotEmpty ||
        exerciseType != null ||
        difficulty != null ||
        equipment.isNotEmpty;
  }

  ExerciseFilters clearAll() {
    return const ExerciseFilters();
  }
}

// Exercise Filters Notifier
class ExerciseFiltersNotifier extends StateNotifier<ExerciseFilters> {
  ExerciseFiltersNotifier() : super(const ExerciseFilters());

  void updateSearchQuery(String? query) {
    state = state.copyWith(searchQuery: query?.trim());
  }

  void toggleMuscleGroup(MuscleGroup muscleGroup) {
    final currentGroups = List<MuscleGroup>.from(state.muscleGroups);

    if (currentGroups.contains(muscleGroup)) {
      currentGroups.remove(muscleGroup);
    } else {
      currentGroups.add(muscleGroup);
    }

    state = state.copyWith(muscleGroups: currentGroups);
  }

  void setMuscleGroups(List<MuscleGroup> muscleGroups) {
    state = state.copyWith(muscleGroups: muscleGroups);
  }

  void setExerciseType(ExerciseType? type) {
    state = state.copyWith(exerciseType: type);
  }

  void setDifficulty(DifficultyLevel? difficulty) {
    state = state.copyWith(difficulty: difficulty);
  }

  void toggleEquipment(EquipmentType equipmentType) {
    final currentEquipment = List<EquipmentType>.from(state.equipment);

    if (currentEquipment.contains(equipmentType)) {
      currentEquipment.remove(equipmentType);
    } else {
      currentEquipment.add(equipmentType);
    }

    state = state.copyWith(equipment: currentEquipment);
  }

  void setEquipment(List<EquipmentType> equipment) {
    state = state.copyWith(equipment: equipment);
  }

  void clearAllFilters() {
    state = const ExerciseFilters();
  }

  void clearSearchQuery() {
    state = state.copyWith(searchQuery: '');
  }

  void clearMuscleGroups() {
    state = state.copyWith(muscleGroups: []);
  }

  void clearExerciseType() {
    state = state.copyWith(exerciseType: null);
  }

  void clearDifficulty() {
    state = state.copyWith(difficulty: null);
  }

  void clearEquipment() {
    state = state.copyWith(equipment: []);
  }
}

// Favorite Exercises Provider (for future implementation)
final favoriteExercisesProvider = StateNotifierProvider<FavoriteExercisesNotifier, Set<String>>((ref) {
  return FavoriteExercisesNotifier();
});

class FavoriteExercisesNotifier extends StateNotifier<Set<String>> {
  FavoriteExercisesNotifier() : super(<String>{});

  void toggleFavorite(String exerciseId) {
    final favorites = Set<String>.from(state);

    if (favorites.contains(exerciseId)) {
      favorites.remove(exerciseId);
    } else {
      favorites.add(exerciseId);
    }

    state = favorites;
  }

  void addFavorite(String exerciseId) {
    state = {...state, exerciseId};
  }

  void removeFavorite(String exerciseId) {
    final favorites = Set<String>.from(state);
    favorites.remove(exerciseId);
    state = favorites;
  }

  void clearAll() {
    state = <String>{};
  }

  bool isFavorite(String exerciseId) {
    return state.contains(exerciseId);
  }
}

// Helper function
String _formatMuscleGroupName(String name) {
  switch (name) {
    case 'fullBody':
      return 'Full Body';
    default:
      return name[0].toUpperCase() + name.substring(1);
  }
}