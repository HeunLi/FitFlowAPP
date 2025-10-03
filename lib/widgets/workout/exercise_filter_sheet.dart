import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../models/exercise_model.dart';
import '../../providers/exercise_provider.dart';

class ExerciseFilterSheet extends ConsumerWidget {
  const ExerciseFilterSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final filters = ref.watch(exerciseFiltersProvider);
    final mediaQuery = MediaQuery.of(context);

    return Container(
      height: mediaQuery.size.height * 0.8,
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
              Text(
                'Filter Exercises',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.defaultPadding),

          // Filter Content
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Exercise Type Filter
                  _FilterSection(
                    title: 'Exercise Type',
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: ExerciseType.values.map((type) {
                        final isSelected = filters.exerciseType == type;
                        return FilterChip(
                          label: Text(_formatExerciseType(type)),
                          selected: isSelected,
                          onSelected: (selected) {
                            ref.read(exerciseFiltersProvider.notifier).setExerciseType(
                              selected ? type : null,
                            );
                          },
                        );
                      }).toList(),
                    ),
                  ),

                  // Difficulty Filter
                  _FilterSection(
                    title: 'Difficulty Level',
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: DifficultyLevel.values.map((difficulty) {
                        final isSelected = filters.difficulty == difficulty;
                        return FilterChip(
                          label: Text(_formatDifficulty(difficulty)),
                          selected: isSelected,
                          onSelected: (selected) {
                            ref.read(exerciseFiltersProvider.notifier).setDifficulty(
                              selected ? difficulty : null,
                            );
                          },
                        );
                      }).toList(),
                    ),
                  ),

                  // Muscle Groups Filter
                  _FilterSection(
                    title: 'Muscle Groups',
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: MuscleGroup.values.map((muscleGroup) {
                        final isSelected = filters.muscleGroups.contains(muscleGroup);
                        return FilterChip(
                          label: Text(_formatMuscleGroup(muscleGroup)),
                          selected: isSelected,
                          onSelected: (selected) {
                            ref.read(exerciseFiltersProvider.notifier).toggleMuscleGroup(muscleGroup);
                          },
                        );
                      }).toList(),
                    ),
                  ),

                  // Equipment Filter
                  _FilterSection(
                    title: 'Equipment',
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: EquipmentType.values.map((equipment) {
                        final isSelected = filters.equipment.contains(equipment);
                        return FilterChip(
                          label: Text(_formatEquipment(equipment)),
                          selected: isSelected,
                          onSelected: (selected) {
                            ref.read(exerciseFiltersProvider.notifier).toggleEquipment(equipment);
                          },
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Action Buttons
          const SizedBox(height: AppConstants.defaultPadding),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    ref.read(exerciseFiltersProvider.notifier).clearAllFilters();
                  },
                  child: const Text('Clear All'),
                ),
              ),
              const SizedBox(width: AppConstants.defaultPadding),
              Expanded(
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Apply Filters'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatExerciseType(ExerciseType type) {
    switch (type) {
      case ExerciseType.strength:
        return 'Strength';
      case ExerciseType.cardio:
        return 'Cardio';
      case ExerciseType.flexibility:
        return 'Flexibility';
      case ExerciseType.balance:
        return 'Balance';
      case ExerciseType.sports:
        return 'Sports';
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
}

class _FilterSection extends StatelessWidget {
  final String title;
  final Widget child;

  const _FilterSection({
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppConstants.smallPadding),
        child,
        const SizedBox(height: AppConstants.largePadding),
      ],
    );
  }
}