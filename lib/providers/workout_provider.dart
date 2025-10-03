import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/workout_model.dart';
import '../models/workout_session_model.dart';
import '../models/exercise_model.dart';
import '../models/personal_record_model.dart';
import '../services/workout_service.dart';
import 'exercise_provider.dart';
import 'personal_records_provider.dart';

// Current Workout Session Provider
final currentWorkoutSessionProvider = StateNotifierProvider<CurrentWorkoutSessionNotifier, WorkoutSession?>((ref) {
  final workoutService = ref.read(workoutServiceProvider);
  return CurrentWorkoutSessionNotifier(ref, workoutService);
});

// Workout Templates Provider
final workoutTemplatesProvider = FutureProvider<List<WorkoutTemplate>>((ref) async {
  final workoutService = ref.read(workoutServiceProvider);
  return await workoutService.getWorkoutTemplates();
});

// Filtered Workout Templates Provider
final filteredWorkoutTemplatesProvider = FutureProvider<List<WorkoutTemplate>>((ref) async {
  final workoutService = ref.read(workoutServiceProvider);
  final filters = ref.watch(workoutTemplateFiltersProvider);

  return await workoutService.getWorkoutTemplates(
    searchQuery: filters.searchQuery?.isNotEmpty == true ? filters.searchQuery : null,
    type: filters.workoutType,
    difficulty: filters.difficulty,
    requiredEquipment: filters.requiredEquipment.isNotEmpty ? filters.requiredEquipment : null,
  );
});

// Workout Template by ID Provider
final workoutTemplateByIdProvider = FutureProvider.family<WorkoutTemplate?, String>((ref, id) async {
  final workoutService = ref.read(workoutServiceProvider);
  return await workoutService.getWorkoutTemplateById(id);
});

// User Workout Sessions Provider
final userWorkoutSessionsProvider = FutureProvider<List<WorkoutSession>>((ref) async {
  final workoutService = ref.read(workoutServiceProvider);
  return await workoutService.getUserWorkoutSessions();
});

// Recent Workout Sessions Provider
final recentWorkoutSessionsProvider = FutureProvider<List<WorkoutSession>>((ref) async {
  final workoutService = ref.read(workoutServiceProvider);
  return await workoutService.getUserWorkoutSessions(
    status: WorkoutSessionStatus.completed,
    limit: 10,
  );
});

// Workout Stats Provider
final workoutStatsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final workoutService = ref.read(workoutServiceProvider);
  return await workoutService.getWorkoutStats();
});

// Workout Template Filters Provider
final workoutTemplateFiltersProvider = StateNotifierProvider<WorkoutTemplateFiltersNotifier, WorkoutTemplateFilters>((ref) {
  return WorkoutTemplateFiltersNotifier();
});

// Workout Session Timer Provider
final workoutTimerProvider = StateNotifierProvider<WorkoutTimerNotifier, WorkoutTimerState>((ref) {
  return WorkoutTimerNotifier();
});

// Rest Timer Provider
final restTimerProvider = StateNotifierProvider<RestTimerNotifier, RestTimerState>((ref) {
  return RestTimerNotifier();
});

// Current Workout Session Notifier
class CurrentWorkoutSessionNotifier extends StateNotifier<WorkoutSession?> {
  CurrentWorkoutSessionNotifier(this._ref, this._workoutService) : super(null) {
    _loadCurrentSession();
  }

  final Ref _ref;
  final WorkoutService _workoutService;

  Future<void> _loadCurrentSession() async {
    final session = await _workoutService.getCurrentWorkoutSession();
    state = session;
  }

  Future<WorkoutSession?> startWorkout({
    required String workoutTemplateId,
    required String workoutName,
    required WorkoutType workoutType,
    required List<WorkoutExercise> exercises,
    DateTime? scheduledAt,
  }) async {
    final session = await _workoutService.startWorkoutSession(
      workoutTemplateId: workoutTemplateId,
      workoutName: workoutName,
      workoutType: workoutType,
      exercises: exercises,
      scheduledAt: scheduledAt,
    );

    state = session;
    return session;
  }

  Future<WorkoutSession?> startWorkoutFromTemplate(WorkoutTemplate template) async {
    return await startWorkout(
      workoutTemplateId: template.id,
      workoutName: template.name,
      workoutType: template.type,
      exercises: template.exercises,
    );
  }

  Future<void> updateSession(WorkoutSession updatedSession) async {
    final session = await _workoutService.updateWorkoutSession(updatedSession);
    if (session != null) {
      state = session;
    }
  }

  Future<void> completeSet(int exerciseIndex, int setIndex, {
    int? reps,
    double? weight,
    int? duration,
  }) async {
    if (state == null) return;

    final session = state!;
    final exercises = List<SessionExercise>.from(session.exercises);

    if (exerciseIndex >= exercises.length) return;

    final exercise = exercises[exerciseIndex];
    final sets = List<ExerciseSet>.from(exercise.sets);

    if (setIndex >= sets.length) return;

    final completedSet = sets[setIndex].copyWith(
      reps: reps ?? sets[setIndex].reps,
      weight: weight ?? sets[setIndex].weight,
      duration: duration ?? sets[setIndex].duration,
      isCompleted: true,
      completedAt: DateTime.now(),
    );

    sets[setIndex] = completedSet;

    exercises[exerciseIndex] = exercise.copyWith(sets: sets);

    final updatedSession = session.copyWith(exercises: exercises);
    await updateSession(updatedSession);
  }

  Future<void> completeExercise(int exerciseIndex) async {
    if (state == null) return;

    final session = state!;
    final exercises = List<SessionExercise>.from(session.exercises);

    if (exerciseIndex >= exercises.length) return;

    exercises[exerciseIndex] = exercises[exerciseIndex].copyWith(
      isCompleted: true,
      completedAt: DateTime.now(),
    );

    final updatedSession = session.copyWith(exercises: exercises);
    await updateSession(updatedSession);
  }

  Future<WorkoutSession?> completeWorkout({
    int? rating,
    String? notes,
  }) async {
    if (state == null) return null;

    final completedSession = await _workoutService.completeWorkoutSession(
      state!,
      rating: rating,
      notes: notes,
    );

    // Check for personal records
    if (completedSession != null) {
      final recordsNotifier = _ref.read(personalRecordsProvider.notifier);
      await recordsNotifier.checkForRecords(completedSession);
    }

    state = null; // Clear current session after completion
    return completedSession;
  }

  void clearCurrentSession() {
    state = null;
  }
}

// Workout Template Filters
class WorkoutTemplateFilters {
  final String? searchQuery;
  final WorkoutType? workoutType;
  final DifficultyLevel? difficulty;
  final List<EquipmentType> requiredEquipment;

  const WorkoutTemplateFilters({
    this.searchQuery,
    this.workoutType,
    this.difficulty,
    this.requiredEquipment = const [],
  });

  WorkoutTemplateFilters copyWith({
    String? searchQuery,
    WorkoutType? workoutType,
    DifficultyLevel? difficulty,
    List<EquipmentType>? requiredEquipment,
  }) {
    return WorkoutTemplateFilters(
      searchQuery: searchQuery ?? this.searchQuery,
      workoutType: workoutType ?? this.workoutType,
      difficulty: difficulty ?? this.difficulty,
      requiredEquipment: requiredEquipment ?? this.requiredEquipment,
    );
  }

  bool get hasActiveFilters {
    return searchQuery?.isNotEmpty == true ||
        workoutType != null ||
        difficulty != null ||
        requiredEquipment.isNotEmpty;
  }
}

class WorkoutTemplateFiltersNotifier extends StateNotifier<WorkoutTemplateFilters> {
  WorkoutTemplateFiltersNotifier() : super(const WorkoutTemplateFilters());

  void updateSearchQuery(String? query) {
    state = state.copyWith(searchQuery: query?.trim());
  }

  void setWorkoutType(WorkoutType? type) {
    state = state.copyWith(workoutType: type);
  }

  void setDifficulty(DifficultyLevel? difficulty) {
    state = state.copyWith(difficulty: difficulty);
  }

  void toggleEquipment(EquipmentType equipment) {
    final currentEquipment = List<EquipmentType>.from(state.requiredEquipment);

    if (currentEquipment.contains(equipment)) {
      currentEquipment.remove(equipment);
    } else {
      currentEquipment.add(equipment);
    }

    state = state.copyWith(requiredEquipment: currentEquipment);
  }

  void clearAllFilters() {
    state = const WorkoutTemplateFilters();
  }
}

// Workout Timer State
class WorkoutTimerState {
  final Duration elapsed;
  final bool isRunning;
  final DateTime? startTime;

  const WorkoutTimerState({
    this.elapsed = Duration.zero,
    this.isRunning = false,
    this.startTime,
  });

  WorkoutTimerState copyWith({
    Duration? elapsed,
    bool? isRunning,
    DateTime? startTime,
  }) {
    return WorkoutTimerState(
      elapsed: elapsed ?? this.elapsed,
      isRunning: isRunning ?? this.isRunning,
      startTime: startTime ?? this.startTime,
    );
  }
}

class WorkoutTimerNotifier extends StateNotifier<WorkoutTimerState> {
  WorkoutTimerNotifier() : super(const WorkoutTimerState());

  void start() {
    if (!state.isRunning) {
      state = WorkoutTimerState(
        elapsed: state.elapsed,
        isRunning: true,
        startTime: DateTime.now().subtract(state.elapsed),
      );
      _tick();
    }
  }

  void pause() {
    state = state.copyWith(isRunning: false);
  }

  void reset() {
    state = const WorkoutTimerState();
  }

  void _tick() {
    if (state.isRunning) {
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted && state.isRunning) {
          final now = DateTime.now();
          final elapsed = now.difference(state.startTime!);
          state = state.copyWith(elapsed: elapsed);
          _tick();
        }
      });
    }
  }
}

// Rest Timer State
class RestTimerState {
  final Duration remaining;
  final Duration total;
  final bool isRunning;
  final bool isCompleted;

  const RestTimerState({
    this.remaining = Duration.zero,
    this.total = Duration.zero,
    this.isRunning = false,
    this.isCompleted = false,
  });

  RestTimerState copyWith({
    Duration? remaining,
    Duration? total,
    bool? isRunning,
    bool? isCompleted,
  }) {
    return RestTimerState(
      remaining: remaining ?? this.remaining,
      total: total ?? this.total,
      isRunning: isRunning ?? this.isRunning,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  double get progress {
    if (total.inSeconds == 0) return 0.0;
    return 1.0 - (remaining.inSeconds / total.inSeconds);
  }
}

class RestTimerNotifier extends StateNotifier<RestTimerState> {
  RestTimerNotifier() : super(const RestTimerState());

  void start(Duration duration) {
    state = RestTimerState(
      remaining: duration,
      total: duration,
      isRunning: true,
      isCompleted: false,
    );
    _tick();
  }

  void pause() {
    state = state.copyWith(isRunning: false);
  }

  void resume() {
    if (!state.isCompleted) {
      state = state.copyWith(isRunning: true);
      _tick();
    }
  }

  void stop() {
    state = const RestTimerState();
  }

  void skip() {
    state = state.copyWith(
      remaining: Duration.zero,
      isRunning: false,
      isCompleted: true,
    );
  }

  void _tick() {
    if (state.isRunning && state.remaining.inSeconds > 0) {
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted && state.isRunning) {
          final newRemaining = state.remaining - const Duration(seconds: 1);

          if (newRemaining.inSeconds <= 0) {
            state = state.copyWith(
              remaining: Duration.zero,
              isRunning: false,
              isCompleted: true,
            );
          } else {
            state = state.copyWith(remaining: newRemaining);
            _tick();
          }
        }
      });
    }
  }
}