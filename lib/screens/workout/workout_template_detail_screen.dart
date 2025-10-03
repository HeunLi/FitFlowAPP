import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../models/workout_model.dart';
import '../../models/exercise_model.dart';
import '../../providers/workout_provider.dart';
import '../../providers/exercise_provider.dart';
import 'active_workout_screen.dart';

class WorkoutTemplateDetailScreen extends ConsumerWidget {
  final String templateId;

  const WorkoutTemplateDetailScreen({
    super.key,
    required this.templateId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final workoutAsync = ref.watch(workoutTemplateByIdProvider(templateId));

    return workoutAsync.when(
      data: (workout) {
        if (workout == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Workout Not Found')),
            body: const Center(
              child: Text('Workout template not found'),
            ),
          );
        }

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              // App Bar with Gradient Background
              SliverAppBar(
                expandedHeight: 200,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    workout.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      shadows: [
                        Shadow(
                          color: Colors.black54,
                          blurRadius: 2,
                          offset: Offset(1, 1),
                        ),
                      ],
                    ),
                  ),
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          _getWorkoutColor(workout.type),
                          _getWorkoutColor(workout.type).withOpacity(0.7),
                        ],
                      ),
                    ),
                    child: Stack(
                      children: [
                        Center(
                          child: Icon(
                            _getWorkoutTypeIcon(workout.type),
                            size: 80,
                            color: Colors.white.withOpacity(0.3),
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withOpacity(0.3),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Content
              SliverPadding(
                padding: const EdgeInsets.all(AppConstants.defaultPadding),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // Workout Info Cards
                    Row(
                      children: [
                        Expanded(
                          child: _InfoCard(
                            icon: Icons.timer,
                            label: 'Duration',
                            value: '${workout.estimatedDuration} min',
                          ),
                        ),
                        const SizedBox(width: AppConstants.defaultPadding),
                        Expanded(
                          child: _InfoCard(
                            icon: Icons.signal_cellular_alt,
                            label: 'Difficulty',
                            value: _formatDifficulty(workout.difficulty),
                            color: _getDifficultyColor(workout.difficulty),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppConstants.defaultPadding),

                    Row(
                      children: [
                        Expanded(
                          child: _InfoCard(
                            icon: Icons.fitness_center,
                            label: 'Exercises',
                            value: '${workout.exercises.length}',
                          ),
                        ),
                        const SizedBox(width: AppConstants.defaultPadding),
                        Expanded(
                          child: _InfoCard(
                            icon: Icons.local_fire_department,
                            label: 'Est. Calories',
                            value: '${(workout.estimatedDuration * 8).round()}',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppConstants.largePadding),

                    // Description
                    if (workout.description.isNotEmpty) ...[
                      _SectionCard(
                        title: 'Description',
                        icon: Icons.description,
                        child: Text(
                          workout.description,
                          style: theme.textTheme.bodyLarge,
                        ),
                      ),
                      const SizedBox(height: AppConstants.defaultPadding),
                    ],

                    // Equipment Required
                    if (workout.requiredEquipment.isNotEmpty) ...[
                      _SectionCard(
                        title: 'Equipment Required',
                        icon: Icons.fitness_center,
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: workout.requiredEquipment.map((equipment) {
                            return Chip(
                              label: Text(_formatEquipment(equipment)),
                              avatar: Icon(
                                _getEquipmentIcon(equipment),
                                size: 18,
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: AppConstants.defaultPadding),
                    ],

                    // Target Muscle Groups
                    if (workout.targetMuscles.isNotEmpty) ...[
                      _SectionCard(
                        title: 'Target Muscle Groups',
                        icon: Icons.accessibility_new,
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: workout.targetMuscles.map((muscleGroup) {
                            return Chip(
                              label: Text(_formatMuscleGroup(muscleGroup)),
                              backgroundColor: theme.colorScheme.primaryContainer,
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: AppConstants.defaultPadding),
                    ],

                    // Exercises List
                    _SectionCard(
                      title: 'Exercises',
                      icon: Icons.list_alt,
                      child: Column(
                        children: workout.exercises.asMap().entries.map((entry) {
                          final index = entry.key;
                          final exercise = entry.value;
                          return Container(
                            margin: EdgeInsets.only(
                              bottom: index < workout.exercises.length - 1 ? 12 : 0,
                            ),
                            child: Card(
                              margin: EdgeInsets.zero,
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: theme.colorScheme.primary,
                                  child: Text(
                                    '${index + 1}',
                                    style: TextStyle(
                                      color: theme.colorScheme.onPrimary,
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
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 4),
                                    Text(_formatWorkoutExercise(exercise)),
                                    if (exercise.notes?.isNotEmpty == true) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        exercise.notes!,
                                        style: TextStyle(
                                          color: theme.colorScheme.onSurface.withOpacity(0.6),
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                trailing: exercise.restTime != null
                                    ? Chip(
                                        label: Text('${exercise.restTime}s rest'),
                                        backgroundColor: theme.colorScheme.secondaryContainer,
                                      )
                                    : null,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    // Bottom padding for floating action button
                    const SizedBox(height: 100),
                  ]),
                ),
              ),
            ],
          ),

          // Floating Action Button
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => ActiveWorkoutScreen(template: workout),
                ),
              );
            },
            icon: const Icon(Icons.play_arrow),
            label: const Text('Start Workout'),
          ),
        );
      },
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Workout Template')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, stack) => Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(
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
                'Error loading workout template',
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

  Color _getWorkoutColor(WorkoutType type) {
    switch (type) {
      case WorkoutType.strength:
        return Colors.deepPurple;
      case WorkoutType.cardio:
        return Colors.red;
      case WorkoutType.hiit:
        return Colors.orange;
      case WorkoutType.flexibility:
        return Colors.teal;
      case WorkoutType.yoga:
        return Colors.purple;
      case WorkoutType.mixed:
        return Colors.indigo;
    }
  }

  IconData _getWorkoutTypeIcon(WorkoutType type) {
    switch (type) {
      case WorkoutType.strength:
        return Icons.fitness_center;
      case WorkoutType.cardio:
        return Icons.directions_run;
      case WorkoutType.hiit:
        return Icons.flash_on;
      case WorkoutType.flexibility:
        return Icons.self_improvement;
      case WorkoutType.yoga:
        return Icons.self_improvement;
      case WorkoutType.mixed:
        return Icons.apps;
    }
  }

  IconData _getEquipmentIcon(EquipmentType equipment) {
    switch (equipment) {
      case EquipmentType.none:
        return Icons.accessibility;
      case EquipmentType.dumbbells:
        return Icons.fitness_center;
      case EquipmentType.barbell:
        return Icons.fitness_center;
      case EquipmentType.kettlebell:
        return Icons.fitness_center;
      case EquipmentType.resistanceBand:
        return Icons.fitness_center;
      case EquipmentType.pullUpBar:
        return Icons.fitness_center;
      case EquipmentType.bench:
        return Icons.weekend;
      case EquipmentType.cable:
        return Icons.fitness_center;
      case EquipmentType.machine:
        return Icons.precision_manufacturing;
      case EquipmentType.cardioMachine:
        return Icons.directions_run;
      case EquipmentType.mat:
        return Icons.crop_landscape;
      case EquipmentType.ball:
        return Icons.sports_basketball;
      case EquipmentType.other:
        return Icons.help_outline;
    }
  }

  String _formatDifficulty(DifficultyLevel difficulty) {
    switch (difficulty) {
      case DifficultyLevel.beginner:
        return 'Beginner';
      case DifficultyLevel.intermediate:
        return 'Intermediate';
      case DifficultyLevel.advanced:
        return 'Advanced';
    }
  }

  String _formatMuscleGroup(MuscleGroup group) {
    switch (group) {
      case MuscleGroup.chest:
        return 'Chest';
      case MuscleGroup.back:
        return 'Back';
      case MuscleGroup.shoulders:
        return 'Shoulders';
      case MuscleGroup.biceps:
        return 'Biceps';
      case MuscleGroup.triceps:
        return 'Triceps';
      case MuscleGroup.forearms:
        return 'Forearms';
      case MuscleGroup.abs:
        return 'Abs';
      case MuscleGroup.obliques:
        return 'Obliques';
      case MuscleGroup.quadriceps:
        return 'Quadriceps';
      case MuscleGroup.hamstrings:
        return 'Hamstrings';
      case MuscleGroup.glutes:
        return 'Glutes';
      case MuscleGroup.calves:
        return 'Calves';
      case MuscleGroup.cardio:
        return 'Cardio';
      case MuscleGroup.fullBody:
        return 'Full Body';
    }
  }

  String _formatEquipment(EquipmentType equipment) {
    switch (equipment) {
      case EquipmentType.none:
        return 'Bodyweight';
      case EquipmentType.dumbbells:
        return 'Dumbbells';
      case EquipmentType.barbell:
        return 'Barbell';
      case EquipmentType.kettlebell:
        return 'Kettlebell';
      case EquipmentType.resistanceBand:
        return 'Resistance Band';
      case EquipmentType.pullUpBar:
        return 'Pull-up Bar';
      case EquipmentType.bench:
        return 'Bench';
      case EquipmentType.cable:
        return 'Cable';
      case EquipmentType.machine:
        return 'Machine';
      case EquipmentType.cardioMachine:
        return 'Cardio Machine';
      case EquipmentType.mat:
        return 'Mat';
      case EquipmentType.ball:
        return 'Ball';
      case EquipmentType.other:
        return 'Other';
    }
  }

  String _formatWorkoutExercise(WorkoutExercise exercise) {
    final parts = <String>[];

    if (exercise.sets != null) {
      parts.add('${exercise.sets} sets');
    }

    if (exercise.reps != null) {
      parts.add('${exercise.reps} reps');
    } else if (exercise.duration != null) {
      final minutes = exercise.duration! ~/ 60;
      final seconds = exercise.duration! % 60;
      if (minutes > 0) {
        parts.add('${minutes}:${seconds.toString().padLeft(2, '0')}');
      } else {
        parts.add('${seconds}s');
      }
    }

    if (exercise.weight != null) {
      parts.add('${exercise.weight}kg');
    }

    return parts.join(' • ');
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
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? color;

  const _InfoCard({
    required this.icon,
    required this.label,
    required this.value,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          children: [
            Icon(
              icon,
              color: color ?? theme.colorScheme.primary,
              size: 32,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  color: theme.colorScheme.primary,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.defaultPadding),
            child,
          ],
        ),
      ),
    );
  }
}