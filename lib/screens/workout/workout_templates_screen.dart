import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../models/workout_model.dart';
import '../../models/exercise_model.dart';
import '../../providers/workout_provider.dart';
import 'workout_template_detail_screen.dart';

class WorkoutTemplatesScreen extends ConsumerStatefulWidget {
  const WorkoutTemplatesScreen({super.key});

  @override
  ConsumerState<WorkoutTemplatesScreen> createState() => _WorkoutTemplatesScreenState();
}

class _WorkoutTemplatesScreenState extends ConsumerState<WorkoutTemplatesScreen> {
  final TextEditingController _searchController = TextEditingController();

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
    ref.read(workoutTemplateFiltersProvider.notifier).updateSearchQuery(_searchController.text);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final templatesAsync = ref.watch(filteredWorkoutTemplatesProvider);
    final filters = ref.watch(workoutTemplateFiltersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Workout Templates'),
        actions: [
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
            tooltip: 'Filter Templates',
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
                hintText: 'Search workout templates...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          ref.read(workoutTemplateFiltersProvider.notifier).updateSearchQuery('');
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
                  if (filters.workoutType != null)
                    _FilterChip(
                      label: _formatWorkoutType(filters.workoutType!),
                      onDeleted: () => ref.read(workoutTemplateFiltersProvider.notifier).setWorkoutType(null),
                    ),

                  if (filters.difficulty != null)
                    _FilterChip(
                      label: _formatDifficulty(filters.difficulty!),
                      onDeleted: () => ref.read(workoutTemplateFiltersProvider.notifier).setDifficulty(null),
                    ),

                  ...filters.requiredEquipment.map((equip) =>
                    _FilterChip(
                      label: _formatEquipment(equip),
                      onDeleted: () => ref.read(workoutTemplateFiltersProvider.notifier).toggleEquipment(equip),
                    ),
                  ),

                  ActionChip(
                    label: const Text('Clear All'),
                    onPressed: () => ref.read(workoutTemplateFiltersProvider.notifier).clearAllFilters(),
                    avatar: const Icon(Icons.clear, size: 16),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],

          // Workout Templates List
          Expanded(
            child: templatesAsync.when(
              data: (templates) {
                if (templates.isEmpty) {
                  return _buildEmptyState(theme, filters.hasActiveFilters);
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(AppConstants.defaultPadding),
                  itemCount: templates.length,
                  itemBuilder: (context, index) {
                    final template = templates[index];
                    return _WorkoutTemplateCard(
                      template: template,
                      onTap: () => _navigateToTemplateDetail(template),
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
                      'Error loading templates',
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
            hasFilters ? Icons.search_off : Icons.assignment,
            size: 64,
            color: theme.colorScheme.onSurface.withOpacity(0.5),
          ),
          const SizedBox(height: AppConstants.defaultPadding),
          Text(
            hasFilters ? 'No templates found' : 'No templates available',
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: AppConstants.smallPadding),
          Text(
            hasFilters
                ? 'Try adjusting your filters or search terms'
                : 'Workout templates are being loaded',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.7),
            ),
            textAlign: TextAlign.center,
          ),
          if (hasFilters) ...[
            const SizedBox(height: AppConstants.defaultPadding),
            FilledButton(
              onPressed: () => ref.read(workoutTemplateFiltersProvider.notifier).clearAllFilters(),
              child: const Text('Clear Filters'),
            ),
          ],
        ],
      ),
    );
  }

  void _navigateToTemplateDetail(WorkoutTemplate template) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => WorkoutTemplateDetailScreen(templateId: template.id),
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
      builder: (context) => _WorkoutTemplateFilterSheet(),
    );
  }

  String _formatWorkoutType(WorkoutType type) {
    return type.name[0].toUpperCase() + type.name.substring(1);
  }

  String _formatDifficulty(DifficultyLevel difficulty) {
    return difficulty.name[0].toUpperCase() + difficulty.name.substring(1);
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

class _WorkoutTemplateCard extends StatelessWidget {
  final WorkoutTemplate template;
  final VoidCallback onTap;

  const _WorkoutTemplateCard({
    required this.template,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.defaultPadding),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Image/Gradient
            Container(
              height: 120,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: _getWorkoutTypeGradient(template.type),
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Stack(
                children: [
                  Center(
                    child: Icon(
                      _getWorkoutTypeIcon(template.type),
                      size: 48,
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: _DifficultyChip(difficulty: template.difficulty),
                  ),
                  Positioned(
                    bottom: 12,
                    left: 12,
                    child: Row(
                      children: [
                        Icon(
                          Icons.timer,
                          size: 16,
                          color: Colors.white.withOpacity(0.9),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${template.estimatedDuration} min',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Padding(
              padding: const EdgeInsets.all(AppConstants.defaultPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          template.name,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        '${template.exercises.length} exercises',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  Text(
                    template.description,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.8),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),

                  // Tags
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      _InfoChip(
                        icon: Icons.fitness_center,
                        label: _formatWorkoutType(template.type),
                      ),
                      if (template.requiredEquipment.isNotEmpty &&
                          template.requiredEquipment.first != EquipmentType.none)
                        _InfoChip(
                          icon: Icons.handyman,
                          label: 'Equipment',
                        )
                      else
                        _InfoChip(
                          icon: Icons.accessibility,
                          label: 'Bodyweight',
                          color: Colors.green,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Color> _getWorkoutTypeGradient(WorkoutType type) {
    switch (type) {
      case WorkoutType.strength:
        return [Colors.blue[600]!, Colors.blue[800]!];
      case WorkoutType.cardio:
        return [Colors.red[500]!, Colors.red[700]!];
      case WorkoutType.hiit:
        return [Colors.orange[600]!, Colors.red[600]!];
      case WorkoutType.yoga:
        return [Colors.purple[400]!, Colors.purple[600]!];
      case WorkoutType.flexibility:
        return [Colors.teal[400]!, Colors.teal[600]!];
      case WorkoutType.mixed:
        return [Colors.indigo[500]!, Colors.indigo[700]!];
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
      case WorkoutType.yoga:
        return Icons.self_improvement;
      case WorkoutType.flexibility:
        return Icons.accessibility_new;
      case WorkoutType.mixed:
        return Icons.apps;
    }
  }

  String _formatWorkoutType(WorkoutType type) {
    switch (type) {
      case WorkoutType.hiit:
        return 'HIIT';
      default:
        return type.name[0].toUpperCase() + type.name.substring(1);
    }
  }
}

class _DifficultyChip extends StatelessWidget {
  final DifficultyLevel difficulty;

  const _DifficultyChip({required this.difficulty});

  @override
  Widget build(BuildContext context) {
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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        difficulty.name[0].toUpperCase() + difficulty.name.substring(1),
        style: TextStyle(
          color: chipColor,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;

  const _InfoChip({
    required this.icon,
    required this.label,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final chipColor = color ?? theme.colorScheme.primary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: chipColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: chipColor.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: chipColor,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: chipColor,
              fontWeight: FontWeight.w500,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _WorkoutTemplateFilterSheet extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final filters = ref.watch(workoutTemplateFiltersProvider);
    final mediaQuery = MediaQuery.of(context);

    return Container(
      height: mediaQuery.size.height * 0.6,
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
                'Filter Workout Templates',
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
                  // Workout Type Filter
                  _FilterSection(
                    title: 'Workout Type',
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: WorkoutType.values.map((type) {
                        final isSelected = filters.workoutType == type;
                        return FilterChip(
                          label: Text(_formatWorkoutType(type)),
                          selected: isSelected,
                          onSelected: (selected) {
                            ref.read(workoutTemplateFiltersProvider.notifier).setWorkoutType(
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
                            ref.read(workoutTemplateFiltersProvider.notifier).setDifficulty(
                              selected ? difficulty : null,
                            );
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
                      children: EquipmentType.values.take(8).map((equipment) {
                        final isSelected = filters.requiredEquipment.contains(equipment);
                        return FilterChip(
                          label: Text(_formatEquipment(equipment)),
                          selected: isSelected,
                          onSelected: (selected) {
                            ref.read(workoutTemplateFiltersProvider.notifier).toggleEquipment(equipment);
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
                    ref.read(workoutTemplateFiltersProvider.notifier).clearAllFilters();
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

  String _formatWorkoutType(WorkoutType type) {
    switch (type) {
      case WorkoutType.hiit:
        return 'HIIT';
      default:
        return type.name[0].toUpperCase() + type.name.substring(1);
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