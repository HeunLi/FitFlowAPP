import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import '../models/exercise_model.dart';
import '../models/workout_model.dart';
import '../models/user_model.dart';
import '../models/nutrition_model.dart';
import '../models/progress_model.dart';
import '../models/workout_session_model.dart';
import '../models/personal_record_model.dart';

class LocalStorageService {
  static final LocalStorageService _instance = LocalStorageService._internal();
  factory LocalStorageService() => _instance;
  LocalStorageService._internal();

  late String _documentsPath;

  Future<void> initialize() async {
    final directory = await getApplicationDocumentsDirectory();
    _documentsPath = directory.path;
  }

  // Generic read/write methods
  Future<Map<String, dynamic>?> readData(String key) async {
    try {
      final file = File('$_documentsPath/$key.json');
      if (await file.exists()) {
        final jsonString = await file.readAsString();
        return json.decode(jsonString) as Map<String, dynamic>;
      }
    } catch (e) {
      print('Error reading data for key $key: $e');
    }
    return null;
  }

  Future<void> writeData(String key, Map<String, dynamic> data) async {
    try {
      final file = File('$_documentsPath/$key.json');
      await file.writeAsString(json.encode(data));
    } catch (e) {
      print('Error writing data for key $key: $e');
    }
  }

  // Exercise methods
  Future<List<ExerciseModel>> loadExercises() async {
    try {
      final String data = await rootBundle.loadString('assets/data/exercises.json');
      final List<dynamic> jsonList = json.decode(data);
      return jsonList.map((json) => ExerciseModel.fromMap(json)).toList();
    } catch (e) {
      print('Error loading exercises: $e');
      return [];
    }
  }

  Future<ExerciseModel?> getExerciseById(String id) async {
    final exercises = await loadExercises();
    try {
      return exercises.firstWhere((exercise) => exercise.id == id);
    } catch (e) {
      return null;
    }
  }

  // Workout Template methods
  Future<List<WorkoutTemplate>> loadWorkoutTemplates() async {
    try {
      final String data = await rootBundle.loadString('assets/data/workout_templates.json');
      final List<dynamic> jsonList = json.decode(data);
      return jsonList.map((json) => WorkoutTemplate.fromMap(json)).toList();
    } catch (e) {
      print('Error loading workout templates: $e');
      return [];
    }
  }

  Future<WorkoutTemplate?> getWorkoutTemplateById(String id) async {
    final templates = await loadWorkoutTemplates();
    try {
      return templates.firstWhere((template) => template.id == id);
    } catch (e) {
      return null;
    }
  }

  // User data persistence
  Future<void> saveUser(UserModel user) async {
    final file = File('$_documentsPath/user.json');
    await file.writeAsString(user.toJson());
  }

  Future<UserModel?> loadUser() async {
    try {
      final file = File('$_documentsPath/user.json');
      if (await file.exists()) {
        final jsonString = await file.readAsString();
        return UserModel.fromJson(jsonString);
      }
    } catch (e) {
      print('Error loading user: $e');
    }
    return null;
  }

  // Workout Sessions persistence
  Future<void> saveWorkoutSession(WorkoutSession session) async {
    final sessions = await loadWorkoutSessions();
    final index = sessions.indexWhere((s) => s.id == session.id);

    if (index != -1) {
      sessions[index] = session;
    } else {
      sessions.add(session);
    }

    final file = File('$_documentsPath/workout_sessions.json');
    final jsonList = sessions.map((s) => s.toMap()).toList();
    await file.writeAsString(json.encode(jsonList));
  }

  Future<List<WorkoutSession>> loadWorkoutSessions() async {
    try {
      final file = File('$_documentsPath/workout_sessions.json');
      if (await file.exists()) {
        final jsonString = await file.readAsString();
        final List<dynamic> jsonList = json.decode(jsonString);
        return jsonList.map((json) => WorkoutSession.fromMap(json)).toList();
      }
    } catch (e) {
      print('Error loading workout sessions: $e');
    }
    return [];
  }

  Future<List<WorkoutSession>> getUserWorkoutSessions(String userId) async {
    final sessions = await loadWorkoutSessions();
    return sessions.where((session) => session.userId == userId).toList();
  }

  Future<void> updateWorkoutSession(WorkoutSession session) async {
    await saveWorkoutSession(session); // saveWorkoutSession handles both add and update
  }

  Future<void> deleteWorkoutSession(String sessionId) async {
    final sessions = await loadWorkoutSessions();
    sessions.removeWhere((session) => session.id == sessionId);

    final file = File('$_documentsPath/workout_sessions.json');
    final jsonList = sessions.map((s) => s.toMap()).toList();
    await file.writeAsString(json.encode(jsonList));
  }

  // Progress logging
  Future<void> saveProgressLog(ProgressLog log) async {
    final logs = await loadProgressLogs();
    final index = logs.indexWhere((l) => l.id == log.id);

    if (index != -1) {
      logs[index] = log;
    } else {
      logs.add(log);
    }

    final file = File('$_documentsPath/progress_logs.json');
    final jsonList = logs.map((l) => l.toMap()).toList();
    await file.writeAsString(json.encode(jsonList));
  }

  Future<List<ProgressLog>> loadProgressLogs() async {
    try {
      final file = File('$_documentsPath/progress_logs.json');
      if (await file.exists()) {
        final jsonString = await file.readAsString();
        final List<dynamic> jsonList = json.decode(jsonString);
        return jsonList.map((json) => ProgressLog.fromMap(json)).toList();
      }
    } catch (e) {
      print('Error loading progress logs: $e');
    }
    return [];
  }

  Future<List<ProgressLog>> getUserProgressLogs(String userId, {ProgressMetricType? type}) async {
    final logs = await loadProgressLogs();
    var userLogs = logs.where((log) => log.userId == userId);

    if (type != null) {
      userLogs = userLogs.where((log) => log.type == type);
    }

    return userLogs.toList()..sort((a, b) => b.loggedAt.compareTo(a.loggedAt));
  }

  // Food logging
  Future<void> saveFoodLogEntry(FoodLogEntry entry) async {
    final entries = await loadFoodLogEntries();
    final index = entries.indexWhere((e) => e.id == entry.id);

    if (index != -1) {
      entries[index] = entry;
    } else {
      entries.add(entry);
    }

    final file = File('$_documentsPath/food_logs.json');
    final jsonList = entries.map((e) => e.toMap()).toList();
    await file.writeAsString(json.encode(jsonList));
  }

  Future<List<FoodLogEntry>> loadFoodLogEntries() async {
    try {
      final file = File('$_documentsPath/food_logs.json');
      if (await file.exists()) {
        final jsonString = await file.readAsString();
        final List<dynamic> jsonList = json.decode(jsonString);
        return jsonList.map((json) => FoodLogEntry.fromMap(json)).toList();
      }
    } catch (e) {
      print('Error loading food logs: $e');
    }
    return [];
  }

  Future<List<FoodLogEntry>> getUserFoodLogEntries(String userId, {DateTime? date}) async {
    final entries = await loadFoodLogEntries();
    var userEntries = entries.where((entry) => entry.userId == userId);

    if (date != null) {
      final startOfDay = DateTime(date.year, date.month, date.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));
      userEntries = userEntries.where((entry) =>
          entry.loggedAt.isAfter(startOfDay) && entry.loggedAt.isBefore(endOfDay));
    }

    return userEntries.toList()..sort((a, b) => b.loggedAt.compareTo(a.loggedAt));
  }

  // Water logging
  Future<void> saveWaterLogEntry(WaterLogEntry entry) async {
    final entries = await loadWaterLogEntries();
    final index = entries.indexWhere((e) => e.id == entry.id);

    if (index != -1) {
      entries[index] = entry;
    } else {
      entries.add(entry);
    }

    final file = File('$_documentsPath/water_logs.json');
    final jsonList = entries.map((e) => e.toMap()).toList();
    await file.writeAsString(json.encode(jsonList));
  }

  Future<List<WaterLogEntry>> loadWaterLogEntries() async {
    try {
      final file = File('$_documentsPath/water_logs.json');
      if (await file.exists()) {
        final jsonString = await file.readAsString();
        final List<dynamic> jsonList = json.decode(jsonString);
        return jsonList.map((json) => WaterLogEntry.fromMap(json)).toList();
      }
    } catch (e) {
      print('Error loading water logs: $e');
    }
    return [];
  }

  Future<List<WaterLogEntry>> getUserWaterLogEntries(String userId, {DateTime? date}) async {
    final entries = await loadWaterLogEntries();
    var userEntries = entries.where((entry) => entry.userId == userId);

    if (date != null) {
      final startOfDay = DateTime(date.year, date.month, date.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));
      userEntries = userEntries.where((entry) =>
          entry.loggedAt.isAfter(startOfDay) && entry.loggedAt.isBefore(endOfDay));
    }

    return userEntries.toList()..sort((a, b) => b.loggedAt.compareTo(a.loggedAt));
  }

  // Progress Entry methods
  Future<void> saveProgressEntry(ProgressEntry entry) async {
    final entries = await loadProgressEntries();
    final index = entries.indexWhere((e) => e.id == entry.id);

    if (index != -1) {
      entries[index] = entry;
    } else {
      entries.add(entry);
    }

    final file = File('$_documentsPath/progress_entries.json');
    final jsonList = entries.map((e) => e.toMap()).toList();
    await file.writeAsString(json.encode(jsonList));
  }

  Future<List<ProgressEntry>> loadProgressEntries() async {
    try {
      final file = File('$_documentsPath/progress_entries.json');
      if (await file.exists()) {
        final jsonString = await file.readAsString();
        final List<dynamic> jsonList = json.decode(jsonString);
        return jsonList.map((json) => ProgressEntry.fromMap(json)).toList();
      }
    } catch (e) {
      print('Error loading progress entries: $e');
    }
    return [];
  }

  Future<List<ProgressEntry>> getUserProgressEntries(String userId) async {
    final entries = await loadProgressEntries();
    final userEntries = entries.where((entry) => entry.userId == userId);
    return userEntries.toList()..sort((a, b) => b.date.compareTo(a.date));
  }

  Future<void> deleteProgressEntry(String entryId) async {
    final entries = await loadProgressEntries();
    entries.removeWhere((entry) => entry.id == entryId);

    final file = File('$_documentsPath/progress_entries.json');
    final jsonList = entries.map((e) => e.toMap()).toList();
    await file.writeAsString(json.encode(jsonList));
  }

  // Personal Records methods
  Future<void> savePersonalRecord(PersonalRecord record) async {
    final records = await loadPersonalRecords();
    final index = records.indexWhere((r) => r.id == record.id);

    if (index != -1) {
      records[index] = record;
    } else {
      records.add(record);
    }

    final file = File('$_documentsPath/personal_records.json');
    final jsonList = records.map((r) => r.toMap()).toList();
    await file.writeAsString(json.encode(jsonList));
  }

  Future<List<PersonalRecord>> loadPersonalRecords() async {
    try {
      final file = File('$_documentsPath/personal_records.json');
      if (await file.exists()) {
        final jsonString = await file.readAsString();
        final List<dynamic> jsonList = json.decode(jsonString);
        return jsonList.map((json) => PersonalRecord.fromMap(json)).toList();
      }
    } catch (e) {
      print('Error loading personal records: $e');
    }
    return [];
  }

  Future<List<PersonalRecord>> getUserPersonalRecords(String userId) async {
    final records = await loadPersonalRecords();
    final userRecords = records.where((record) => record.userId == userId);
    return userRecords.toList()..sort((a, b) => b.achievedDate.compareTo(a.achievedDate));
  }

  Future<List<PersonalRecord>> getExercisePersonalRecords(String exerciseId) async {
    final records = await loadPersonalRecords();
    return records.where((record) => record.exerciseId == exerciseId).toList()
      ..sort((a, b) => b.achievedDate.compareTo(a.achievedDate));
  }

  Future<void> deletePersonalRecord(String recordId) async {
    final records = await loadPersonalRecords();
    records.removeWhere((record) => record.id == recordId);

    final file = File('$_documentsPath/personal_records.json');
    final jsonList = records.map((r) => r.toMap()).toList();
    await file.writeAsString(json.encode(jsonList));
  }

  // Utility methods
  Future<void> clearAllData() async {
    final files = [
      'user.json',
      'workout_sessions.json',
      'progress_logs.json',
      'food_logs.json',
      'water_logs.json',
      'personal_records.json'
    ];

    for (final fileName in files) {
      final file = File('$_documentsPath/$fileName');
      if (await file.exists()) {
        await file.delete();
      }
    }
  }

  Future<bool> hasUserData() async {
    final user = await loadUser();
    return user != null;
  }

  // Custom Workouts
  Future<void> saveCustomWorkout(WorkoutTemplate workout) async {
    final workouts = await loadCustomWorkouts();
    final index = workouts.indexWhere((w) => w.id == workout.id);

    if (index != -1) {
      workouts[index] = workout;
    } else {
      workouts.add(workout);
    }

    final file = File('$_documentsPath/custom_workouts.json');
    final jsonList = workouts.map((w) => w.toMap()).toList();
    await file.writeAsString(json.encode(jsonList));
  }

  Future<List<WorkoutTemplate>> loadCustomWorkouts() async {
    try {
      final file = File('$_documentsPath/custom_workouts.json');
      if (await file.exists()) {
        final jsonString = await file.readAsString();
        final List<dynamic> jsonList = json.decode(jsonString);
        return jsonList.map((json) => WorkoutTemplate.fromMap(json)).toList();
      }
    } catch (e) {
      print('Error loading custom workouts: $e');
    }
    return [];
  }

  Future<void> deleteCustomWorkout(String workoutId) async {
    final workouts = await loadCustomWorkouts();
    workouts.removeWhere((w) => w.id == workoutId);

    final file = File('$_documentsPath/custom_workouts.json');
    final jsonList = workouts.map((w) => w.toMap()).toList();
    await file.writeAsString(json.encode(jsonList));
  }

  Future<WorkoutTemplate?> getCustomWorkoutById(String id) async {
    final workouts = await loadCustomWorkouts();
    try {
      return workouts.firstWhere((workout) => workout.id == id);
    } catch (e) {
      return null;
    }
  }
}