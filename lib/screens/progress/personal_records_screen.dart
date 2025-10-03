import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_constants.dart';
import '../../models/personal_record_model.dart';
import '../../models/exercise_model.dart';
import '../../providers/personal_records_provider.dart';
import '../../providers/exercise_provider.dart';
import '../workout/exercise_detail_screen.dart';

class PersonalRecordsScreen extends ConsumerStatefulWidget {
  const PersonalRecordsScreen({super.key});

  @override
  ConsumerState<PersonalRecordsScreen> createState() => _PersonalRecordsScreenState();
}

class _PersonalRecordsScreenState extends ConsumerState<PersonalRecordsScreen> {
  RecordType? _selectedRecordType;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final recordsAsync = ref.watch(personalRecordsProvider);
    final exercisesAsync = ref.watch(exercisesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Personal Records'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.read(personalRecordsProvider.notifier).refresh();
            },
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter chips
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilterChip(
                    label: const Text('All'),
                    selected: _selectedRecordType == null,
                    onSelected: (selected) {
                      setState(() {
                        _selectedRecordType = null;
                      });
                    },
                  ),
                  const SizedBox(width: 8),
                  ...RecordType.values.map((type) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(_formatRecordType(type)),
                        selected: _selectedRecordType == type,
                        onSelected: (selected) {
                          setState(() {
                            _selectedRecordType = selected ? type : null;
                          });
                        },
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),

          // Records list
          Expanded(
            child: recordsAsync.when(
              data: (records) {
                if (records.isEmpty) {
                  return _buildEmptyState(theme);
                }

                // Filter records by type if selected
                final filteredRecords = _selectedRecordType == null
                    ? records
                    : records.where((r) => r.type == _selectedRecordType).toList();

                if (filteredRecords.isEmpty) {
                  return _buildEmptyState(theme, isFiltered: true);
                }

                // Group records by exercise
                final recordsByExercise = <String, List<PersonalRecord>>{};
                for (final record in filteredRecords) {
                  recordsByExercise.putIfAbsent(record.exerciseId, () => []).add(record);
                }

                return exercisesAsync.when(
                  data: (exercises) {
                    return ListView.builder(
                      padding: const EdgeInsets.all(AppConstants.defaultPadding),
                      itemCount: recordsByExercise.length,
                      itemBuilder: (context, index) {
                        final exerciseId = recordsByExercise.keys.elementAt(index);
                        final exerciseRecords = recordsByExercise[exerciseId]!;
                        final exercise = exercises.firstWhere(
                          (e) => e.id == exerciseId,
                          orElse: () => ExerciseModel(
                            id: exerciseId,
                            name: 'Unknown Exercise',
                            description: '',
                            instructions: [],
                            type: ExerciseType.strength,
                            difficulty: DifficultyLevel.beginner,
                            primaryMuscles: [],
                            secondaryMuscles: [],
                            equipment: [],
                            createdAt: DateTime.now(),
                            updatedAt: DateTime.now(),
                          ),
                        );

                        return _buildExerciseRecordCard(
                          theme,
                          exercise,
                          exerciseRecords,
                        );
                      },
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (_, __) => _buildEmptyState(theme),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 64,
                      color: theme.colorScheme.error,
                    ),
                    const SizedBox(height: AppConstants.defaultPadding),
                    Text(
                      'Error loading records',
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppConstants.smallPadding),
                    Text(
                      error.toString(),
                      style: theme.textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme, {bool isFiltered = false}) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.emoji_events,
            size: 120,
            color: theme.colorScheme.primary.withOpacity(0.3),
          ),
          const SizedBox(height: AppConstants.largePadding),
          Text(
            isFiltered ? 'No Records Found' : 'No Personal Records Yet',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppConstants.defaultPadding),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 48),
            child: Text(
              isFiltered
                  ? 'Try selecting a different record type filter.'
                  : 'Complete workouts to start tracking your personal bests!',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExerciseRecordCard(
    ThemeData theme,
    ExerciseModel exercise,
    List<PersonalRecord> records,
  ) {
    // Sort records by type
    records.sort((a, b) => a.type.index.compareTo(b.type.index));

    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.defaultPadding),
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => ExerciseDetailScreen(exerciseId: exercise.id),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Exercise header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      _getExerciseIcon(exercise.type),
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: AppConstants.defaultPadding),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          exercise.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${records.length} record${records.length > 1 ? 's' : ''}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface.withOpacity(0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: theme.colorScheme.onSurface.withOpacity(0.4),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.defaultPadding),
              const Divider(),
              const SizedBox(height: AppConstants.smallPadding),

              // Records
              ...records.map((record) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppConstants.smallPadding),
                  child: _buildRecordRow(theme, record),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecordRow(ThemeData theme, PersonalRecord record) {
    return Row(
      children: [
        // Record type icon
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _getRecordColor(record.type).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            _getRecordIcon(record.type),
            size: 20,
            color: _getRecordColor(record.type),
          ),
        ),
        const SizedBox(width: 12),

        // Record details
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _formatRecordType(record.type),
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                DateFormat('MMM d, y').format(record.achievedDate),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
            ],
          ),
        ),

        // Record value
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: _getRecordColor(record.type).withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: _getRecordColor(record.type).withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Text(
            _formatRecordValue(record),
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: _getRecordColor(record.type),
            ),
          ),
        ),
      ],
    );
  }

  String _formatRecordType(RecordType type) {
    switch (type) {
      case RecordType.maxWeight:
        return 'Max Weight';
      case RecordType.maxReps:
        return 'Max Reps';
      case RecordType.maxVolume:
        return 'Max Volume';
      case RecordType.longestTime:
        return 'Longest Time';
      case RecordType.fastestTime:
        return 'Fastest Time';
    }
  }

  String _formatRecordValue(PersonalRecord record) {
    switch (record.type) {
      case RecordType.maxWeight:
        return '${record.value.toStringAsFixed(1)} kg';
      case RecordType.maxReps:
        return '${record.value.toInt()} reps';
      case RecordType.maxVolume:
        return '${record.value.toStringAsFixed(0)} kg';
      case RecordType.longestTime:
      case RecordType.fastestTime:
        final seconds = record.value.toInt();
        final minutes = seconds ~/ 60;
        final remainingSeconds = seconds % 60;
        if (minutes > 0) {
          return '${minutes}m ${remainingSeconds}s';
        }
        return '${seconds}s';
    }
  }

  IconData _getRecordIcon(RecordType type) {
    switch (type) {
      case RecordType.maxWeight:
        return Icons.fitness_center;
      case RecordType.maxReps:
        return Icons.repeat;
      case RecordType.maxVolume:
        return Icons.analytics;
      case RecordType.longestTime:
        return Icons.timer;
      case RecordType.fastestTime:
        return Icons.speed;
    }
  }

  Color _getRecordColor(RecordType type) {
    switch (type) {
      case RecordType.maxWeight:
        return Colors.red;
      case RecordType.maxReps:
        return Colors.blue;
      case RecordType.maxVolume:
        return Colors.purple;
      case RecordType.longestTime:
        return Colors.orange;
      case RecordType.fastestTime:
        return Colors.green;
    }
  }

  IconData _getExerciseIcon(ExerciseType type) {
    switch (type) {
      case ExerciseType.strength:
        return Icons.fitness_center;
      case ExerciseType.cardio:
        return Icons.directions_run;
      case ExerciseType.flexibility:
        return Icons.self_improvement;
      case ExerciseType.balance:
        return Icons.balance;
      case ExerciseType.sports:
        return Icons.sports;
    }
  }
}
