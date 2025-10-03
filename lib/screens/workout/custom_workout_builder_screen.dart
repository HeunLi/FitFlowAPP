import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../models/workout_model.dart';
import '../../models/exercise_model.dart';
import '../../providers/custom_workout_provider.dart';
import '../../providers/exercise_provider.dart';
import 'exercise_selection_screen.dart';

class CustomWorkoutBuilderScreen extends ConsumerStatefulWidget {
  final WorkoutTemplate? editingWorkout;

  const CustomWorkoutBuilderScreen({
    super.key,
    this.editingWorkout,
  });

  @override
  ConsumerState<CustomWorkoutBuilderScreen> createState() => _CustomWorkoutBuilderScreenState();
}

class _CustomWorkoutBuilderScreenState extends ConsumerState<CustomWorkoutBuilderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();

  WorkoutType _selectedType = WorkoutType.strength;
  DifficultyLevel _selectedDifficulty = DifficultyLevel.intermediate;
  List<WorkoutExercise> _exercises = [];
  Set<MuscleGroup> _targetMuscles = {};
  Set<EquipmentType> _requiredEquipment = {};

  @override
  void initState() {
    super.initState();
    if (widget.editingWorkout != null) {
      _loadExistingWorkout();
    }
  }

  void _loadExistingWorkout() {
    final workout = widget.editingWorkout!;
    _nameController.text = workout.name;
    _descriptionController.text = workout.description;
    _selectedType = workout.type;
    _selectedDifficulty = workout.difficulty;
    _exercises = List.from(workout.exercises);
    _targetMuscles = Set.from(workout.targetMuscles);
    _requiredEquipment = Set.from(workout.requiredEquipment);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.editingWorkout != null ? 'Edit Workout' : 'Create Workout'),
        actions: [
          TextButton(
            onPressed: _exercises.isNotEmpty && _nameController.text.isNotEmpty ? _saveWorkout : null,
            child: Text(
              'Save',
              style: TextStyle(
                color: _exercises.isNotEmpty && _nameController.text.isNotEmpty
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurface.withOpacity(0.5),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Workout Basic Info
              _buildBasicInfoSection(theme),
              const SizedBox(height: AppConstants.largePadding),

              // Exercises Section
              _buildExercisesSection(theme),
              const SizedBox(height: AppConstants.largePadding),

              // Workout Configuration
              _buildConfigurationSection(theme),

              // Bottom padding for FAB
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addExercise,
        icon: const Icon(Icons.add),
        label: const Text('Add Exercise'),
      ),
    );
  }

  Widget _buildBasicInfoSection(ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Basic Information',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.defaultPadding),

            // Workout Name
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Workout Name',
                hintText: 'Enter workout name',
                prefixIcon: Icon(Icons.fitness_center),
              ),
              validator: (value) {
                if (value?.isEmpty ?? true) {
                  return 'Please enter a workout name';
                }
                return null;
              },
              onChanged: (value) => setState(() {}),
            ),
            const SizedBox(height: AppConstants.defaultPadding),

            // Description
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description (Optional)',
                hintText: 'Describe your workout',
                prefixIcon: Icon(Icons.description),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: AppConstants.defaultPadding),

            // Workout Type
            DropdownButtonFormField<WorkoutType>(
              value: _selectedType,
              decoration: const InputDecoration(
                labelText: 'Workout Type',
                prefixIcon: Icon(Icons.category),
              ),
              items: WorkoutType.values.map((type) {
                return DropdownMenuItem(
                  value: type,
                  child: Text(_formatWorkoutType(type)),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedType = value);
                }
              },
            ),
            const SizedBox(height: AppConstants.defaultPadding),

            // Difficulty
            DropdownButtonFormField<DifficultyLevel>(
              value: _selectedDifficulty,
              decoration: const InputDecoration(
                labelText: 'Difficulty Level',
                prefixIcon: Icon(Icons.signal_cellular_alt),
              ),
              items: DifficultyLevel.values.map((difficulty) {
                return DropdownMenuItem(
                  value: difficulty,
                  child: Text(_formatDifficulty(difficulty)),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedDifficulty = value);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExercisesSection(ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.list, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Exercises',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Text(
                  '${_exercises.length} exercises',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.defaultPadding),

            if (_exercises.isEmpty)
              _buildEmptyExerciseState(theme)
            else
              _buildExerciseList(theme),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyExerciseState(ThemeData theme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppConstants.largePadding),
      child: Column(
        children: [
          Icon(
            Icons.add_circle_outline,
            size: 48,
            color: theme.colorScheme.onSurface.withOpacity(0.5),
          ),
          const SizedBox(height: AppConstants.defaultPadding),
          Text(
            'No exercises added yet',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: AppConstants.smallPadding),
          Text(
            'Tap the "Add Exercise" button to start building your workout',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.7),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildExerciseList(ThemeData theme) {
    return ReorderableListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _exercises.length,
      onReorder: (oldIndex, newIndex) {
        setState(() {
          if (newIndex > oldIndex) {
            newIndex -= 1;
          }
          final item = _exercises.removeAt(oldIndex);
          _exercises.insert(newIndex, item);

          // Update order indices
          for (int i = 0; i < _exercises.length; i++) {
            _exercises[i] = _exercises[i].copyWith(order: i + 1);
          }
        });
      },
      itemBuilder: (context, index) {
        final exercise = _exercises[index];
        return _CustomExerciseCard(
          key: ValueKey(exercise.exerciseId),
          exercise: exercise,
          index: index,
          onEdit: () => _editExercise(index),
          onRemove: () => _removeExercise(index),
        );
      },
    );
  }

  Widget _buildConfigurationSection(ThemeData theme) {
    final estimatedDuration = _calculateEstimatedDuration();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.settings, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Workout Summary',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.defaultPadding),

            // Summary Statistics
            Row(
              children: [
                Expanded(
                  child: _SummaryItem(
                    icon: Icons.timer,
                    label: 'Est. Duration',
                    value: '${estimatedDuration}min',
                  ),
                ),
                Expanded(
                  child: _SummaryItem(
                    icon: Icons.fitness_center,
                    label: 'Exercises',
                    value: '${_exercises.length}',
                  ),
                ),
                Expanded(
                  child: _SummaryItem(
                    icon: Icons.local_fire_department,
                    label: 'Est. Calories',
                    value: '${(estimatedDuration * 8).round()}',
                  ),
                ),
              ],
            ),

            if (_targetMuscles.isNotEmpty) ...[
              const SizedBox(height: AppConstants.defaultPadding),
              Text(
                'Target Muscles',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: _targetMuscles.map((muscle) {
                  return Chip(
                    label: Text(_formatMuscleGroup(muscle)),
                    backgroundColor: theme.colorScheme.primaryContainer,
                  );
                }).toList(),
              ),
            ],

            if (_requiredEquipment.isNotEmpty) ...[
              const SizedBox(height: AppConstants.defaultPadding),
              Text(
                'Required Equipment',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: _requiredEquipment.map((equipment) {
                  return Chip(
                    label: Text(_formatEquipment(equipment)),
                    backgroundColor: theme.colorScheme.secondaryContainer,
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _addExercise() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ExerciseSelectionScreen(
          onExerciseSelected: (exerciseId) {
            _addSelectedExercise(exerciseId);
          },
        ),
      ),
    );
  }

  void _addSelectedExercise(String exerciseId) {
    setState(() {
      final newExercise = WorkoutExercise(
        exerciseId: exerciseId,
        sets: 3,
        reps: 10,
        weight: null,
        duration: null,
        restTime: 60,
        notes: null,
        order: _exercises.length + 1,
      );
      _exercises.add(newExercise);
      _updateWorkoutMetadata();
    });
  }

  void _editExercise(int index) {
    showDialog(
      context: context,
      builder: (context) => _ExerciseEditDialog(
        exercise: _exercises[index],
        onSave: (updatedExercise) {
          setState(() {
            _exercises[index] = updatedExercise;
          });
        },
      ),
    );
  }

  void _removeExercise(int index) {
    setState(() {
      _exercises.removeAt(index);
      // Update order indices
      for (int i = 0; i < _exercises.length; i++) {
        _exercises[i] = _exercises[i].copyWith(order: i + 1);
      }
      _updateWorkoutMetadata();
    });
  }

  void _updateWorkoutMetadata() {
    // Update target muscles and equipment based on exercises
    _targetMuscles.clear();
    _requiredEquipment.clear();

    // This would need to be updated to fetch actual exercise data
    // For now, we'll use placeholder logic
    if (_exercises.isNotEmpty) {
      _targetMuscles.add(MuscleGroup.fullBody);
      _requiredEquipment.add(EquipmentType.none);
    }
  }

  int _calculateEstimatedDuration() {
    int totalDuration = 0;
    for (final exercise in _exercises) {
      // Estimate based on sets, reps, and rest time
      final sets = exercise.sets ?? 1;
      final restTime = exercise.restTime ?? 0;
      final exerciseTime = exercise.duration ?? (exercise.reps != null ? exercise.reps! * 3 : 30); // 3 seconds per rep

      totalDuration += (exerciseTime * sets) + (restTime * (sets - 1));
    }
    return (totalDuration / 60).ceil(); // Convert to minutes
  }

  Future<void> _saveWorkout() async {
    if (!_formKey.currentState!.validate() || _exercises.isEmpty) {
      return;
    }

    final workout = WorkoutTemplate(
      id: widget.editingWorkout?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      type: _selectedType,
      exercises: _exercises,
      difficulty: _selectedDifficulty,
      estimatedDuration: _calculateEstimatedDuration(),
      targetMuscles: _targetMuscles.toList(),
      requiredEquipment: _requiredEquipment.toList(),
      createdAt: widget.editingWorkout?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final success = await ref.read(customWorkoutProvider.notifier).saveWorkout(workout);

    if (mounted) {
      if (success) {
        Navigator.of(context).pop();
      }
      // On failure, remain on the screen for user to retry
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
}

class _CustomExerciseCard extends ConsumerWidget {
  final WorkoutExercise exercise;
  final int index;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  const _CustomExerciseCard({
    required Key key,
    required this.exercise,
    required this.index,
    required this.onEdit,
    required this.onRemove,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final exercisesAsync = ref.watch(exercisesProvider);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.drag_handle,
                  size: 12,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
                const SizedBox(width: 2),
                Text(
                  '${index + 1}',
                  style: TextStyle(
                    color: theme.colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
        title: exercisesAsync.when(
          data: (exercises) {
            final exerciseModel = exercises.firstWhere(
              (ex) => ex.id == exercise.exerciseId,
              orElse: () => ExerciseModel(
                id: exercise.exerciseId,
                name: exercise.exerciseId, // Fallback to ID if not found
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
        ),
        subtitle: Text(_formatExerciseDetails()),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: onEdit,
              icon: const Icon(Icons.edit, size: 20),
            ),
            IconButton(
              onPressed: onRemove,
              icon: const Icon(Icons.remove_circle, size: 20),
              color: Colors.red,
            ),
          ],
        ),
      ),
    );
  }

  String _formatExerciseDetails() {
    final parts = <String>[];

    if (exercise.sets != null) {
      parts.add('${exercise.sets} sets');
    }

    if (exercise.reps != null) {
      parts.add('${exercise.reps} reps');
    } else if (exercise.duration != null) {
      parts.add('${exercise.duration}s');
    }

    if (exercise.weight != null) {
      parts.add('${exercise.weight}kg');
    }

    if (exercise.restTime != null) {
      parts.add('${exercise.restTime}s rest');
    }

    return parts.join(' • ');
  }
}

class _SummaryItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _SummaryItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Icon(icon, color: theme.colorScheme.primary),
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

class _ExerciseEditDialog extends StatefulWidget {
  final WorkoutExercise exercise;
  final Function(WorkoutExercise) onSave;

  const _ExerciseEditDialog({
    required this.exercise,
    required this.onSave,
  });

  @override
  State<_ExerciseEditDialog> createState() => _ExerciseEditDialogState();
}

class _ExerciseEditDialogState extends State<_ExerciseEditDialog> {
  late TextEditingController _setsController;
  late TextEditingController _repsController;
  late TextEditingController _weightController;
  late TextEditingController _durationController;
  late TextEditingController _restTimeController;
  late TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _setsController = TextEditingController(text: widget.exercise.sets?.toString() ?? '');
    _repsController = TextEditingController(text: widget.exercise.reps?.toString() ?? '');
    _weightController = TextEditingController(text: widget.exercise.weight?.toString() ?? '');
    _durationController = TextEditingController(text: widget.exercise.duration?.toString() ?? '');
    _restTimeController = TextEditingController(text: widget.exercise.restTime?.toString() ?? '');
    _notesController = TextEditingController(text: widget.exercise.notes ?? '');
  }

  @override
  void dispose() {
    _setsController.dispose();
    _repsController.dispose();
    _weightController.dispose();
    _durationController.dispose();
    _restTimeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Edit ${widget.exercise.exerciseId}'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _setsController,
                    decoration: const InputDecoration(labelText: 'Sets'),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _repsController,
                    decoration: const InputDecoration(labelText: 'Reps'),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _weightController,
                    decoration: const InputDecoration(labelText: 'Weight (kg)'),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _durationController,
                    decoration: const InputDecoration(labelText: 'Duration (s)'),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _restTimeController,
              decoration: const InputDecoration(labelText: 'Rest Time (s)'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _notesController,
              decoration: const InputDecoration(labelText: 'Notes'),
              maxLines: 2,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saveChanges,
          child: const Text('Save'),
        ),
      ],
    );
  }

  void _saveChanges() {
    final updatedExercise = widget.exercise.copyWith(
      sets: int.tryParse(_setsController.text),
      reps: int.tryParse(_repsController.text),
      weight: double.tryParse(_weightController.text),
      duration: int.tryParse(_durationController.text),
      restTime: int.tryParse(_restTimeController.text),
      notes: _notesController.text.isNotEmpty ? _notesController.text : null,
    );

    widget.onSave(updatedExercise);
    Navigator.of(context).pop();
  }
}