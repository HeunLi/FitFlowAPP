import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_constants.dart';
import '../../models/exercise_model.dart';
import '../../models/personal_record_model.dart';
import '../../providers/exercise_provider.dart';
import '../../providers/personal_records_provider.dart';

class ExerciseDetailScreen extends ConsumerWidget {
  final String exerciseId;

  const ExerciseDetailScreen({
    super.key,
    required this.exerciseId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final exerciseAsync = ref.watch(exerciseByIdProvider(exerciseId));
    final favoriteExercises = ref.watch(favoriteExercisesProvider);

    return exerciseAsync.when(
      data: (exercise) {
        if (exercise == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Exercise Not Found')),
            body: const Center(
              child: Text('Exercise not found'),
            ),
          );
        }

        final isFavorite = favoriteExercises.contains(exercise.id);

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              // App Bar with Image
              SliverAppBar(
                expandedHeight: 250,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    exercise.name,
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
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          theme.colorScheme.primary,
                          theme.colorScheme.primary.withOpacity(0.7),
                        ],
                      ),
                    ),
                    child: Stack(
                      children: [
                        Center(
                          child: Icon(
                            _getExerciseTypeIcon(exercise.type),
                            size: 120,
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
                actions: [
                  IconButton(
                    onPressed: () {
                      ref.read(favoriteExercisesProvider.notifier).toggleFavorite(exercise.id);
                    },
                    icon: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: isFavorite ? Colors.red : Colors.white,
                    ),
                  ),
                ],
              ),

              // Content
              SliverPadding(
                padding: const EdgeInsets.all(AppConstants.defaultPadding),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // Exercise Info Cards
                    Row(
                      children: [
                        Expanded(
                          child: _InfoCard(
                            icon: Icons.fitness_center,
                            label: 'Type',
                            value: _formatExerciseType(exercise.type),
                          ),
                        ),
                        const SizedBox(width: AppConstants.defaultPadding),
                        Expanded(
                          child: _InfoCard(
                            icon: Icons.signal_cellular_alt,
                            label: 'Difficulty',
                            value: _formatDifficulty(exercise.difficulty),
                            color: _getDifficultyColor(exercise.difficulty),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppConstants.defaultPadding),

                    Row(
                      children: [
                        if (exercise.estimatedDuration != null)
                          Expanded(
                            child: _InfoCard(
                              icon: Icons.timer,
                              label: 'Duration',
                              value: '${exercise.estimatedDuration! ~/ 60}:${(exercise.estimatedDuration! % 60).toString().padLeft(2, '0')}',
                            ),
                          ),
                        if (exercise.estimatedDuration != null && exercise.caloriesPerMinute != null)
                          const SizedBox(width: AppConstants.defaultPadding),
                        if (exercise.caloriesPerMinute != null)
                          Expanded(
                            child: _InfoCard(
                              icon: Icons.local_fire_department,
                              label: 'Calories/min',
                              value: '${exercise.caloriesPerMinute!.toInt()}',
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppConstants.largePadding),

                    // Description
                    _SectionCard(
                      title: 'Description',
                      icon: Icons.description,
                      child: Text(
                        exercise.description,
                        style: theme.textTheme.bodyLarge,
                      ),
                    ),
                    const SizedBox(height: AppConstants.defaultPadding),

                    // Instructions
                    _SectionCard(
                      title: 'Instructions',
                      icon: Icons.list_alt,
                      child: Column(
                        children: exercise.instructions.asMap().entries.map((entry) {
                          final index = entry.key;
                          final instruction = entry.value;
                          return Padding(
                            padding: EdgeInsets.only(
                              bottom: index < exercise.instructions.length - 1 ? 12 : 0,
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.primary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${index + 1}',
                                      style: theme.textTheme.labelSmall?.copyWith(
                                        color: theme.colorScheme.onPrimary,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    instruction,
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: AppConstants.defaultPadding),

                    // Muscle Groups
                    _SectionCard(
                      title: 'Muscle Groups',
                      icon: Icons.accessibility_new,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (exercise.primaryMuscles.isNotEmpty) ...[
                            Text(
                              'Primary:',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              children: exercise.primaryMuscles.map((muscle) {
                                return Chip(
                                  label: Text(_formatMuscleGroup(muscle)),
                                  backgroundColor: theme.colorScheme.primaryContainer,
                                );
                              }).toList(),
                            ),
                            if (exercise.secondaryMuscles.isNotEmpty)
                              const SizedBox(height: AppConstants.defaultPadding),
                          ],

                          if (exercise.secondaryMuscles.isNotEmpty) ...[
                            Text(
                              'Secondary:',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              children: exercise.secondaryMuscles.map((muscle) {
                                return Chip(
                                  label: Text(_formatMuscleGroup(muscle)),
                                  backgroundColor: theme.colorScheme.secondaryContainer,
                                );
                              }).toList(),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppConstants.defaultPadding),

                    // Equipment
                    _SectionCard(
                      title: 'Equipment',
                      icon: Icons.fitness_center,
                      child: exercise.equipment.isEmpty || exercise.equipment.first == EquipmentType.none
                          ? Text(
                              'No equipment needed - bodyweight exercise',
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: Colors.green,
                                fontWeight: FontWeight.w500,
                              ),
                            )
                          : Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              children: exercise.equipment.map((equipment) {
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

                    // Personal Records
                    Consumer(
                      builder: (context, ref, child) {
                        final exerciseRecords = ref.watch(exerciseRecordsProvider(exercise.id));

                        if (exerciseRecords == null || !exerciseRecords.hasAnyRecord) {
                          return const SizedBox.shrink();
                        }

                        return _SectionCard(
                          title: 'Personal Records',
                          icon: Icons.emoji_events,
                          child: Column(
                            children: exerciseRecords.allRecords.map((record) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Row(
                                  children: [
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
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _getRecordColor(record.type),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        _formatRecordValue(record),
                                        style: theme.textTheme.titleSmall?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        );
                      },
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
            onPressed: null, // Disabled until feature is implemented
            icon: const Icon(Icons.add),
            label: const Text('Add to Workout'),
          ),
        );
      },
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Exercise')),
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
                'Error loading exercise',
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

  IconData _getExerciseTypeIcon(ExerciseType type) {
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

  String _formatExerciseType(ExerciseType type) {
    return type.name[0].toUpperCase() + type.name.substring(1);
  }

  String _formatDifficulty(DifficultyLevel difficulty) {
    return difficulty.name[0].toUpperCase() + difficulty.name.substring(1);
  }

  String _formatMuscleGroup(MuscleGroup group) {
    switch (group) {
      case MuscleGroup.fullBody:
        return 'Full Body';
      default:
        return group.name[0].toUpperCase() + group.name.substring(1);
    }
  }

  String _formatEquipment(EquipmentType equipment) {
    switch (equipment) {
      case EquipmentType.none:
        return 'Bodyweight';
      case EquipmentType.pullUpBar:
        return 'Pull-up Bar';
      case EquipmentType.resistanceBand:
        return 'Resistance Band';
      case EquipmentType.cardioMachine:
        return 'Cardio Machine';
      default:
        return equipment.name[0].toUpperCase() + equipment.name.substring(1);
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

  // Personal Record helpers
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