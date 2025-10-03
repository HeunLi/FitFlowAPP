import 'dart:convert';

enum MealType { breakfast, lunch, dinner, snack }

class NutritionInfo {
  final double calories;
  final double protein; // in grams
  final double carbs; // in grams
  final double fat; // in grams
  final double fiber; // in grams
  final double sugar; // in grams
  final double sodium; // in mg

  const NutritionInfo({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    this.fiber = 0.0,
    this.sugar = 0.0,
    this.sodium = 0.0,
  });

  Map<String, dynamic> toMap() {
    return {
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'fiber': fiber,
      'sugar': sugar,
      'sodium': sodium,
    };
  }

  factory NutritionInfo.fromMap(Map<String, dynamic> map) {
    return NutritionInfo(
      calories: (map['calories'] ?? 0.0).toDouble(),
      protein: (map['protein'] ?? 0.0).toDouble(),
      carbs: (map['carbs'] ?? 0.0).toDouble(),
      fat: (map['fat'] ?? 0.0).toDouble(),
      fiber: (map['fiber'] ?? 0.0).toDouble(),
      sugar: (map['sugar'] ?? 0.0).toDouble(),
      sodium: (map['sodium'] ?? 0.0).toDouble(),
    );
  }

  NutritionInfo operator +(NutritionInfo other) {
    return NutritionInfo(
      calories: calories + other.calories,
      protein: protein + other.protein,
      carbs: carbs + other.carbs,
      fat: fat + other.fat,
      fiber: fiber + other.fiber,
      sugar: sugar + other.sugar,
      sodium: sodium + other.sodium,
    );
  }

  NutritionInfo operator *(double multiplier) {
    return NutritionInfo(
      calories: calories * multiplier,
      protein: protein * multiplier,
      carbs: carbs * multiplier,
      fat: fat * multiplier,
      fiber: fiber * multiplier,
      sugar: sugar * multiplier,
      sodium: sodium * multiplier,
    );
  }

  String toJson() => json.encode(toMap());

  factory NutritionInfo.fromJson(String source) =>
      NutritionInfo.fromMap(json.decode(source));

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NutritionInfo &&
        other.calories == calories &&
        other.protein == protein &&
        other.carbs == carbs &&
        other.fat == fat &&
        other.fiber == fiber &&
        other.sugar == sugar &&
        other.sodium == sodium;
  }

  @override
  int get hashCode {
    return calories.hashCode ^
        protein.hashCode ^
        carbs.hashCode ^
        fat.hashCode ^
        fiber.hashCode ^
        sugar.hashCode ^
        sodium.hashCode;
  }
}

class FoodItem {
  final String id;
  final String name;
  final String brand;
  final NutritionInfo nutritionPer100g;
  final String? imageUrl;
  final String? barcode;
  final bool isCustom;
  final String? userId;
  final DateTime createdAt;
  final DateTime updatedAt;

  const FoodItem({
    required this.id,
    required this.name,
    this.brand = '',
    required this.nutritionPer100g,
    this.imageUrl,
    this.barcode,
    this.isCustom = false,
    this.userId,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'brand': brand,
      'nutritionPer100g': nutritionPer100g.toMap(),
      'imageUrl': imageUrl,
      'barcode': barcode,
      'isCustom': isCustom,
      'userId': userId,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
    };
  }

  factory FoodItem.fromMap(Map<String, dynamic> map) {
    return FoodItem(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      brand: map['brand'] ?? '',
      nutritionPer100g: NutritionInfo.fromMap(map['nutritionPer100g'] ?? {}),
      imageUrl: map['imageUrl'],
      barcode: map['barcode'],
      isCustom: map['isCustom'] ?? false,
      userId: map['userId'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updatedAt'] ?? 0),
    );
  }

  FoodItem copyWith({
    String? id,
    String? name,
    String? brand,
    NutritionInfo? nutritionPer100g,
    String? imageUrl,
    String? barcode,
    bool? isCustom,
    String? userId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return FoodItem(
      id: id ?? this.id,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      nutritionPer100g: nutritionPer100g ?? this.nutritionPer100g,
      imageUrl: imageUrl ?? this.imageUrl,
      barcode: barcode ?? this.barcode,
      isCustom: isCustom ?? this.isCustom,
      userId: userId ?? this.userId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  NutritionInfo getNutritionForAmount(double grams) {
    return nutritionPer100g * (grams / 100);
  }

  String get displayName {
    return brand.isNotEmpty ? '$brand $name' : name;
  }

  String toJson() => json.encode(toMap());

  factory FoodItem.fromJson(String source) =>
      FoodItem.fromMap(json.decode(source));

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FoodItem && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'FoodItem(id: $id, name: $name, brand: $brand)';
  }
}

class FoodLogEntry {
  final String id;
  final String userId;
  final String foodId;
  final double quantity; // in grams
  final MealType mealType;
  final DateTime loggedAt;
  final NutritionInfo nutritionInfo; // calculated for the quantity
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  const FoodLogEntry({
    required this.id,
    required this.userId,
    required this.foodId,
    required this.quantity,
    required this.mealType,
    required this.loggedAt,
    required this.nutritionInfo,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'foodId': foodId,
      'quantity': quantity,
      'mealType': mealType.name,
      'loggedAt': loggedAt.millisecondsSinceEpoch,
      'nutritionInfo': nutritionInfo.toMap(),
      'notes': notes,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
    };
  }

  factory FoodLogEntry.fromMap(Map<String, dynamic> map) {
    return FoodLogEntry(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      foodId: map['foodId'] ?? '',
      quantity: (map['quantity'] ?? 0.0).toDouble(),
      mealType: MealType.values.firstWhere(
        (meal) => meal.name == map['mealType'],
        orElse: () => MealType.snack,
      ),
      loggedAt: DateTime.fromMillisecondsSinceEpoch(map['loggedAt'] ?? 0),
      nutritionInfo: NutritionInfo.fromMap(map['nutritionInfo'] ?? {}),
      notes: map['notes'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updatedAt'] ?? 0),
    );
  }

  FoodLogEntry copyWith({
    String? id,
    String? userId,
    String? foodId,
    double? quantity,
    MealType? mealType,
    DateTime? loggedAt,
    NutritionInfo? nutritionInfo,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return FoodLogEntry(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      foodId: foodId ?? this.foodId,
      quantity: quantity ?? this.quantity,
      mealType: mealType ?? this.mealType,
      loggedAt: loggedAt ?? this.loggedAt,
      nutritionInfo: nutritionInfo ?? this.nutritionInfo,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  String toJson() => json.encode(toMap());

  factory FoodLogEntry.fromJson(String source) =>
      FoodLogEntry.fromMap(json.decode(source));

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FoodLogEntry && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

class WaterLogEntry {
  final String id;
  final String userId;
  final double amount; // in ml
  final DateTime loggedAt;
  final DateTime createdAt;

  const WaterLogEntry({
    required this.id,
    required this.userId,
    required this.amount,
    required this.loggedAt,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'amount': amount,
      'loggedAt': loggedAt.millisecondsSinceEpoch,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  factory WaterLogEntry.fromMap(Map<String, dynamic> map) {
    return WaterLogEntry(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      amount: (map['amount'] ?? 0.0).toDouble(),
      loggedAt: DateTime.fromMillisecondsSinceEpoch(map['loggedAt'] ?? 0),
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
    );
  }

  WaterLogEntry copyWith({
    String? id,
    String? userId,
    double? amount,
    DateTime? loggedAt,
    DateTime? createdAt,
  }) {
    return WaterLogEntry(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      amount: amount ?? this.amount,
      loggedAt: loggedAt ?? this.loggedAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  String toJson() => json.encode(toMap());

  factory WaterLogEntry.fromJson(String source) =>
      WaterLogEntry.fromMap(json.decode(source));

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WaterLogEntry && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

class DailyNutritionSummary {
  final String userId;
  final DateTime date;
  final NutritionInfo totalNutrition;
  final double waterIntake; // in ml
  final Map<MealType, NutritionInfo> nutritionByMeal;
  final double calorieGoal;
  final double proteinGoal;
  final double carbGoal;
  final double fatGoal;
  final double waterGoal; // in ml

  const DailyNutritionSummary({
    required this.userId,
    required this.date,
    required this.totalNutrition,
    required this.waterIntake,
    required this.nutritionByMeal,
    this.calorieGoal = 2000,
    this.proteinGoal = 150,
    this.carbGoal = 250,
    this.fatGoal = 65,
    this.waterGoal = 2000,
  });

  double get calorieProgress => (totalNutrition.calories / calorieGoal).clamp(0.0, 1.0);
  double get proteinProgress => (totalNutrition.protein / proteinGoal).clamp(0.0, 1.0);
  double get carbProgress => (totalNutrition.carbs / carbGoal).clamp(0.0, 1.0);
  double get fatProgress => (totalNutrition.fat / fatGoal).clamp(0.0, 1.0);
  double get waterProgress => (waterIntake / waterGoal).clamp(0.0, 1.0);

  bool get isCalorieGoalMet => totalNutrition.calories >= calorieGoal;
  bool get isProteinGoalMet => totalNutrition.protein >= proteinGoal;
  bool get isWaterGoalMet => waterIntake >= waterGoal;
}