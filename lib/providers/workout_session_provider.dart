import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/workout_session_model.dart';
import '../services/local_storage_service.dart';

class WorkoutSessionNotifier extends StateNotifier<AsyncValue<List<WorkoutSession>>> {
  WorkoutSessionNotifier() : super(const AsyncValue.loading()) {
    _loadSessions();
  }

  Future<void> _loadSessions() async {
    try {
      state = const AsyncValue.loading();
      final sessions = await LocalStorageService().getUserWorkoutSessions('current_user'); // TODO: Get actual user ID
      // Sort by date, newest first
      sessions.sort((a, b) => (b.startedAt ?? b.scheduledAt).compareTo(a.startedAt ?? a.scheduledAt));
      state = AsyncValue.data(sessions);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> addSession(WorkoutSession session) async {
    try {
      await LocalStorageService().saveWorkoutSession(session);
      await _loadSessions();
    } catch (error) {
      // Handle error
    }
  }

  Future<void> updateSession(WorkoutSession session) async {
    try {
      await LocalStorageService().updateWorkoutSession(session);
      await _loadSessions();
    } catch (error) {
      // Handle error
    }
  }

  Future<void> deleteSession(String sessionId) async {
    try {
      await LocalStorageService().deleteWorkoutSession(sessionId);
      await _loadSessions();
    } catch (error) {
      // Handle error
    }
  }

  List<WorkoutSession> getSessionsForPeriod(DateTime startDate, DateTime endDate) {
    return state.maybeWhen(
      data: (sessions) => sessions
          .where((session) {
            final sessionDate = session.startedAt ?? session.scheduledAt;
            return sessionDate.isAfter(startDate) && sessionDate.isBefore(endDate);
          })
          .toList(),
      orElse: () => [],
    );
  }
}

final workoutSessionsProvider =
    StateNotifierProvider<WorkoutSessionNotifier, AsyncValue<List<WorkoutSession>>>(
  (ref) => WorkoutSessionNotifier(),
);