import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../models/workout_session_model.dart';
import '../../models/exercise_model.dart';
import '../../providers/workout_session_provider.dart';
import '../../providers/exercise_provider.dart';

class WorkoutHistoryScreen extends ConsumerStatefulWidget {
  const WorkoutHistoryScreen({super.key});

  @override
  ConsumerState<WorkoutHistoryScreen> createState() => _WorkoutHistoryScreenState();
}

class _WorkoutHistoryScreenState extends ConsumerState<WorkoutHistoryScreen> {
  String _selectedFilter = 'all'; // all, thisWeek, thisMonth, thisYear

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final workoutSessionsAsync = ref.watch(workoutSessionsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Workout History'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              setState(() {
                _selectedFilter = value;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'all',
                child: Text('All Time'),
              ),
              const PopupMenuItem(
                value: 'thisWeek',
                child: Text('This Week'),
              ),
              const PopupMenuItem(
                value: 'thisMonth',
                child: Text('This Month'),
              ),
              const PopupMenuItem(
                value: 'thisYear',
                child: Text('This Year'),
              ),
            ],
            icon: const Icon(Icons.filter_list),
          ),
        ],
      ),
      body: workoutSessionsAsync.when(
        data: (sessions) {
          final filteredSessions = _filterSessions(sessions);

          if (filteredSessions.isEmpty) {
            return _buildEmptyState(theme);
          }

          return Column(
            children: [
              // Stats Summary
              _buildStatsSection(theme, filteredSessions),

              // Workout Sessions List
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(AppConstants.defaultPadding),
                  itemCount: filteredSessions.length,
                  itemBuilder: (context, index) {
                    final session = filteredSessions[index];
                    return _WorkoutSessionCard(
                      session: session,
                      onTap: () => _showSessionDetail(context, session),
                    );
                  },
                ),
              ),
            ],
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
                'Error loading workout history',
                style: theme.textTheme.headlineSmall,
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
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history,
            size: 64,
            color: theme.colorScheme.onSurface.withOpacity(0.5),
          ),
          const SizedBox(height: AppConstants.defaultPadding),
          Text(
            'No workout history',
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: AppConstants.smallPadding),
          Text(
            'Start your first workout to see your history here',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.7),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection(ThemeData theme, List<WorkoutSession> sessions) {
    if (sessions.isEmpty) return const SizedBox.shrink();

    final totalWorkouts = sessions.length;
    final totalDuration = sessions.fold(
      0,
      (sum, session) => sum + (session.actualDuration ?? 0),
    );
    final totalCalories = sessions.fold(
      0.0,
      (sum, session) => sum + (session.caloriesBurned ?? 0),
    );
    final averageDurationMinutes = totalDuration / totalWorkouts;

    return Container(
      margin: const EdgeInsets.all(AppConstants.defaultPadding),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _getFilterTitle(),
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppConstants.defaultPadding),
              Row(
                children: [
                  Expanded(
                    child: _StatItem(
                      icon: Icons.fitness_center,
                      label: 'Workouts',
                      value: totalWorkouts.toString(),
                      color: Colors.blue,
                    ),
                  ),
                  Expanded(
                    child: _StatItem(
                      icon: Icons.timer,
                      label: 'Total Time',
                      value: '${totalDuration}min',
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.smallPadding),
              Row(
                children: [
                  Expanded(
                    child: _StatItem(
                      icon: Icons.local_fire_department,
                      label: 'Calories',
                      value: totalCalories.round().toString(),
                      color: Colors.orange,
                    ),
                  ),
                  Expanded(
                    child: _StatItem(
                      icon: Icons.schedule,
                      label: 'Avg Duration',
                      value: '${averageDurationMinutes.round()}min',
                      color: Colors.purple,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getFilterTitle() {
    switch (_selectedFilter) {
      case 'thisWeek':
        return 'This Week';
      case 'thisMonth':
        return 'This Month';
      case 'thisYear':
        return 'This Year';
      default:
        return 'All Time Stats';
    }
  }

  List<WorkoutSession> _filterSessions(List<WorkoutSession> sessions) {
    final now = DateTime.now();

    switch (_selectedFilter) {
      case 'thisWeek':
        final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
        return sessions.where((session) {
          final sessionDate = session.startedAt ?? session.scheduledAt;
          return sessionDate.isAfter(startOfWeek);
        }).toList();

      case 'thisMonth':
        final startOfMonth = DateTime(now.year, now.month, 1);
        return sessions.where((session) {
          final sessionDate = session.startedAt ?? session.scheduledAt;
          return sessionDate.isAfter(startOfMonth);
        }).toList();

      case 'thisYear':
        final startOfYear = DateTime(now.year, 1, 1);
        return sessions.where((session) {
          final sessionDate = session.startedAt ?? session.scheduledAt;
          return sessionDate.isAfter(startOfYear);
        }).toList();

      default:
        return sessions;
    }
  }

  void _showSessionDetail(BuildContext context, WorkoutSession session) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => _WorkoutSessionDetailSheet(session: session),
    );
  }

}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Icon(
          icon,
          color: color,
          size: 24,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.7),
          ),
        ),
      ],
    );
  }
}

class _WorkoutSessionCard extends StatelessWidget {
  final WorkoutSession session;
  final VoidCallback onTap;

  const _WorkoutSessionCard({
    required this.session,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.defaultPadding),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      session.workoutName,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Text(
                    _formatDate(session.startedAt ?? session.scheduledAt),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.smallPadding),

              Row(
                children: [
                  Icon(
                    Icons.timer,
                    size: 16,
                    color: theme.colorScheme.onSurface.withOpacity(0.6),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    session.actualDuration != null ? '${session.actualDuration}min' : 'N/A',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(width: AppConstants.defaultPadding),
                  Icon(
                    Icons.fitness_center,
                    size: 16,
                    color: theme.colorScheme.onSurface.withOpacity(0.6),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${session.exercises.length} exercises',
                    style: theme.textTheme.bodySmall,
                  ),
                  if (session.caloriesBurned != null) ...[
                    const SizedBox(width: AppConstants.defaultPadding),
                    Icon(
                      Icons.local_fire_department,
                      size: 16,
                      color: Colors.orange,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${session.caloriesBurned} cal',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.orange[700],
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date).inDays;

    if (difference == 0) {
      return 'Today';
    } else if (difference == 1) {
      return 'Yesterday';
    } else if (difference < 7) {
      return '${difference} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

}

class _WorkoutSessionDetailSheet extends StatelessWidget {
  final WorkoutSession session;

  const _WorkoutSessionDetailSheet({required this.session});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mediaQuery = MediaQuery.of(context);

    return Container(
      height: mediaQuery.size.height * 0.7,
      padding: EdgeInsets.only(
        left: AppConstants.defaultPadding,
        right: AppConstants.defaultPadding,
        top: AppConstants.defaultPadding,
        bottom: mediaQuery.viewInsets.bottom + AppConstants.defaultPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Expanded(
                child: Text(
                  session.workoutName,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.smallPadding),

          // Session Info
          Text(
            _formatDetailedDate(session.startedAt ?? session.scheduledAt),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: AppConstants.defaultPadding),

          // Stats Row
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.defaultPadding),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _DetailStatItem(
                    icon: Icons.timer,
                    label: 'Duration',
                    value: session.actualDuration != null ? '${session.actualDuration}min' : 'N/A',
                  ),
                  _DetailStatItem(
                    icon: Icons.fitness_center,
                    label: 'Exercises',
                    value: '${session.exercises.length}',
                  ),
                  if (session.caloriesBurned != null)
                    _DetailStatItem(
                      icon: Icons.local_fire_department,
                      label: 'Calories',
                      value: '${session.caloriesBurned}',
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppConstants.defaultPadding),

          // Exercise List
          Text(
            'Exercises Performed',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppConstants.smallPadding),

          Expanded(
            child: ListView.builder(
              itemCount: session.exercises.length,
              itemBuilder: (context, index) {
                final exercise = session.exercises[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: theme.colorScheme.primaryContainer,
                      child: Text(
                        '${index + 1}',
                        style: TextStyle(
                          color: theme.colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Consumer(
                      builder: (context, ref, child) {
                        final exercisesAsync = ref.watch(exercisesProvider);
                        return exercisesAsync.when(
                          data: (exercises) {
                            final exerciseModel = exercises.firstWhere(
                              (ex) => ex.id == exercise.exerciseId,
                              orElse: () => ExerciseModel(
                                id: exercise.exerciseId,
                                name: exercise.exerciseId,
                                description: '',
                                instructions: [],
                                primaryMuscles: [],
                                secondaryMuscles: [],
                                type: ExerciseType.strength,
                                equipment: [],
                                difficulty: DifficultyLevel.beginner,
                                createdAt: DateTime.now(),
                                updatedAt: DateTime.now(),
                              ),
                            );
                            return Text(
                              exerciseModel.name,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            );
                          },
                          loading: () => Text(
                            exercise.exerciseId,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          error: (_, __) => Text(
                            exercise.exerciseId,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        );
                      },
                    ),
                    subtitle: Text(_formatSessionExerciseData(exercise)),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _formatDetailedDate(DateTime date) {
    final weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

    final weekday = weekdays[date.weekday - 1];
    final month = months[date.month - 1];
    final hour = date.hour;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);

    return '$weekday, $month ${date.day}, ${date.year} at $displayHour:$minute $period';
  }


  String _formatSessionExerciseData(SessionExercise exercise) {
    final parts = <String>[];

    // Count completed sets
    final completedSets = exercise.sets.where((set) => set.isCompleted).length;
    parts.add('${completedSets}/${exercise.sets.length} sets');

    // Get average reps if available
    final repsValues = exercise.sets.where((set) => set.reps != null).map((set) => set.reps!);
    if (repsValues.isNotEmpty) {
      final avgReps = repsValues.reduce((a, b) => a + b) / repsValues.length;
      parts.add('${avgReps.round()} reps avg');
    }

    // Get max weight if available
    final weightValues = exercise.sets.where((set) => set.weight != null).map((set) => set.weight!);
    if (weightValues.isNotEmpty) {
      final maxWeight = weightValues.reduce((a, b) => a > b ? a : b);
      parts.add('${maxWeight.toStringAsFixed(1)}kg max');
    }

    return parts.join(' • ');
  }
}

class _DetailStatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailStatItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Icon(
          icon,
          color: theme.colorScheme.primary,
          size: 24,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.7),
          ),
        ),
      ],
    );
  }
}