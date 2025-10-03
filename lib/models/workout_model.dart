import 'dart:convert';
import 'exercise_model.dart';

enum WorkoutType { strength, cardio, hiit, yoga, flexibility, mixed }

class WorkoutExercise {
  final String exerciseId;
  final int? sets;
  final int? reps;
  final double? weight; // in kg
  final int? duration; // in seconds
  final int? restTime; // in seconds
  final String? notes;
  final int order;

  const WorkoutExercise({
    required this.exerciseId,
    this.sets,
    this.reps,
    this.weight,
    this.duration,
    this.restTime,
    this.notes,
    required this.order,
  });

  Map<String, dynamic> toMap() {
    return {
      'exerciseId': exerciseId,
      'sets': sets,
      'reps': reps,
      'weight': weight,
      'duration': duration,
      'restTime': restTime,
      'notes': notes,
      'order': order,
    };
  }

  factory WorkoutExercise.fromMap(Map<String, dynamic> map) {
    return WorkoutExercise(
      exerciseId: map['exerciseId'] ?? '',
      sets: map['sets']?.toInt(),
      reps: map['reps']?.toInt(),
      weight: map['weight']?.toDouble(),
      duration: map['duration']?.toInt(),
      restTime: map['restTime']?.toInt(),
      notes: map['notes'],
      order: map['order'] ?? 0,
    );
  }

  WorkoutExercise copyWith({
    String? exerciseId,
    int? sets,
    int? reps,
    double? weight,
    int? duration,
    int? restTime,
    String? notes,
    int? order,
  }) {
    return WorkoutExercise(
      exerciseId: exerciseId ?? this.exerciseId,
      sets: sets ?? this.sets,
      reps: reps ?? this.reps,
      weight: weight ?? this.weight,
      duration: duration ?? this.duration,
      restTime: restTime ?? this.restTime,
      notes: notes ?? this.notes,
      order: order ?? this.order,
    );
  }

  String toJson() => json.encode(toMap());

  factory WorkoutExercise.fromJson(String source) =>
      WorkoutExercise.fromMap(json.decode(source));

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WorkoutExercise &&
        other.exerciseId == exerciseId &&
        other.order == order;
  }

  @override
  int get hashCode => exerciseId.hashCode ^ order.hashCode;
}

class WorkoutTemplate {
  final String id;
  final String name;
  final String description;
  final WorkoutType type;
  final List<WorkoutExercise> exercises;
  final DifficultyLevel difficulty;
  final int estimatedDuration; // in minutes
  final List<MuscleGroup> targetMuscles;
  final List<EquipmentType> requiredEquipment;
  final String? imageUrl;
  final bool isCustom;
  final String? userId; // null for default workouts
  final DateTime createdAt;
  final DateTime updatedAt;
  final int usageCount;

  const WorkoutTemplate({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    required this.exercises,
    required this.difficulty,
    required this.estimatedDuration,
    required this.targetMuscles,
    this.requiredEquipment = const [],
    this.imageUrl,
    this.isCustom = false,
    this.userId,
    required this.createdAt,
    required this.updatedAt,
    this.usageCount = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'type': type.name,
      'exercises': exercises.map((e) => e.toMap()).toList(),
      'difficulty': difficulty.name,
      'estimatedDuration': estimatedDuration,
      'targetMuscles': targetMuscles.map((m) => m.name).toList(),
      'requiredEquipment': requiredEquipment.map((e) => e.name).toList(),
      'imageUrl': imageUrl,
      'isCustom': isCustom,
      'userId': userId,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
      'usageCount': usageCount,
    };
  }

  factory WorkoutTemplate.fromMap(Map<String, dynamic> map) {
    return WorkoutTemplate(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      type: WorkoutType.values.firstWhere(
        (t) => t.name == map['type'],
        orElse: () => WorkoutType.mixed,
      ),
      exercises: (map['exercises'] as List<dynamic>?)
              ?.map((e) => WorkoutExercise.fromMap(e))
              .toList() ??
          [],
      difficulty: DifficultyLevel.values.firstWhere(
        (d) => d.name == map['difficulty'],
        orElse: () => DifficultyLevel.beginner,
      ),
      estimatedDuration: map['estimatedDuration'] ?? 0,
      targetMuscles: (map['targetMuscles'] as List<dynamic>?)
              ?.map((muscleName) => MuscleGroup.values.firstWhere(
                    (muscle) => muscle.name == muscleName,
                    orElse: () => MuscleGroup.fullBody,
                  ))
              .toList() ??
          [],
      requiredEquipment: (map['requiredEquipment'] as List<dynamic>?)
              ?.map((equipName) => EquipmentType.values.firstWhere(
                    (equip) => equip.name == equipName,
                    orElse: () => EquipmentType.none,
                  ))
              .toList() ??
          [],
      imageUrl: map['imageUrl'],
      isCustom: map['isCustom'] ?? false,
      userId: map['userId'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updatedAt'] ?? 0),
      usageCount: map['usageCount'] ?? 0,
    );
  }

  WorkoutTemplate copyWith({
    String? id,
    String? name,
    String? description,
    WorkoutType? type,
    List<WorkoutExercise>? exercises,
    DifficultyLevel? difficulty,
    int? estimatedDuration,
    List<MuscleGroup>? targetMuscles,
    List<EquipmentType>? requiredEquipment,
    String? imageUrl,
    bool? isCustom,
    String? userId,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? usageCount,
  }) {
    return WorkoutTemplate(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      type: type ?? this.type,
      exercises: exercises ?? this.exercises,
      difficulty: difficulty ?? this.difficulty,
      estimatedDuration: estimatedDuration ?? this.estimatedDuration,
      targetMuscles: targetMuscles ?? this.targetMuscles,
      requiredEquipment: requiredEquipment ?? this.requiredEquipment,
      imageUrl: imageUrl ?? this.imageUrl,
      isCustom: isCustom ?? this.isCustom,
      userId: userId ?? this.userId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      usageCount: usageCount ?? this.usageCount,
    );
  }

  String get equipmentString {
    if (requiredEquipment.isEmpty ||
        requiredEquipment.first == EquipmentType.none) {
      return 'No equipment needed';
    }
    return requiredEquipment.map((e) => _formatEquipmentName(e.name)).join(', ');
  }

  String get targetMusclesString {
    return targetMuscles.map((m) => _formatMuscleGroupName(m.name)).join(', ');
  }

  String _formatEquipmentName(String name) {
    switch (name) {
      case 'pullUpBar':
        return 'Pull-up Bar';
      case 'resistanceBand':
        return 'Resistance Band';
      case 'cardioMachine':
        return 'Cardio Machine';
      default:
        return name[0].toUpperCase() + name.substring(1);
    }
  }

  String _formatMuscleGroupName(String name) {
    switch (name) {
      case 'fullBody':
        return 'Full Body';
      default:
        return name[0].toUpperCase() + name.substring(1);
    }
  }

  String toJson() => json.encode(toMap());

  factory WorkoutTemplate.fromJson(String source) =>
      WorkoutTemplate.fromMap(json.decode(source));

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WorkoutTemplate && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'WorkoutTemplate(id: $id, name: $name, type: $type)';
  }
}