import '../models/exercise_model.dart';
import '../models/workout_model.dart';
import '../models/workout_session_model.dart';
import '../models/progress_model.dart';
import 'local_storage_service.dart';
import 'auth_service.dart';

class WorkoutService {
  static final WorkoutService _instance = WorkoutService._internal();
  factory WorkoutService() => _instance;
  WorkoutService._internal();

  final LocalStorageService _localStorage = LocalStorageService();
  final AuthService _authService = AuthService();

  // Exercise methods
  Future<List<ExerciseModel>> getExercises({
    String? searchQuery,
    List<MuscleGroup>? muscleGroups,
    ExerciseType? type,
    DifficultyLevel? difficulty,
    List<EquipmentType>? equipment,
  }) async {
    final exercises = await _localStorage.loadExercises();

    return exercises.where((exercise) {
      // Search query filter
      if (searchQuery != null && searchQuery.isNotEmpty) {
        final query = searchQuery.toLowerCase();
        if (!exercise.name.toLowerCase().contains(query) &&
            !exercise.description.toLowerCase().contains(query)) {
          return false;
        }
      }

      // Muscle groups filter
      if (muscleGroups != null && muscleGroups.isNotEmpty) {
        final exerciseMuscles = [...exercise.primaryMuscles, ...exercise.secondaryMuscles];
        if (!muscleGroups.any((muscle) => exerciseMuscles.contains(muscle))) {
          return false;
        }
      }

      // Exercise type filter
      if (type != null && exercise.type != type) {
        return false;
      }

      // Difficulty filter
      if (difficulty != null && exercise.difficulty != difficulty) {
        return false;
      }

      // Equipment filter
      if (equipment != null && equipment.isNotEmpty) {
        if (!equipment.any((eq) => exercise.equipment.contains(eq))) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  Future<ExerciseModel?> getExerciseById(String id) async {
    return await _localStorage.getExerciseById(id);
  }

  Future<List<ExerciseModel>> getExercisesByIds(List<String> ids) async {
    final exercises = <ExerciseModel>[];
    for (final id in ids) {
      final exercise = await getExerciseById(id);
      if (exercise != null) {
        exercises.add(exercise);
      }
    }
    return exercises;
  }

  // Workout Template methods
  Future<List<WorkoutTemplate>> getWorkoutTemplates({
    String? searchQuery,
    WorkoutType? type,
    DifficultyLevel? difficulty,
    List<EquipmentType>? requiredEquipment,
  }) async {
    final templates = await _localStorage.loadWorkoutTemplates();

    return templates.where((template) {
      // Search query filter
      if (searchQuery != null && searchQuery.isNotEmpty) {
        final query = searchQuery.toLowerCase();
        if (!template.name.toLowerCase().contains(query) &&
            !template.description.toLowerCase().contains(query)) {
          return false;
        }
      }

      // Workout type filter
      if (type != null && template.type != type) {
        return false;
      }

      // Difficulty filter
      if (difficulty != null && template.difficulty != difficulty) {
        return false;
      }

      // Equipment filter
      if (requiredEquipment != null && requiredEquipment.isNotEmpty) {
        // Check if user has the required equipment
        if (!requiredEquipment.every((eq) => template.requiredEquipment.contains(eq))) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  Future<WorkoutTemplate?> getWorkoutTemplateById(String id) async {
    return await _localStorage.getWorkoutTemplateById(id);
  }

  // Workout Session methods
  Future<WorkoutSession> startWorkoutSession({
    required String workoutTemplateId,
    required String workoutName,
    required WorkoutType workoutType,
    required List<WorkoutExercise> exercises,
    DateTime? scheduledAt,
  }) async {
    final userId = _authService.currentUserId;
    final now = DateTime.now();

    final sessionExercises = exercises.map((workoutExercise) {
      final sets = List.generate(
        workoutExercise.sets ?? 1,
        (index) => ExerciseSet(
          setNumber: index + 1,
          reps: workoutExercise.reps,
          weight: workoutExercise.weight,
          duration: workoutExercise.duration,
          restTime: workoutExercise.restTime,
        ),
      );

      return SessionExercise(
        exerciseId: workoutExercise.exerciseId,
        sets: sets,
        order: workoutExercise.order,
      );
    }).toList();

    final session = WorkoutSession(
      id: _generateSessionId(),
      userId: userId,
      workoutTemplateId: workoutTemplateId,
      workoutName: workoutName,
      workoutType: workoutType,
      exercises: sessionExercises,
      status: WorkoutSessionStatus.inProgress,
      scheduledAt: scheduledAt ?? now,
      startedAt: now,
      createdAt: now,
      updatedAt: now,
    );

    await _localStorage.saveWorkoutSession(session);
    return session;
  }

  Future<WorkoutSession?> updateWorkoutSession(WorkoutSession session) async {
    final updatedSession = session.copyWith(updatedAt: DateTime.now());
    await _localStorage.saveWorkoutSession(updatedSession);
    return updatedSession;
  }

  Future<WorkoutSession?> completeWorkoutSession(
    WorkoutSession session, {
    int? rating,
    String? notes,
  }) async {
    final now = DateTime.now();
    final completedSession = session.copyWith(
      status: WorkoutSessionStatus.completed,
      completedAt: now,
      actualDuration: session.startedAt != null
          ? now.difference(session.startedAt!).inMinutes
          : null,
      totalWeight: session.calculatedTotalWeight,
      totalReps: session.calculatedTotalReps,
      totalSets: session.calculatedTotalSets,
      rating: rating,
      notes: notes,
      updatedAt: now,
    );

    await _localStorage.saveWorkoutSession(completedSession);

    return completedSession;
  }

  Future<List<WorkoutSession>> getUserWorkoutSessions({
    WorkoutSessionStatus? status,
    DateTime? startDate,
    DateTime? endDate,
    int? limit,
  }) async {
    final userId = _authService.currentUserId;
    final sessions = await _localStorage.getUserWorkoutSessions(userId);

    var filteredSessions = sessions.where((session) {
      // Status filter
      if (status != null && session.status != status) {
        return false;
      }

      // Date range filter
      if (startDate != null && session.scheduledAt.isBefore(startDate)) {
        return false;
      }

      if (endDate != null && session.scheduledAt.isAfter(endDate)) {
        return false;
      }

      return true;
    }).toList();

    // Sort by scheduled date (most recent first)
    filteredSessions.sort((a, b) => b.scheduledAt.compareTo(a.scheduledAt));

    // Apply limit if specified
    if (limit != null && filteredSessions.length > limit) {
      filteredSessions = filteredSessions.take(limit).toList();
    }

    return filteredSessions;
  }

  Future<WorkoutSession?> getCurrentWorkoutSession() async {
    final sessions = await getUserWorkoutSessions(
      status: WorkoutSessionStatus.inProgress,
      limit: 1,
    );
    return sessions.isNotEmpty ? sessions.first : null;
  }

  // Statistics methods
  Future<Map<String, dynamic>> getWorkoutStats({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final sessions = await getUserWorkoutSessions(
      status: WorkoutSessionStatus.completed,
      startDate: startDate,
      endDate: endDate,
    );

    if (sessions.isEmpty) {
      return {
        'totalWorkouts': 0,
        'totalDuration': 0,
        'totalWeight': 0.0,
        'totalReps': 0,
        'totalSets': 0,
        'averageRating': 0.0,
        'workoutsByType': <String, int>{},
        'workoutStreak': 0,
      };
    }

    final totalDuration = sessions
        .where((s) => s.actualDuration != null)
        .fold(0, (sum, s) => sum + s.actualDuration!);

    final totalWeight = sessions
        .where((s) => s.totalWeight != null)
        .fold(0.0, (sum, s) => sum + s.totalWeight!);

    final totalReps = sessions
        .where((s) => s.totalReps != null)
        .fold(0, (sum, s) => sum + s.totalReps!);

    final totalSets = sessions
        .where((s) => s.totalSets != null)
        .fold(0, (sum, s) => sum + s.totalSets!);

    final ratingsSum = sessions
        .where((s) => s.rating != null)
        .fold(0, (sum, s) => sum + s.rating!);

    final averageRating = sessions.where((s) => s.rating != null).isNotEmpty
        ? ratingsSum / sessions.where((s) => s.rating != null).length
        : 0.0;

    final workoutsByType = <String, int>{};
    for (final session in sessions) {
      final type = session.workoutType.name;
      workoutsByType[type] = (workoutsByType[type] ?? 0) + 1;
    }

    return {
      'totalWorkouts': sessions.length,
      'totalDuration': totalDuration,
      'totalWeight': totalWeight,
      'totalReps': totalReps,
      'totalSets': totalSets,
      'averageRating': averageRating,
      'workoutsByType': workoutsByType,
      'workoutStreak': await _calculateWorkoutStreak(),
    };
  }

  Future<int> _calculateWorkoutStreak() async {
    final sessions = await getUserWorkoutSessions(
      status: WorkoutSessionStatus.completed,
    );

    if (sessions.isEmpty) return 0;

    sessions.sort((a, b) => b.completedAt!.compareTo(a.completedAt!));

    int streak = 0;
    DateTime? lastWorkoutDate;

    for (final session in sessions) {
      if (session.completedAt == null) continue;

      final workoutDate = DateTime(
        session.completedAt!.year,
        session.completedAt!.month,
        session.completedAt!.day,
      );

      if (lastWorkoutDate == null) {
        // First workout
        final today = DateTime.now();
        final todayDate = DateTime(today.year, today.month, today.day);

        if (workoutDate.difference(todayDate).inDays.abs() <= 1) {
          streak = 1;
          lastWorkoutDate = workoutDate;
        } else {
          break;
        }
      } else {
        final daysDifference = lastWorkoutDate.difference(workoutDate).inDays;

        if (daysDifference == 1) {
          // Consecutive day
          streak++;
          lastWorkoutDate = workoutDate;
        } else if (daysDifference == 0) {
          // Same day, don't increment but continue
          continue;
        } else {
          // Gap in streak
          break;
        }
      }
    }

    return streak;
  }

  // Helper methods
  String _generateSessionId() {
    return 'session_${DateTime.now().millisecondsSinceEpoch}_${_generateRandomString(6)}';
  }

  String _generateRandomString(int length) {
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final random = DateTime.now().millisecondsSinceEpoch;
    return List.generate(length, (index) => chars[random % chars.length]).join();
  }
}