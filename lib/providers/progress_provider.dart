import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/progress_model.dart';
import '../services/local_storage_service.dart';

class ProgressEntriesNotifier extends StateNotifier<AsyncValue<List<ProgressEntry>>> {
  ProgressEntriesNotifier() : super(const AsyncValue.loading()) {
    _loadEntries();
  }

  Future<void> _loadEntries() async {
    try {
      state = const AsyncValue.loading();
      final entries = await LocalStorageService().getUserProgressEntries('current_user'); // TODO: Get actual user ID
      // Sort by date, newest first
      entries.sort((a, b) => b.date.compareTo(a.date));
      state = AsyncValue.data(entries);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> addEntry(ProgressEntry entry) async {
    try {
      await LocalStorageService().saveProgressEntry(entry);
      await _loadEntries();
    } catch (error) {
      // Handle error - could show snackbar or log
      print('Error adding progress entry: $error');
    }
  }

  Future<void> updateEntry(ProgressEntry entry) async {
    try {
      await LocalStorageService().saveProgressEntry(entry); // saveProgressEntry handles both add and update
      await _loadEntries();
    } catch (error) {
      print('Error updating progress entry: $error');
    }
  }

  Future<void> deleteEntry(String entryId) async {
    try {
      await LocalStorageService().deleteProgressEntry(entryId);
      await _loadEntries();
    } catch (error) {
      print('Error deleting progress entry: $error');
    }
  }

  List<ProgressEntry> getEntriesForDateRange(DateTime startDate, DateTime endDate) {
    return state.maybeWhen(
      data: (entries) => entries
          .where((entry) =>
              entry.date.isAfter(startDate) && entry.date.isBefore(endDate))
          .toList(),
      orElse: () => [],
    );
  }

  ProgressEntry? getLatestEntry() {
    return state.maybeWhen(
      data: (entries) => entries.isNotEmpty ? entries.first : null,
      orElse: () => null,
    );
  }

  List<ProgressEntry> getWeightEntries() {
    return state.maybeWhen(
      data: (entries) => entries.where((entry) => entry.weight != null).toList(),
      orElse: () => [],
    );
  }
}

final progressEntriesProvider =
    StateNotifierProvider<ProgressEntriesNotifier, AsyncValue<List<ProgressEntry>>>(
  (ref) => ProgressEntriesNotifier(),
);