import 'dart:convert';

enum FitnessLevel { beginner, intermediate, advanced }

enum FitnessGoal {
  weightLoss,
  muscleGain,
  generalFitness,
  endurance,
  strength,
  flexibility
}

enum Gender { male, female, other }

class UserModel {
  final String id;
  final String email;
  final String displayName;
  final String? photoUrl;
  final DateTime dateOfBirth;
  final Gender gender;
  final double height; // in cm
  final double currentWeight; // in kg
  final double? targetWeight; // in kg
  final FitnessLevel fitnessLevel;
  final List<FitnessGoal> fitnessGoals;
  final bool isMetricSystem;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isOnboardingComplete;

  const UserModel({
    required this.id,
    required this.email,
    required this.displayName,
    this.photoUrl,
    required this.dateOfBirth,
    required this.gender,
    required this.height,
    required this.currentWeight,
    this.targetWeight,
    required this.fitnessLevel,
    required this.fitnessGoals,
    this.isMetricSystem = true,
    required this.createdAt,
    required this.updatedAt,
    this.isOnboardingComplete = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'dateOfBirth': dateOfBirth.millisecondsSinceEpoch,
      'gender': gender.name,
      'height': height,
      'currentWeight': currentWeight,
      'targetWeight': targetWeight,
      'fitnessLevel': fitnessLevel.name,
      'fitnessGoals': fitnessGoals.map((goal) => goal.name).toList(),
      'isMetricSystem': isMetricSystem,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
      'isOnboardingComplete': isOnboardingComplete,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] ?? '',
      email: map['email'] ?? '',
      displayName: map['displayName'] ?? '',
      photoUrl: map['photoUrl'],
      dateOfBirth: DateTime.fromMillisecondsSinceEpoch(map['dateOfBirth'] ?? 0),
      gender: Gender.values.firstWhere(
        (g) => g.name == map['gender'],
        orElse: () => Gender.other,
      ),
      height: (map['height'] ?? 0.0).toDouble(),
      currentWeight: (map['currentWeight'] ?? 0.0).toDouble(),
      targetWeight: map['targetWeight']?.toDouble(),
      fitnessLevel: FitnessLevel.values.firstWhere(
        (level) => level.name == map['fitnessLevel'],
        orElse: () => FitnessLevel.beginner,
      ),
      fitnessGoals: (map['fitnessGoals'] as List<dynamic>?)
              ?.map((goalName) => FitnessGoal.values.firstWhere(
                    (goal) => goal.name == goalName,
                    orElse: () => FitnessGoal.generalFitness,
                  ))
              .toList() ??
          [FitnessGoal.generalFitness],
      isMetricSystem: map['isMetricSystem'] ?? true,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updatedAt'] ?? 0),
      isOnboardingComplete: map['isOnboardingComplete'] ?? false,
    );
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? displayName,
    String? photoUrl,
    DateTime? dateOfBirth,
    Gender? gender,
    double? height,
    double? currentWeight,
    double? targetWeight,
    FitnessLevel? fitnessLevel,
    List<FitnessGoal>? fitnessGoals,
    bool? isMetricSystem,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isOnboardingComplete,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      height: height ?? this.height,
      currentWeight: currentWeight ?? this.currentWeight,
      targetWeight: targetWeight ?? this.targetWeight,
      fitnessLevel: fitnessLevel ?? this.fitnessLevel,
      fitnessGoals: fitnessGoals ?? this.fitnessGoals,
      isMetricSystem: isMetricSystem ?? this.isMetricSystem,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isOnboardingComplete: isOnboardingComplete ?? this.isOnboardingComplete,
    );
  }

  int get age {
    final now = DateTime.now();
    int age = now.year - dateOfBirth.year;
    if (now.month < dateOfBirth.month ||
        (now.month == dateOfBirth.month && now.day < dateOfBirth.day)) {
      age--;
    }
    return age;
  }

  double get bmi {
    final heightInMeters = height / 100;
    return currentWeight / (heightInMeters * heightInMeters);
  }

  String get bmiCategory {
    final bmiValue = bmi;
    if (bmiValue < 18.5) return 'Underweight';
    if (bmiValue < 25.0) return 'Normal weight';
    if (bmiValue < 30.0) return 'Overweight';
    return 'Obesity';
  }

  String toJson() => json.encode(toMap());

  factory UserModel.fromJson(String source) =>
      UserModel.fromMap(json.decode(source));

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'UserModel(id: $id, email: $email, displayName: $displayName)';
  }
}