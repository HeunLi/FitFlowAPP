import 'dart:convert';
import 'workout_model.dart';

enum WorkoutSessionStatus { planned, inProgress, completed, skipped }

class ExerciseSet {
  final int setNumber;
  final int? reps;
  final double? weight; // in kg
  final int? duration; // in seconds
  final int? restTime; // in seconds
  final bool isCompleted;
  final DateTime? completedAt;
  final String? notes;
  final bool isPersonalRecord; // True if this set achieved a PR

  const ExerciseSet({
    required this.setNumber,
    this.reps,
    this.weight,
    this.duration,
    this.restTime,
    this.isCompleted = false,
    this.completedAt,
    this.notes,
    this.isPersonalRecord = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'setNumber': setNumber,
      'reps': reps,
      'weight': weight,
      'duration': duration,
      'restTime': restTime,
      'isCompleted': isCompleted,
      'completedAt': completedAt?.millisecondsSinceEpoch,
      'notes': notes,
      'isPersonalRecord': isPersonalRecord,
    };
  }

  factory ExerciseSet.fromMap(Map<String, dynamic> map) {
    return ExerciseSet(
      setNumber: map['setNumber'] ?? 0,
      reps: map['reps']?.toInt(),
      weight: map['weight']?.toDouble(),
      duration: map['duration']?.toInt(),
      restTime: map['restTime']?.toInt(),
      isCompleted: map['isCompleted'] ?? false,
      completedAt: map['completedAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['completedAt'])
          : null,
      notes: map['notes'],
      isPersonalRecord: map['isPersonalRecord'] ?? false,
    );
  }

  ExerciseSet copyWith({
    int? setNumber,
    int? reps,
    double? weight,
    int? duration,
    int? restTime,
    bool? isCompleted,
    DateTime? completedAt,
    String? notes,
    bool? isPersonalRecord,
  }) {
    return ExerciseSet(
      setNumber: setNumber ?? this.setNumber,
      reps: reps ?? this.reps,
      weight: weight ?? this.weight,
      duration: duration ?? this.duration,
      restTime: restTime ?? this.restTime,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt ?? this.completedAt,
      notes: notes ?? this.notes,
      isPersonalRecord: isPersonalRecord ?? this.isPersonalRecord,
    );
  }

  String toJson() => json.encode(toMap());

  factory ExerciseSet.fromJson(String source) =>
      ExerciseSet.fromMap(json.decode(source));

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ExerciseSet && other.setNumber == setNumber;
  }

  @override
  int get hashCode => setNumber.hashCode;
}

class SessionExercise {
  final String exerciseId;
  final List<ExerciseSet> sets;
  final int order;
  final bool isCompleted;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final String? notes;

  const SessionExercise({
    required this.exerciseId,
    required this.sets,
    required this.order,
    this.isCompleted = false,
    this.startedAt,
    this.completedAt,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'exerciseId': exerciseId,
      'sets': sets.map((s) => s.toMap()).toList(),
      'order': order,
      'isCompleted': isCompleted,
      'startedAt': startedAt?.millisecondsSinceEpoch,
      'completedAt': completedAt?.millisecondsSinceEpoch,
      'notes': notes,
    };
  }

  factory SessionExercise.fromMap(Map<String, dynamic> map) {
    return SessionExercise(
      exerciseId: map['exerciseId'] ?? '',
      sets: (map['sets'] as List<dynamic>?)
              ?.map((s) => ExerciseSet.fromMap(s))
              .toList() ??
          [],
      order: map['order'] ?? 0,
      isCompleted: map['isCompleted'] ?? false,
      startedAt: map['startedAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['startedAt'])
          : null,
      completedAt: map['completedAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['completedAt'])
          : null,
      notes: map['notes'],
    );
  }

  SessionExercise copyWith({
    String? exerciseId,
    List<ExerciseSet>? sets,
    int? order,
    bool? isCompleted,
    DateTime? startedAt,
    DateTime? completedAt,
    String? notes,
  }) {
    return SessionExercise(
      exerciseId: exerciseId ?? this.exerciseId,
      sets: sets ?? this.sets,
      order: order ?? this.order,
      isCompleted: isCompleted ?? this.isCompleted,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      notes: notes ?? this.notes,
    );
  }

  int get completedSetsCount {
    return sets.where((set) => set.isCompleted).length;
  }

  int get totalVolume {
    return sets
        .where((set) => set.isCompleted && set.reps != null && set.weight != null)
        .fold(0, (total, set) => total + (set.reps! * set.weight!.toInt()));
  }

  String toJson() => json.encode(toMap());

  factory SessionExercise.fromJson(String source) =>
      SessionExercise.fromMap(json.decode(source));

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SessionExercise &&
        other.exerciseId == exerciseId &&
        other.order == order;
  }

  @override
  int get hashCode => exerciseId.hashCode ^ order.hashCode;
}

class WorkoutSession {
  final String id;
  final String userId;
  final String? workoutTemplateId;
  final String workoutName;
  final WorkoutType workoutType;
  final List<SessionExercise> exercises;
  final WorkoutSessionStatus status;
  final DateTime scheduledAt;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final int? actualDuration; // in minutes
  final double? totalWeight; // total weight lifted in kg
  final int? totalReps;
  final int? totalSets;
  final double? caloriesBurned;
  final String? notes;
  final int? rating; // 1-5 stars
  final DateTime createdAt;
  final DateTime updatedAt;

  const WorkoutSession({
    required this.id,
    required this.userId,
    this.workoutTemplateId,
    required this.workoutName,
    required this.workoutType,
    required this.exercises,
    required this.status,
    required this.scheduledAt,
    this.startedAt,
    this.completedAt,
    this.actualDuration,
    this.totalWeight,
    this.totalReps,
    this.totalSets,
    this.caloriesBurned,
    this.notes,
    this.rating,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'workoutTemplateId': workoutTemplateId,
      'workoutName': workoutName,
      'workoutType': workoutType.name,
      'exercises': exercises.map((e) => e.toMap()).toList(),
      'status': status.name,
      'scheduledAt': scheduledAt.millisecondsSinceEpoch,
      'startedAt': startedAt?.millisecondsSinceEpoch,
      'completedAt': completedAt?.millisecondsSinceEpoch,
      'actualDuration': actualDuration,
      'totalWeight': totalWeight,
      'totalReps': totalReps,
      'totalSets': totalSets,
      'caloriesBurned': caloriesBurned,
      'notes': notes,
      'rating': rating,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
    };
  }

  factory WorkoutSession.fromMap(Map<String, dynamic> map) {
    return WorkoutSession(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      workoutTemplateId: map['workoutTemplateId'],
      workoutName: map['workoutName'] ?? '',
      workoutType: WorkoutType.values.firstWhere(
        (t) => t.name == map['workoutType'],
        orElse: () => WorkoutType.mixed,
      ),
      exercises: (map['exercises'] as List<dynamic>?)
              ?.map((e) => SessionExercise.fromMap(e))
              .toList() ??
          [],
      status: WorkoutSessionStatus.values.firstWhere(
        (s) => s.name == map['status'],
        orElse: () => WorkoutSessionStatus.planned,
      ),
      scheduledAt: DateTime.fromMillisecondsSinceEpoch(map['scheduledAt'] ?? 0),
      startedAt: map['startedAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['startedAt'])
          : null,
      completedAt: map['completedAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['completedAt'])
          : null,
      actualDuration: map['actualDuration']?.toInt(),
      totalWeight: map['totalWeight']?.toDouble(),
      totalReps: map['totalReps']?.toInt(),
      totalSets: map['totalSets']?.toInt(),
      caloriesBurned: map['caloriesBurned']?.toDouble(),
      notes: map['notes'],
      rating: map['rating']?.toInt(),
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updatedAt'] ?? 0),
    );
  }

  WorkoutSession copyWith({
    String? id,
    String? userId,
    String? workoutTemplateId,
    String? workoutName,
    WorkoutType? workoutType,
    List<SessionExercise>? exercises,
    WorkoutSessionStatus? status,
    DateTime? scheduledAt,
    DateTime? startedAt,
    DateTime? completedAt,
    int? actualDuration,
    double? totalWeight,
    int? totalReps,
    int? totalSets,
    double? caloriesBurned,
    String? notes,
    int? rating,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return WorkoutSession(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      workoutTemplateId: workoutTemplateId ?? this.workoutTemplateId,
      workoutName: workoutName ?? this.workoutName,
      workoutType: workoutType ?? this.workoutType,
      exercises: exercises ?? this.exercises,
      status: status ?? this.status,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      actualDuration: actualDuration ?? this.actualDuration,
      totalWeight: totalWeight ?? this.totalWeight,
      totalReps: totalReps ?? this.totalReps,
      totalSets: totalSets ?? this.totalSets,
      caloriesBurned: caloriesBurned ?? this.caloriesBurned,
      notes: notes ?? this.notes,
      rating: rating ?? this.rating,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  int get completedExercisesCount {
    return exercises.where((exercise) => exercise.isCompleted).length;
  }

  double get completionPercentage {
    if (exercises.isEmpty) return 0.0;
    return (completedExercisesCount / exercises.length) * 100;
  }

  int get calculatedTotalReps {
    return exercises.fold(0, (total, exercise) {
      return total + exercise.sets.where((set) => set.isCompleted && set.reps != null).fold(0, (setTotal, set) => setTotal + set.reps!);
    });
  }

  double get calculatedTotalWeight {
    return exercises.fold(0.0, (total, exercise) {
      return total + exercise.sets.where((set) => set.isCompleted && set.weight != null).fold(0.0, (setTotal, set) => setTotal + set.weight!);
    });
  }

  int get calculatedTotalSets {
    return exercises.fold(0, (total, exercise) => total + exercise.sets.where((set) => set.isCompleted).length);
  }

  String toJson() => json.encode(toMap());

  factory WorkoutSession.fromJson(String source) =>
      WorkoutSession.fromMap(json.decode(source));

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WorkoutSession && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'WorkoutSession(id: $id, workoutName: $workoutName, status: $status)';
  }
}