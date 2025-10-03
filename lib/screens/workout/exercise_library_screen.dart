import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../models/exercise_model.dart';
import '../../providers/exercise_provider.dart';
import '../../widgets/workout/exercise_filter_sheet.dart';
import 'exercise_detail_screen.dart';

class ExerciseLibraryScreen extends ConsumerStatefulWidget {
  const ExerciseLibraryScreen({super.key});

  @override
  ConsumerState<ExerciseLibraryScreen> createState() => _ExerciseLibraryScreenState();
}

class _ExerciseLibraryScreenState extends ConsumerState<ExerciseLibraryScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isGridView = false;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    ref.read(exerciseFiltersProvider.notifier).updateSearchQuery(_searchController.text);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final exercisesAsync = ref.watch(filteredExercisesProvider);
    final filters = ref.watch(exerciseFiltersProvider);
    final favoriteExercises = ref.watch(favoriteExercisesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Exercise Library'),
        actions: [
          IconButton(
            onPressed: () {
              setState(() => _isGridView = !_isGridView);
            },
            icon: Icon(_isGridView ? Icons.list : Icons.grid_view),
            tooltip: _isGridView ? 'List View' : 'Grid View',
          ),
          IconButton(
            onPressed: () => _showFilterSheet(context),
            icon: Stack(
              children: [
                const Icon(Icons.filter_list),
                if (filters.hasActiveFilters)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.error,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            tooltip: 'Filter Exercises',
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search exercises...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          ref.read(exerciseFiltersProvider.notifier).clearSearchQuery();
                        },
                        icon: const Icon(Icons.clear),
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          // Active Filters Chips
          if (filters.hasActiveFilters) ...[
            SizedBox(
              height: 50,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppConstants.defaultPadding),
                children: [
                  if (filters.exerciseType != null)
                    _FilterChip(
                      label: _formatExerciseType(filters.exerciseType!),
                      onDeleted: () => ref.read(exerciseFiltersProvider.notifier).setExerciseType(null),
                    ),

                  if (filters.difficulty != null)
                    _FilterChip(
                      label: _formatDifficulty(filters.difficulty!),
                      onDeleted: () => ref.read(exerciseFiltersProvider.notifier).setDifficulty(null),
                    ),

                  ...filters.muscleGroups.map((group) =>
                    _FilterChip(
                      label: _formatMuscleGroup(group),
                      onDeleted: () => ref.read(exerciseFiltersProvider.notifier).toggleMuscleGroup(group),
                    ),
                  ),

                  ...filters.equipment.map((equip) =>
                    _FilterChip(
                      label: _formatEquipment(equip),
                      onDeleted: () => ref.read(exerciseFiltersProvider.notifier).toggleEquipment(equip),
                    ),
                  ),

                  ActionChip(
                    label: const Text('Clear All'),
                    onPressed: () => ref.read(exerciseFiltersProvider.notifier).clearAllFilters(),
                    avatar: const Icon(Icons.clear, size: 16),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],

          // Exercise List
          Expanded(
            child: exercisesAsync.when(
              data: (exercises) {
                if (exercises.isEmpty) {
                  return _buildEmptyState(theme, filters.hasActiveFilters);
                }

                return _isGridView
                    ? _buildGridView(exercises, favoriteExercises)
                    : _buildListView(exercises, favoriteExercises);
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
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme, bool hasFilters) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            hasFilters ? Icons.search_off : Icons.fitness_center,
            size: 64,
            color: theme.colorScheme.onSurface.withOpacity(0.5),
          ),
          const SizedBox(height: AppConstants.defaultPadding),
          Text(
            hasFilters ? 'No exercises found' : 'No exercises available',
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: AppConstants.smallPadding),
          Text(
            hasFilters
                ? 'Try adjusting your filters or search terms'
                : 'Exercise library is being loaded',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.7),
            ),
            textAlign: TextAlign.center,
          ),
          if (hasFilters) ...[
            const SizedBox(height: AppConstants.defaultPadding),
            FilledButton(
              onPressed: () => ref.read(exerciseFiltersProvider.notifier).clearAllFilters(),
              child: const Text('Clear Filters'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildGridView(List<ExerciseModel> exercises, Set<String> favoriteExercises) {
    return GridView.builder(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: AppConstants.defaultPadding,
        mainAxisSpacing: AppConstants.defaultPadding,
        childAspectRatio: 0.8,
      ),
      itemCount: exercises.length,
      itemBuilder: (context, index) {
        final exercise = exercises[index];
        return _ExerciseGridCard(
          exercise: exercise,
          isFavorite: favoriteExercises.contains(exercise.id),
          onTap: () => _navigateToExerciseDetail(exercise),
          onFavoriteToggle: () => _toggleFavorite(exercise.id),
        );
      },
    );
  }

  Widget _buildListView(List<ExerciseModel> exercises, Set<String> favoriteExercises) {
    return ListView.builder(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      itemCount: exercises.length,
      itemBuilder: (context, index) {
        final exercise = exercises[index];
        return _ExerciseListCard(
          exercise: exercise,
          isFavorite: favoriteExercises.contains(exercise.id),
          onTap: () => _navigateToExerciseDetail(exercise),
          onFavoriteToggle: () => _toggleFavorite(exercise.id),
        );
      },
    );
  }

  void _navigateToExerciseDetail(ExerciseModel exercise) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ExerciseDetailScreen(exerciseId: exercise.id),
      ),
    );
  }

  void _toggleFavorite(String exerciseId) {
    ref.read(favoriteExercisesProvider.notifier).toggleFavorite(exerciseId);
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
}

class _FilterChip extends StatelessWidget {
  final String label;
  final VoidCallback onDeleted;

  const _FilterChip({
    required this.label,
    required this.onDeleted,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Chip(
        label: Text(label),
        onDeleted: onDeleted,
        deleteIcon: const Icon(Icons.close, size: 16),
      ),
    );
  }
}

class _ExerciseGridCard extends StatelessWidget {
  final ExerciseModel exercise;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavoriteToggle;

  const _ExerciseGridCard({
    required this.exercise,
    required this.isFavorite,
    required this.onTap,
    required this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Exercise Image Placeholder
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                color: theme.colorScheme.surfaceVariant,
                child: Stack(
                  children: [
                    Center(
                      child: Icon(
                        _getExerciseTypeIcon(exercise.type),
                        size: 48,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: IconButton(
                        onPressed: onFavoriteToggle,
                        icon: Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: isFavorite ? Colors.red : Colors.white,
                        ),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.black.withOpacity(0.3),
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Exercise Info
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exercise.name,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),

                    Row(
                      children: [
                        _DifficultyChip(difficulty: exercise.difficulty),
                        const Spacer(),
                        Icon(
                          _getExerciseTypeIcon(exercise.type),
                          size: 16,
                          color: theme.colorScheme.onSurface.withOpacity(0.6),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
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
}

class _ExerciseListCard extends StatelessWidget {
  final ExerciseModel exercise;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavoriteToggle;

  const _ExerciseListCard({
    required this.exercise,
    required this.isFavorite,
    required this.onTap,
    required this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.surfaceVariant,
          child: Icon(
            _getExerciseTypeIcon(exercise.type),
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        title: Text(
          exercise.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              exercise.muscleGroupString,
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                _DifficultyChip(difficulty: exercise.difficulty),
                const SizedBox(width: 8),
                Text(
                  exercise.equipmentString,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: IconButton(
          onPressed: onFavoriteToggle,
          icon: Icon(
            isFavorite ? Icons.favorite : Icons.favorite_border,
            color: isFavorite ? Colors.red : null,
          ),
        ),
        onTap: onTap,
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
}

class _DifficultyChip extends StatelessWidget {
  final DifficultyLevel difficulty;

  const _DifficultyChip({required this.difficulty});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Color chipColor;
    switch (difficulty) {
      case DifficultyLevel.beginner:
        chipColor = Colors.green;
        break;
      case DifficultyLevel.intermediate:
        chipColor = Colors.orange;
        break;
      case DifficultyLevel.advanced:
        chipColor = Colors.red;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: chipColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: chipColor.withOpacity(0.3)),
      ),
      child: Text(
        difficulty.name[0].toUpperCase() + difficulty.name.substring(1),
        style: theme.textTheme.labelSmall?.copyWith(
          color: chipColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}