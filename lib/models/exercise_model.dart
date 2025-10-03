import 'dart:convert';

enum MuscleGroup {
  chest,
  back,
  shoulders,
  biceps,
  triceps,
  forearms,
  abs,
  obliques,
  quadriceps,
  hamstrings,
  glutes,
  calves,
  cardio,
  fullBody
}

enum ExerciseType { strength, cardio, flexibility, balance, sports }

enum EquipmentType {
  none, // bodyweight
  dumbbells,
  barbell,
  kettlebell,
  resistanceBand,
  pullUpBar,
  bench,
  cable,
  machine,
  cardioMachine,
  mat,
  ball,
  other
}

enum DifficultyLevel { beginner, intermediate, advanced }

class ExerciseModel {
  final String id;
  final String name;
  final String description;
  final List<String> instructions;
  final List<MuscleGroup> primaryMuscles;
  final List<MuscleGroup> secondaryMuscles;
  final ExerciseType type;
  final List<EquipmentType> equipment;
  final DifficultyLevel difficulty;
  final String? imageUrl;
  final String? videoUrl;
  final int? estimatedDuration; // in seconds
  final double? caloriesPerMinute;
  final bool isCustom;
  final String? userId; // null for default exercises
  final DateTime createdAt;
  final DateTime updatedAt;

  const ExerciseModel({
    required this.id,
    required this.name,
    required this.description,
    required this.instructions,
    required this.primaryMuscles,
    this.secondaryMuscles = const [],
    required this.type,
    required this.equipment,
    required this.difficulty,
    this.imageUrl,
    this.videoUrl,
    this.estimatedDuration,
    this.caloriesPerMinute,
    this.isCustom = false,
    this.userId,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'instructions': instructions,
      'primaryMuscles': primaryMuscles.map((m) => m.name).toList(),
      'secondaryMuscles': secondaryMuscles.map((m) => m.name).toList(),
      'type': type.name,
      'equipment': equipment.map((e) => e.name).toList(),
      'difficulty': difficulty.name,
      'imageUrl': imageUrl,
      'videoUrl': videoUrl,
      'estimatedDuration': estimatedDuration,
      'caloriesPerMinute': caloriesPerMinute,
      'isCustom': isCustom,
      'userId': userId,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
    };
  }

  factory ExerciseModel.fromMap(Map<String, dynamic> map) {
    return ExerciseModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      instructions: List<String>.from(map['instructions'] ?? []),
      primaryMuscles: (map['primaryMuscles'] as List<dynamic>?)
              ?.map((muscleName) => MuscleGroup.values.firstWhere(
                    (muscle) => muscle.name == muscleName,
                    orElse: () => MuscleGroup.fullBody,
                  ))
              .toList() ??
          [],
      secondaryMuscles: (map['secondaryMuscles'] as List<dynamic>?)
              ?.map((muscleName) => MuscleGroup.values.firstWhere(
                    (muscle) => muscle.name == muscleName,
                    orElse: () => MuscleGroup.fullBody,
                  ))
              .toList() ??
          [],
      type: ExerciseType.values.firstWhere(
        (t) => t.name == map['type'],
        orElse: () => ExerciseType.strength,
      ),
      equipment: (map['equipment'] as List<dynamic>?)
              ?.map((equipName) => EquipmentType.values.firstWhere(
                    (equip) => equip.name == equipName,
                    orElse: () => EquipmentType.none,
                  ))
              .toList() ??
          [EquipmentType.none],
      difficulty: DifficultyLevel.values.firstWhere(
        (d) => d.name == map['difficulty'],
        orElse: () => DifficultyLevel.beginner,
      ),
      imageUrl: map['imageUrl'],
      videoUrl: map['videoUrl'],
      estimatedDuration: map['estimatedDuration']?.toInt(),
      caloriesPerMinute: map['caloriesPerMinute']?.toDouble(),
      isCustom: map['isCustom'] ?? false,
      userId: map['userId'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updatedAt'] ?? 0),
    );
  }

  ExerciseModel copyWith({
    String? id,
    String? name,
    String? description,
    List<String>? instructions,
    List<MuscleGroup>? primaryMuscles,
    List<MuscleGroup>? secondaryMuscles,
    ExerciseType? type,
    List<EquipmentType>? equipment,
    DifficultyLevel? difficulty,
    String? imageUrl,
    String? videoUrl,
    int? estimatedDuration,
    double? caloriesPerMinute,
    bool? isCustom,
    String? userId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ExerciseModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      instructions: instructions ?? this.instructions,
      primaryMuscles: primaryMuscles ?? this.primaryMuscles,
      secondaryMuscles: secondaryMuscles ?? this.secondaryMuscles,
      type: type ?? this.type,
      equipment: equipment ?? this.equipment,
      difficulty: difficulty ?? this.difficulty,
      imageUrl: imageUrl ?? this.imageUrl,
      videoUrl: videoUrl ?? this.videoUrl,
      estimatedDuration: estimatedDuration ?? this.estimatedDuration,
      caloriesPerMinute: caloriesPerMinute ?? this.caloriesPerMinute,
      isCustom: isCustom ?? this.isCustom,
      userId: userId ?? this.userId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  String get equipmentString {
    if (equipment.isEmpty || equipment.first == EquipmentType.none) {
      return 'Bodyweight';
    }
    return equipment.map((e) => _formatEquipmentName(e.name)).join(', ');
  }

  String get muscleGroupString {
    return primaryMuscles
        .map((m) => _formatMuscleGroupName(m.name))
        .join(', ');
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

  factory ExerciseModel.fromJson(String source) =>
      ExerciseModel.fromMap(json.decode(source));

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ExerciseModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'ExerciseModel(id: $id, name: $name, type: $type)';
  }
}