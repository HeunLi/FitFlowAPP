import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../models/exercise_model.dart';
import '../../providers/exercise_provider.dart';
import '../../widgets/workout/exercise_filter_sheet.dart';

class ExerciseSelectionScreen extends ConsumerStatefulWidget {
  final Function(String) onExerciseSelected;

  const ExerciseSelectionScreen({
    super.key,
    required this.onExerciseSelected,
  });

  @override
  ConsumerState<ExerciseSelectionScreen> createState() => _ExerciseSelectionScreenState();
}

class _ExerciseSelectionScreenState extends ConsumerState<ExerciseSelectionScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final exercisesAsync = ref.watch(exercisesProvider);
    final exerciseFilters = ref.watch(exerciseFiltersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Exercise'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            child: Row(
              children: [
                Expanded(
                  child: SearchBar(
                    controller: _searchController,
                    hintText: 'Search exercises...',
                    leading: const Icon(Icons.search),
                    onChanged: (value) {
                      setState(() => _searchQuery = value);
                    },
                    trailing: _searchQuery.isNotEmpty
                        ? [
                            IconButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                              icon: const Icon(Icons.clear),
                            ),
                          ]
                        : null,
                  ),
                ),
                const SizedBox(width: AppConstants.smallPadding),
                IconButton(
                  onPressed: () => _showFilterSheet(context),
                  icon: Badge(
                    isLabelVisible: exerciseFilters.hasActiveFilters,
                    child: const Icon(Icons.filter_list),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: exercisesAsync.when(
        data: (exercises) {
          final filteredExercises = _filterExercises(exercises, exerciseFilters);

          if (filteredExercises.isEmpty) {
            return _buildEmptyState(theme);
          }

          return ListView.builder(
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            itemCount: filteredExercises.length,
            itemBuilder: (context, index) {
              final exercise = filteredExercises[index];
              return _ExerciseSelectionCard(
                exercise: exercise,
                onSelected: () {
                  widget.onExerciseSelected(exercise.id);
                  Navigator.of(context).pop();
                },
              );
            },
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
                'Error loading exercises',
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

  List<ExerciseModel> _filterExercises(List<ExerciseModel> exercises, ExerciseFilters filters) {
    return exercises.where((exercise) {
      // Search query filter
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        if (!exercise.name.toLowerCase().contains(query) &&
            !exercise.instructions.any((instruction) => instruction.toLowerCase().contains(query))) {
          return false;
        }
      }

      // Type filter
      if (filters.exerciseType != null && filters.exerciseType != exercise.type) {
        return false;
      }

      // Difficulty filter
      if (filters.difficulty != null && filters.difficulty != exercise.difficulty) {
        return false;
      }

      // Muscle group filter
      if (filters.muscleGroups.isNotEmpty) {
        final hasMatchingMuscle = filters.muscleGroups.any((group) =>
            exercise.primaryMuscles.contains(group) || exercise.secondaryMuscles.contains(group));
        if (!hasMatchingMuscle) {
          return false;
        }
      }

      // Equipment filter
      if (filters.equipment.isNotEmpty) {
        final hasMatchingEquipment = filters.equipment.any((equipment) =>
            exercise.equipment.contains(equipment));
        if (!hasMatchingEquipment) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 64,
            color: theme.colorScheme.onSurface.withOpacity(0.5),
          ),
          const SizedBox(height: AppConstants.defaultPadding),
          Text(
            'No exercises found',
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: AppConstants.smallPadding),
          Text(
            'Try adjusting your search or filters',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => const ExerciseFilterSheet(),
    );
  }
}

class _ExerciseSelectionCard extends ConsumerWidget {
  final ExerciseModel exercise;
  final VoidCallback onSelected;

  const _ExerciseSelectionCard({
    required this.exercise,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: AppConstants.defaultPadding),
      child: InkWell(
        onTap: onSelected,
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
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
                          exercise.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          exercise.instructions.isNotEmpty
                              ? exercise.instructions.first
                              : 'No description available',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface.withOpacity(0.7),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppConstants.defaultPadding),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _getDifficultyColor(exercise.difficulty).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      _getExerciseTypeIcon(exercise.type),
                      color: _getDifficultyColor(exercise.difficulty),
                      size: 24,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.defaultPadding),

              // Exercise metadata
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  _MetadataChip(
                    icon: Icons.signal_cellular_alt,
                    label: _formatDifficulty(exercise.difficulty),
                    color: _getDifficultyColor(exercise.difficulty),
                  ),
                  if (exercise.equipment.isNotEmpty)
                    _MetadataChip(
                      icon: Icons.fitness_center,
                      label: _formatEquipment(exercise.equipment.first),
                      color: Colors.blue,
                    ),
                  if (exercise.primaryMuscles.isNotEmpty)
                    _MetadataChip(
                      icon: Icons.accessibility_new,
                      label: _formatMuscleGroup(exercise.primaryMuscles.first),
                      color: Colors.green,
                    ),
                ],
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
      case ExerciseType.sports:
        return Icons.sports_baseball;
      default:
        return Icons.fitness_center;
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

  String _formatMuscleGroup(MuscleGroup group) {
    switch (group) {
      case MuscleGroup.fullBody:
        return 'Full Body';
      default:
        return group.name[0].toUpperCase() + group.name.substring(1);
    }
  }
}

class _MetadataChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _MetadataChip({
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