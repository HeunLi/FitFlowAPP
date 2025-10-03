class PersonalRecord {
  final String id;
  final String exerciseId;
  final RecordType type;
  final double value; // Weight in kg, reps count, or time in seconds
  final DateTime achievedDate;
  final String? workoutSessionId; // Reference to the session where this was achieved
  final String userId;

  const PersonalRecord({
    required this.id,
    required this.exerciseId,
    required this.type,
    required this.value,
    required this.achievedDate,
    this.workoutSessionId,
    required this.userId,
  });

  // JSON serialization
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'exerciseId': exerciseId,
      'type': type.name,
      'value': value,
      'achievedDate': achievedDate.toIso8601String(),
      'workoutSessionId': workoutSessionId,
      'userId': userId,
    };
  }

  factory PersonalRecord.fromMap(Map<String, dynamic> map) {
    return PersonalRecord(
      id: map['id'] as String,
      exerciseId: map['exerciseId'] as String,
      type: RecordType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => RecordType.maxWeight,
      ),
      value: (map['value'] as num).toDouble(),
      achievedDate: DateTime.parse(map['achievedDate'] as String),
      workoutSessionId: map['workoutSessionId'] as String?,
      userId: map['userId'] as String,
    );
  }

  // Convenience methods (for backward compatibility)
  Map<String, dynamic> toJson() => toMap();
  factory PersonalRecord.fromJson(Map<String, dynamic> json) => PersonalRecord.fromMap(json);

  // CopyWith method
  PersonalRecord copyWith({
    String? id,
    String? exerciseId,
    RecordType? type,
    double? value,
    DateTime? achievedDate,
    String? workoutSessionId,
    String? userId,
  }) {
    return PersonalRecord(
      id: id ?? this.id,
      exerciseId: exerciseId ?? this.exerciseId,
      type: type ?? this.type,
      value: value ?? this.value,
      achievedDate: achievedDate ?? this.achievedDate,
      workoutSessionId: workoutSessionId ?? this.workoutSessionId,
      userId: userId ?? this.userId,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PersonalRecord &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          exerciseId == other.exerciseId &&
          type == other.type &&
          value == other.value &&
          achievedDate == other.achievedDate &&
          workoutSessionId == other.workoutSessionId &&
          userId == other.userId;

  @override
  int get hashCode =>
      id.hashCode ^
      exerciseId.hashCode ^
      type.hashCode ^
      value.hashCode ^
      achievedDate.hashCode ^
      workoutSessionId.hashCode ^
      userId.hashCode;
}

enum RecordType {
  maxWeight,    // Heaviest weight lifted for an exercise
  maxReps,      // Most reps completed in a single set
  maxVolume,    // Highest total volume (weight × reps) in a single set
  longestTime,  // Longest duration held (for time-based exercises like plank)
  fastestTime,  // Fastest completion time (for timed exercises)
}

// Helper class to group records by exercise
class ExerciseRecords {
  final String exerciseId;
  final PersonalRecord? maxWeight;
  final PersonalRecord? maxReps;
  final PersonalRecord? maxVolume;
  final PersonalRecord? longestTime;
  final PersonalRecord? fastestTime;

  const ExerciseRecords({
    required this.exerciseId,
    this.maxWeight,
    this.maxReps,
    this.maxVolume,
    this.longestTime,
    this.fastestTime,
  });

  bool get hasAnyRecord =>
      maxWeight != null ||
      maxReps != null ||
      maxVolume != null ||
      longestTime != null ||
      fastestTime != null;

  List<PersonalRecord> get allRecords {
    return [
      if (maxWeight != null) maxWeight!,
      if (maxReps != null) maxReps!,
      if (maxVolume != null) maxVolume!,
      if (longestTime != null) longestTime!,
      if (fastestTime != null) fastestTime!,
    ];
  }
}
