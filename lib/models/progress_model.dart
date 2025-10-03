import 'dart:convert';
import 'personal_record_model.dart';

enum ProgressMetricType {
  weight,
  bodyFat,
  muscleMass,
  chest,
  waist,
  hips,
  biceps,
  thighs,
  neck,
  shoulders,
}

class ProgressLog {
  final String id;
  final String userId;
  final ProgressMetricType type;
  final double value;
  final String unit; // kg, %, cm, etc.
  final DateTime loggedAt;
  final String? notes;
  final String? photoUrl;
  final DateTime createdAt;

  const ProgressLog({
    required this.id,
    required this.userId,
    required this.type,
    required this.value,
    required this.unit,
    required this.loggedAt,
    this.notes,
    this.photoUrl,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'type': type.name,
      'value': value,
      'unit': unit,
      'loggedAt': loggedAt.millisecondsSinceEpoch,
      'notes': notes,
      'photoUrl': photoUrl,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  factory ProgressLog.fromMap(Map<String, dynamic> map) {
    return ProgressLog(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      type: ProgressMetricType.values.firstWhere(
        (type) => type.name == map['type'],
        orElse: () => ProgressMetricType.weight,
      ),
      value: (map['value'] ?? 0.0).toDouble(),
      unit: map['unit'] ?? '',
      loggedAt: DateTime.fromMillisecondsSinceEpoch(map['loggedAt'] ?? 0),
      notes: map['notes'],
      photoUrl: map['photoUrl'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
    );
  }

  ProgressLog copyWith({
    String? id,
    String? userId,
    ProgressMetricType? type,
    double? value,
    String? unit,
    DateTime? loggedAt,
    String? notes,
    String? photoUrl,
    DateTime? createdAt,
  }) {
    return ProgressLog(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      value: value ?? this.value,
      unit: unit ?? this.unit,
      loggedAt: loggedAt ?? this.loggedAt,
      notes: notes ?? this.notes,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  String get displayName {
    switch (type) {
      case ProgressMetricType.weight:
        return 'Weight';
      case ProgressMetricType.bodyFat:
        return 'Body Fat';
      case ProgressMetricType.muscleMass:
        return 'Muscle Mass';
      case ProgressMetricType.chest:
        return 'Chest';
      case ProgressMetricType.waist:
        return 'Waist';
      case ProgressMetricType.hips:
        return 'Hips';
      case ProgressMetricType.biceps:
        return 'Biceps';
      case ProgressMetricType.thighs:
        return 'Thighs';
      case ProgressMetricType.neck:
        return 'Neck';
      case ProgressMetricType.shoulders:
        return 'Shoulders';
    }
  }

  String get formattedValue {
    return '${value.toStringAsFixed(1)} $unit';
  }

  String toJson() => json.encode(toMap());

  factory ProgressLog.fromJson(String source) =>
      ProgressLog.fromMap(json.decode(source));

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProgressLog && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'ProgressLog(id: $id, type: $type, value: $value $unit)';
  }
}

class ProgressPhoto {
  final String id;
  final String userId;
  final String photoUrl;
  final String? thumbnailUrl;
  final DateTime takenAt;
  final String? notes;
  final double? weight; // weight at the time of photo
  final DateTime createdAt;

  const ProgressPhoto({
    required this.id,
    required this.userId,
    required this.photoUrl,
    this.thumbnailUrl,
    required this.takenAt,
    this.notes,
    this.weight,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'photoUrl': photoUrl,
      'thumbnailUrl': thumbnailUrl,
      'takenAt': takenAt.millisecondsSinceEpoch,
      'notes': notes,
      'weight': weight,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  factory ProgressPhoto.fromMap(Map<String, dynamic> map) {
    return ProgressPhoto(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      photoUrl: map['photoUrl'] ?? '',
      thumbnailUrl: map['thumbnailUrl'],
      takenAt: DateTime.fromMillisecondsSinceEpoch(map['takenAt'] ?? 0),
      notes: map['notes'],
      weight: map['weight']?.toDouble(),
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
    );
  }

  ProgressPhoto copyWith({
    String? id,
    String? userId,
    String? photoUrl,
    String? thumbnailUrl,
    DateTime? takenAt,
    String? notes,
    double? weight,
    DateTime? createdAt,
  }) {
    return ProgressPhoto(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      photoUrl: photoUrl ?? this.photoUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      takenAt: takenAt ?? this.takenAt,
      notes: notes ?? this.notes,
      weight: weight ?? this.weight,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  String toJson() => json.encode(toMap());

  factory ProgressPhoto.fromJson(String source) =>
      ProgressPhoto.fromMap(json.decode(source));

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProgressPhoto && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

// NOTE: PersonalRecord class has been moved to personal_record_model.dart
// Import '../models/personal_record_model.dart' to use PersonalRecord

class ProgressSummary {
  final String userId;
  final DateTime startDate;
  final DateTime endDate;
  final double? weightChange; // in kg
  final double? bodyFatChange; // in %
  final int totalWorkouts;
  final int totalExercises;
  final double totalWeightLifted; // in kg
  final int totalSets;
  final int totalReps;
  final int workoutStreak; // current streak in days
  final int longestStreak;
  final List<PersonalRecord> recentPRs;
  final Map<ProgressMetricType, List<ProgressLog>> progressData;

  const ProgressSummary({
    required this.userId,
    required this.startDate,
    required this.endDate,
    this.weightChange,
    this.bodyFatChange,
    required this.totalWorkouts,
    required this.totalExercises,
    required this.totalWeightLifted,
    required this.totalSets,
    required this.totalReps,
    required this.workoutStreak,
    required this.longestStreak,
    required this.recentPRs,
    required this.progressData,
  });

  double get averageWorkoutsPerWeek {
    final weeks = endDate.difference(startDate).inDays / 7;
    return weeks > 0 ? totalWorkouts / weeks : 0;
  }

  double get averageWeightPerWorkout {
    return totalWorkouts > 0 ? totalWeightLifted / totalWorkouts : 0;
  }

  double get averageSetsPerWorkout {
    return totalWorkouts > 0 ? totalSets / totalWorkouts : 0;
  }

  String get weightChangeString {
    if (weightChange == null) return 'No data';
    final change = weightChange!;
    final prefix = change >= 0 ? '+' : '';
    return '$prefix${change.toStringAsFixed(1)} kg';
  }

  String get bodyFatChangeString {
    if (bodyFatChange == null) return 'No data';
    final change = bodyFatChange!;
    final prefix = change >= 0 ? '+' : '';
    return '$prefix${change.toStringAsFixed(1)}%';
  }
}

// Simplified progress entry for weight tracking and general progress
class ProgressEntry {
  final String id;
  final String userId;
  final DateTime date;
  final double? weight; // in kg
  final double? height; // in cm
  final double? bodyFat; // percentage
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ProgressEntry({
    required this.id,
    required this.userId,
    required this.date,
    this.weight,
    this.height,
    this.bodyFat,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'date': date.millisecondsSinceEpoch,
      'weight': weight,
      'height': height,
      'bodyFat': bodyFat,
      'notes': notes,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
    };
  }

  factory ProgressEntry.fromMap(Map<String, dynamic> map) {
    return ProgressEntry(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      date: DateTime.fromMillisecondsSinceEpoch(map['date'] ?? 0),
      weight: map['weight']?.toDouble(),
      height: map['height']?.toDouble(),
      bodyFat: map['bodyFat']?.toDouble(),
      notes: map['notes'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updatedAt'] ?? 0),
    );
  }

  ProgressEntry copyWith({
    String? id,
    String? userId,
    DateTime? date,
    double? weight,
    double? height,
    double? bodyFat,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ProgressEntry(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      weight: weight ?? this.weight,
      height: height ?? this.height,
      bodyFat: bodyFat ?? this.bodyFat,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  String toJson() => json.encode(toMap());

  factory ProgressEntry.fromJson(String source) =>
      ProgressEntry.fromMap(json.decode(source));

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProgressEntry &&
        other.id == id &&
        other.userId == userId &&
        other.date == date;
  }

  @override
  int get hashCode => id.hashCode ^ userId.hashCode ^ date.hashCode;
}