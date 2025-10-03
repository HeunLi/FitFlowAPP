import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../models/workout_model.dart';
import '../../models/exercise_model.dart';
import '../../providers/custom_workout_provider.dart';
import 'exercise_library_screen.dart';
import 'workout_templates_screen.dart';
import 'workout_history_screen.dart';
import 'active_workout_screen.dart';
import 'custom_workout_builder_screen.dart';

class WorkoutTab extends ConsumerWidget {
  const WorkoutTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Workouts'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const WorkoutHistoryScreen(),
                ),
              );
            },
            icon: const Icon(Icons.history),
            tooltip: 'Workout History',
          ),
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const CustomWorkoutBuilderScreen(),
                ),
              );
            },
            icon: const Icon(Icons.add),
            tooltip: 'Create Workout',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Section
            Text(
              'Ready to Workout?',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppConstants.smallPadding),
            Text(
              'Choose from our exercise library or start a quick workout.',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: AppConstants.largePadding),

            // Quick Actions Grid
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // Calculate available height for each row
                  final availableHeight = constraints.maxHeight - AppConstants.defaultPadding;
                  final cardHeight = (availableHeight - AppConstants.defaultPadding) / 2; // 2 rows
                  final cardWidth = (constraints.maxWidth - AppConstants.defaultPadding) / 2; // 2 columns
                  final aspectRatio = cardWidth / cardHeight;

                  return GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: AppConstants.defaultPadding,
                    mainAxisSpacing: AppConstants.defaultPadding,
                    childAspectRatio: aspectRatio,
                    padding: const EdgeInsets.only(bottom: AppConstants.defaultPadding),
                    children: [
                      _WorkoutActionCard(
                        icon: Icons.library_books,
                        title: 'Exercise Library',
                        subtitle: 'Browse exercises',
                        color: Colors.blue,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const ExerciseLibraryScreen(),
                            ),
                          );
                        },
                      ),

                      _WorkoutActionCard(
                        icon: Icons.assignment,
                        title: 'Workout Templates',
                        subtitle: 'Pre-built workouts',
                        color: Colors.green,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const WorkoutTemplatesScreen(),
                            ),
                          );
                        },
                      ),

                      _WorkoutActionCard(
                        icon: Icons.play_arrow,
                        title: 'Quick Start',
                        subtitle: 'Start working out',
                        color: Colors.orange,
                        onTap: () {
                          _startQuickWorkout(context);
                        },
                      ),

                      _WorkoutActionCard(
                        icon: Icons.fitness_center,
                        title: 'Your Workouts',
                        subtitle: 'Custom routines',
                        color: Colors.purple,
                        onTap: () {
                          _showYourWorkoutsScreen(context);
                        },
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _startQuickWorkout(BuildContext context) {
    final quickWorkout = _createQuickWorkoutTemplate();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ActiveWorkoutScreen(template: quickWorkout),
      ),
    );
  }

  WorkoutTemplate _createQuickWorkoutTemplate() {
    return WorkoutTemplate(
      id: 'quick_start',
      name: 'Quick Start Bodyweight',
      description: 'A quick 10-minute bodyweight workout to get you moving',
      type: WorkoutType.mixed,
      exercises: [
        WorkoutExercise(
          exerciseId: 'Jumping Jacks',
          sets: 1,
          reps: null,
          weight: null,
          duration: 30,
          restTime: 15,
          notes: 'Keep a steady pace',
          order: 1,
        ),
        WorkoutExercise(
          exerciseId: 'Push-ups',
          sets: 2,
          reps: 10,
          weight: null,
          duration: null,
          restTime: 30,
          notes: 'Modify on knees if needed',
          order: 2,
        ),
        WorkoutExercise(
          exerciseId: 'Bodyweight Squats',
          sets: 2,
          reps: 15,
          weight: null,
          duration: null,
          restTime: 30,
          notes: 'Keep knees behind toes',
          order: 3,
        ),
        WorkoutExercise(
          exerciseId: 'Plank Hold',
          sets: 2,
          reps: null,
          weight: null,
          duration: 30,
          restTime: 30,
          notes: 'Keep core tight',
          order: 4,
        ),
        WorkoutExercise(
          exerciseId: 'Mountain Climbers',
          sets: 2,
          reps: null,
          weight: null,
          duration: 20,
          restTime: 15,
          notes: 'High knees, quick tempo',
          order: 5,
        ),
      ],
      difficulty: DifficultyLevel.beginner,
      estimatedDuration: 10,
      targetMuscles: [
        MuscleGroup.fullBody,
        MuscleGroup.cardio,
      ],
      requiredEquipment: [EquipmentType.none],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  void _showYourWorkoutsScreen(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const YourWorkoutsScreen(),
      ),
    );
  }
}

// Your Workouts screen showing custom workout routines
class YourWorkoutsScreen extends ConsumerWidget {
  const YourWorkoutsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final customWorkoutsState = ref.watch(customWorkoutProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Workouts'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const CustomWorkoutBuilderScreen(),
                ),
              );
            },
            icon: const Icon(Icons.add),
            tooltip: 'Create Custom Workout',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          children: [
            // Header Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppConstants.defaultPadding),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.purple[400]!, Colors.purple[600]!],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.fitness_center,
                    size: 48,
                    color: Colors.white,
                  ),
                  const SizedBox(height: AppConstants.smallPadding),
                  Text(
                    'Your Custom Workouts',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: AppConstants.smallPadding),
                  Text(
                    '${customWorkoutsState.workouts.length} custom workout${customWorkoutsState.workouts.length == 1 ? '' : 's'} created',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withOpacity(0.9),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.largePadding),

            // Content
            Expanded(
              child: customWorkoutsState.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : customWorkoutsState.workouts.isEmpty
                      ? _buildEmptyState(context, theme)
                      : _buildWorkoutsList(context, theme, customWorkoutsState.workouts),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, ThemeData theme) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.add_circle_outline,
          size: 64,
          color: theme.colorScheme.onSurface.withOpacity(0.5),
        ),
        const SizedBox(height: AppConstants.defaultPadding),
        Text(
          'No Custom Workouts Yet',
          style: theme.textTheme.headlineSmall,
        ),
        const SizedBox(height: AppConstants.smallPadding),
        Text(
          'Create your first custom workout routine tailored to your fitness goals',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.7),
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppConstants.largePadding),
        FilledButton.icon(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const CustomWorkoutBuilderScreen(),
              ),
            );
          },
          icon: const Icon(Icons.add),
          label: const Text('Create Your First Workout'),
        ),
        const SizedBox(height: AppConstants.defaultPadding),
        OutlinedButton.icon(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const WorkoutTemplatesScreen(),
              ),
            );
          },
          icon: const Icon(Icons.copy),
          label: const Text('Copy from Templates'),
        ),
      ],
    );
  }

  Widget _buildWorkoutsList(BuildContext context, ThemeData theme, List<WorkoutTemplate> workouts) {
    return ListView.builder(
      itemCount: workouts.length,
      itemBuilder: (context, index) {
        final workout = workouts[index];
        return _CustomWorkoutCard(
          workout: workout,
          onTap: () => _startWorkout(context, workout),
          onEdit: () => _editWorkout(context, workout),
          onDelete: () => _deleteWorkout(context, workout),
        );
      },
    );
  }

  void _startWorkout(BuildContext context, WorkoutTemplate workout) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ActiveWorkoutScreen(template: workout),
      ),
    );
  }

  void _editWorkout(BuildContext context, WorkoutTemplate workout) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CustomWorkoutBuilderScreen(editingWorkout: workout),
      ),
    );
  }

  void _deleteWorkout(BuildContext context, WorkoutTemplate workout) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Workout'),
        content: Text('Are you sure you want to delete "${workout.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          Consumer(
            builder: (context, ref, child) {
              return TextButton(
                onPressed: () async {
                  Navigator.of(context).pop();

                  await ref.read(customWorkoutProvider.notifier).deleteWorkout(workout.id);
                  // Deletion result is reflected in the UI automatically through provider updates
                },
                child: const Text('Delete'),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _CustomWorkoutCard extends StatelessWidget {
  final WorkoutTemplate workout;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CustomWorkoutCard({
    required this.workout,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.defaultPadding),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                _getWorkoutTypeColor(workout.type).withOpacity(0.1),
                _getWorkoutTypeColor(workout.type).withOpacity(0.05),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          workout.name,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (workout.description.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            workout.description,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurface.withOpacity(0.7),
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      switch (value) {
                        case 'edit':
                          onEdit();
                          break;
                        case 'delete':
                          onDelete();
                          break;
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit),
                            SizedBox(width: 8),
                            Text('Edit'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Delete', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.defaultPadding),

              // Workout info row
              Row(
                children: [
                  _InfoChip(
                    icon: Icons.timer,
                    label: '${workout.estimatedDuration}min',
                    color: Colors.blue,
                  ),
                  const SizedBox(width: 8),
                  _InfoChip(
                    icon: Icons.fitness_center,
                    label: '${workout.exercises.length} exercises',
                    color: Colors.green,
                  ),
                  const SizedBox(width: 8),
                  _InfoChip(
                    icon: Icons.signal_cellular_alt,
                    label: _formatDifficulty(workout.difficulty),
                    color: _getDifficultyColor(workout.difficulty),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getWorkoutTypeColor(WorkoutType type) {
    switch (type) {
      case WorkoutType.strength:
        return Colors.blue;
      case WorkoutType.cardio:
        return Colors.red;
      case WorkoutType.hiit:
        return Colors.orange;
      case WorkoutType.flexibility:
        return Colors.green;
      case WorkoutType.mixed:
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  Color _getDifficultyColor(DifficultyLevel difficulty) {
    switch (difficulty) {
      case DifficultyLevel.beginner:
        return Colors.green;
      case DifficultyLevel.intermediate:
        return Colors.orange;
      case DifficultyLevel.advanced:
        return Colors.red;
    }
  }

  String _formatDifficulty(DifficultyLevel difficulty) {
    return difficulty.name[0].toUpperCase() + difficulty.name.substring(1);
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 12,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _WorkoutActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _WorkoutActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                color.withOpacity(0.1),
                color.withOpacity(0.05),
              ],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 28,
                ),
              ),
              const SizedBox(height: AppConstants.defaultPadding),
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppConstants.smallPadding),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.7),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}