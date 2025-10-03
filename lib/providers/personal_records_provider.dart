import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/personal_record_model.dart';
import '../models/workout_session_model.dart';
import '../services/local_storage_service.dart';

// Provider for all personal records
final personalRecordsProvider =
    StateNotifierProvider<PersonalRecordsNotifier, AsyncValue<List<PersonalRecord>>>(
  (ref) => PersonalRecordsNotifier(),
);

// Provider to get records for a specific exercise
final exerciseRecordsProvider = Provider.family<ExerciseRecords?, String>(
  (ref, exerciseId) {
    final recordsAsync = ref.watch(personalRecordsProvider);

    return recordsAsync.when(
      data: (records) {
        final exerciseRecords = records.where((r) => r.exerciseId == exerciseId).toList();

        if (exerciseRecords.isEmpty) return null;

        return ExerciseRecords(
          exerciseId: exerciseId,
          maxWeight: exerciseRecords
              .where((r) => r.type == RecordType.maxWeight)
              .fold<PersonalRecord?>(null, (prev, curr) =>
                prev == null || curr.value > prev.value ? curr : prev),
          maxReps: exerciseRecords
              .where((r) => r.type == RecordType.maxReps)
              .fold<PersonalRecord?>(null, (prev, curr) =>
                prev == null || curr.value > prev.value ? curr : prev),
          maxVolume: exerciseRecords
              .where((r) => r.type == RecordType.maxVolume)
              .fold<PersonalRecord?>(null, (prev, curr) =>
                prev == null || curr.value > prev.value ? curr : prev),
          longestTime: exerciseRecords
              .where((r) => r.type == RecordType.longestTime)
              .fold<PersonalRecord?>(null, (prev, curr) =>
                prev == null || curr.value > prev.value ? curr : prev),
          fastestTime: exerciseRecords
              .where((r) => r.type == RecordType.fastestTime)
              .fold<PersonalRecord?>(null, (prev, curr) =>
                prev == null || curr.value < prev.value ? curr : prev),
        );
      },
      loading: () => null,
      error: (_, __) => null,
    );
  },
);

// Provider to get all exercises with PRs
final exercisesWithRecordsProvider = Provider<List<String>>((ref) {
  final recordsAsync = ref.watch(personalRecordsProvider);

  return recordsAsync.when(
    data: (records) {
      return records.map((r) => r.exerciseId).toSet().toList();
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

class PersonalRecordsNotifier extends StateNotifier<AsyncValue<List<PersonalRecord>>> {
  PersonalRecordsNotifier() : super(const AsyncValue.loading()) {
    _loadRecords();
  }

  final _storageService = LocalStorageService();

  Future<void> _loadRecords() async {
    try {
      final records = await _storageService.loadPersonalRecords();
      state = AsyncValue.data(records);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  /// Check a completed workout session for personal records
  Future<List<PersonalRecord>> checkForRecords(WorkoutSession session) async {
    if (session.status != WorkoutSessionStatus.completed) {
      return [];
    }

    final newRecords = <PersonalRecord>[];
    final currentRecordsData = state.value ?? [];

    for (final exercise in session.exercises) {
      if (!exercise.isCompleted) continue;

      final exerciseId = exercise.exerciseId;
      final completedSets = exercise.sets.where((s) => s.isCompleted).toList();

      // Check max weight
      final maxWeightSet = completedSets
          .where((s) => s.weight != null)
          .fold<ExerciseSet?>(null, (prev, curr) =>
              prev == null || (curr.weight! > prev.weight!) ? curr : prev);

      if (maxWeightSet != null) {
        final currentMax = currentRecordsData
            .where((r) => r.exerciseId == exerciseId && r.type == RecordType.maxWeight)
            .fold<double?>(null, (prev, curr) =>
                prev == null || curr.value > prev ? curr.value : prev);

        if (currentMax == null || maxWeightSet.weight! > currentMax) {
          newRecords.add(PersonalRecord(
            id: '${DateTime.now().millisecondsSinceEpoch}_${exerciseId}_weight',
            exerciseId: exerciseId,
            type: RecordType.maxWeight,
            value: maxWeightSet.weight!,
            achievedDate: maxWeightSet.completedAt ?? DateTime.now(),
            workoutSessionId: session.id,
            userId: session.userId,
          ));
        }
      }

      // Check max reps
      final maxRepsSet = completedSets
          .where((s) => s.reps != null)
          .fold<ExerciseSet?>(null, (prev, curr) =>
              prev == null || (curr.reps! > prev.reps!) ? curr : prev);

      if (maxRepsSet != null) {
        final currentMax = currentRecordsData
            .where((r) => r.exerciseId == exerciseId && r.type == RecordType.maxReps)
            .fold<double?>(null, (prev, curr) =>
                prev == null || curr.value > prev ? curr.value : prev);

        if (currentMax == null || maxRepsSet.reps! > currentMax) {
          newRecords.add(PersonalRecord(
            id: '${DateTime.now().millisecondsSinceEpoch}_${exerciseId}_reps',
            exerciseId: exerciseId,
            type: RecordType.maxReps,
            value: maxRepsSet.reps!.toDouble(),
            achievedDate: maxRepsSet.completedAt ?? DateTime.now(),
            workoutSessionId: session.id,
            userId: session.userId,
          ));
        }
      }

      // Check max volume (weight × reps)
      final maxVolumeSet = completedSets
          .where((s) => s.weight != null && s.reps != null)
          .fold<ExerciseSet?>(null, (prev, curr) {
            final currVolume = curr.weight! * curr.reps!;
            final prevVolume = prev != null ? prev.weight! * prev.reps! : 0;
            return currVolume > prevVolume ? curr : prev;
          });

      if (maxVolumeSet != null) {
        final volume = maxVolumeSet.weight! * maxVolumeSet.reps!;
        final currentMax = currentRecordsData
            .where((r) => r.exerciseId == exerciseId && r.type == RecordType.maxVolume)
            .fold<double?>(null, (prev, curr) =>
                prev == null || curr.value > prev ? curr.value : prev);

        if (currentMax == null || volume > currentMax) {
          newRecords.add(PersonalRecord(
            id: '${DateTime.now().millisecondsSinceEpoch}_${exerciseId}_volume',
            exerciseId: exerciseId,
            type: RecordType.maxVolume,
            value: volume,
            achievedDate: maxVolumeSet.completedAt ?? DateTime.now(),
            workoutSessionId: session.id,
            userId: session.userId,
          ));
        }
      }

      // Check longest time (for time-based exercises)
      final longestTimeSet = completedSets
          .where((s) => s.duration != null)
          .fold<ExerciseSet?>(null, (prev, curr) =>
              prev == null || (curr.duration! > prev.duration!) ? curr : prev);

      if (longestTimeSet != null) {
        final currentMax = currentRecordsData
            .where((r) => r.exerciseId == exerciseId && r.type == RecordType.longestTime)
            .fold<double?>(null, (prev, curr) =>
                prev == null || curr.value > prev ? curr.value : prev);

        if (currentMax == null || longestTimeSet.duration! > currentMax) {
          newRecords.add(PersonalRecord(
            id: '${DateTime.now().millisecondsSinceEpoch}_${exerciseId}_time',
            exerciseId: exerciseId,
            type: RecordType.longestTime,
            value: longestTimeSet.duration!.toDouble(),
            achievedDate: longestTimeSet.completedAt ?? DateTime.now(),
            workoutSessionId: session.id,
            userId: session.userId,
          ));
        }
      }
    }

    // Save new records
    if (newRecords.isNotEmpty) {
      for (final record in newRecords) {
        await _storageService.savePersonalRecord(record);
      }
      await _loadRecords();
    }

    return newRecords;
  }

  /// Manually add a personal record
  Future<void> addRecord(PersonalRecord record) async {
    await _storageService.savePersonalRecord(record);
    await _loadRecords();
  }

  /// Delete a personal record
  Future<void> deleteRecord(String recordId) async {
    await _storageService.deletePersonalRecord(recordId);
    await _loadRecords();
  }

  /// Reload records from storage
  Future<void> refresh() async {
    await _loadRecords();
  }
}
