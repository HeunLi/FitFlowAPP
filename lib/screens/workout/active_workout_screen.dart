import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';
import '../../core/constants/app_constants.dart';
import '../../models/workout_model.dart';
import '../../models/exercise_model.dart';
import '../../providers/exercise_provider.dart';
import '../../providers/settings_provider.dart';
import 'workout_history_screen.dart';

class ActiveWorkoutScreen extends ConsumerStatefulWidget {
  final WorkoutTemplate template;

  const ActiveWorkoutScreen({
    super.key,
    required this.template,
  });

  @override
  ConsumerState<ActiveWorkoutScreen> createState() => _ActiveWorkoutScreenState();
}

class _ActiveWorkoutScreenState extends ConsumerState<ActiveWorkoutScreen> {
  late PageController _pageController;
  int _currentExerciseIndex = 0;
  Timer? _workoutTimer;
  Timer? _restTimer;
  Duration _totalWorkoutTime = Duration.zero;
  Duration _restTime = Duration.zero;
  bool _isResting = false;
  bool _isPaused = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _startWorkoutTimer();
  }

  @override
  void dispose() {
    _workoutTimer?.cancel();
    _restTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _startWorkoutTimer() {
    _workoutTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_isPaused) {
        setState(() {
          _totalWorkoutTime = Duration(seconds: _totalWorkoutTime.inSeconds + 1);
        });
      }
    });
  }

  void _startRestTimer(int restSeconds) {
    if (restSeconds <= 0) return;

    setState(() {
      _isResting = true;
      _restTime = Duration(seconds: restSeconds);
    });

    _restTimer?.cancel();
    _restTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_restTime.inSeconds <= 1) {
        setState(() {
          _isResting = false;
          _restTime = Duration.zero;
        });
        timer.cancel();

        // Auto-start next exercise if enabled in settings
        final settings = ref.read(settingsProvider);
        if (settings.autoStartNextExercise) {
          // Small delay for visual feedback
          Future.delayed(const Duration(milliseconds: 500), () {
            if (mounted && !_isPaused) {
              // Auto-advance to next exercise
              // The exercise was already advanced in _nextExercise()
            }
          });
        }
      } else {
        setState(() {
          _restTime = Duration(seconds: _restTime.inSeconds - 1);
        });
      }
    });
  }

  void _nextExercise() {
    if (_currentExerciseIndex < widget.template.exercises.length - 1) {
      final currentExercise = widget.template.exercises[_currentExerciseIndex];
      final settings = ref.read(settingsProvider);

      // Use exercise rest time if specified, otherwise use default from settings
      final restSeconds = currentExercise.restTime ?? settings.defaultRestTimerSeconds;
      if (restSeconds > 0) {
        _startRestTimer(restSeconds);
      }

      setState(() {
        _currentExerciseIndex++;
      });
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousExercise() {
    if (_currentExerciseIndex > 0) {
      setState(() {
        _currentExerciseIndex--;
        _isResting = false;
        _restTime = Duration.zero;
      });
      _restTimer?.cancel();
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _pauseWorkout() {
    setState(() {
      _isPaused = !_isPaused;
    });
  }

  void _finishWorkout() {
    _workoutTimer?.cancel();
    _restTimer?.cancel();

    // TODO: Save workout session
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => WorkoutSummaryScreen(
          template: widget.template,
          duration: _totalWorkoutTime,
        ),
      ),
    );
  }

  void _exitWorkout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Exit Workout'),
        content: const Text('Are you sure you want to exit? Your progress will be lost.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: const Text('Exit'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.template.name),
        leading: IconButton(
          onPressed: _exitWorkout,
          icon: const Icon(Icons.close),
        ),
        actions: [
          IconButton(
            onPressed: _pauseWorkout,
            icon: Icon(_isPaused ? Icons.play_arrow : Icons.pause),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Container(
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Time',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.7),
                      ),
                    ),
                    Text(
                      _formatDuration(_totalWorkoutTime),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Exercise',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.7),
                      ),
                    ),
                    Text(
                      '${_currentExerciseIndex + 1} of ${widget.template.exercises.length}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // Progress Bar
          LinearProgressIndicator(
            value: (_currentExerciseIndex + 1) / widget.template.exercises.length,
            backgroundColor: theme.colorScheme.surfaceVariant,
          ),

          // Rest Timer (if resting)
          if (_isResting)
            Container(
              width: double.infinity,
              color: Colors.orange.withOpacity(0.1),
              padding: const EdgeInsets.all(AppConstants.defaultPadding),
              child: Column(
                children: [
                  Icon(
                    Icons.timer,
                    size: 40,
                    color: Colors.orange,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Rest Time',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.orange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    _formatDuration(_restTime),
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: Colors.orange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _isResting = false;
                        _restTime = Duration.zero;
                      });
                      _restTimer?.cancel();
                    },
                    child: const Text('Skip Rest'),
                  ),
                ],
              ),
            ),

          // Exercise Content
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() {
                  _currentExerciseIndex = index;
                });
              },
              itemCount: widget.template.exercises.length,
              itemBuilder: (context, index) {
                final exercise = widget.template.exercises[index];
                return _ExerciseCard(exercise: exercise);
              },
            ),
          ),

          // Navigation Controls
          Container(
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _currentExerciseIndex > 0 ? _previousExercise : null,
                    child: const Text('Previous'),
                  ),
                ),
                const SizedBox(width: AppConstants.defaultPadding),
                Expanded(
                  flex: 2,
                  child: _currentExerciseIndex == widget.template.exercises.length - 1
                      ? FilledButton(
                          onPressed: _finishWorkout,
                          child: const Text('Finish Workout'),
                        )
                      : FilledButton(
                          onPressed: _nextExercise,
                          child: const Text('Next Exercise'),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}

class _ExerciseCard extends ConsumerWidget {
  final WorkoutExercise exercise;

  const _ExerciseCard({required this.exercise});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final exercisesAsync = ref.watch(exercisesProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Exercise Header
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.defaultPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  exercisesAsync.when(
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
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    },
                    loading: () => Text(
                      exercise.exerciseId,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    error: (_, __) => Text(
                      exercise.exerciseId,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppConstants.smallPadding),

                  // Exercise Stats
                  Row(
                    children: [
                      if (exercise.sets != null) ...[
                        _StatChip(
                          icon: Icons.repeat,
                          label: 'Sets',
                          value: '${exercise.sets}',
                        ),
                        const SizedBox(width: 8),
                      ],
                      if (exercise.reps != null) ...[
                        _StatChip(
                          icon: Icons.fitness_center,
                          label: 'Reps',
                          value: '${exercise.reps}',
                        ),
                        const SizedBox(width: 8),
                      ],
                      if (exercise.weight != null) ...[
                        _StatChip(
                          icon: Icons.monitor_weight,
                          label: 'Weight',
                          value: '${exercise.weight}kg',
                        ),
                        const SizedBox(width: 8),
                      ],
                      if (exercise.duration != null) ...[
                        _StatChip(
                          icon: Icons.timer,
                          label: 'Duration',
                          value: _formatTime(exercise.duration!),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: AppConstants.defaultPadding),

          // Exercise Notes
          if (exercise.notes?.isNotEmpty == true) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.defaultPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.note,
                          color: theme.colorScheme.primary,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Notes',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      exercise.notes!,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppConstants.defaultPadding),
          ],

          // Rest Time Info
          if (exercise.restTime != null && exercise.restTime! > 0) ...[
            Card(
              color: Colors.orange.withOpacity(0.1),
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.defaultPadding),
                child: Row(
                  children: [
                    Icon(
                      Icons.timer,
                      color: Colors.orange,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Rest after this exercise: ${exercise.restTime}s',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.orange[700],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    if (minutes > 0) {
      return '${minutes}:${remainingSeconds.toString().padLeft(2, '0')}';
    }
    return '${seconds}s';
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatChip({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: theme.colorScheme.onPrimaryContainer,
          ),
          const SizedBox(width: 4),
          Text(
            value,
            style: TextStyle(
              color: theme.colorScheme.onPrimaryContainer,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class WorkoutSummaryScreen extends StatelessWidget {
  final WorkoutTemplate template;
  final Duration duration;

  const WorkoutSummaryScreen({
    super.key,
    required this.template,
    required this.duration,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Workout Complete'),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          children: [
            // Celebration Header
            Expanded(
              flex: 2,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.celebration,
                    size: 80,
                    color: Colors.green,
                  ),
                  const SizedBox(height: AppConstants.defaultPadding),
                  Text(
                    'Great Job!',
                    style: theme.textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(height: AppConstants.smallPadding),
                  Text(
                    'You completed ${template.name}',
                    style: theme.textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            // Workout Stats
            Expanded(
              flex: 3,
              child: Column(
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppConstants.defaultPadding),
                      child: Column(
                        children: [
                          Text(
                            'Workout Summary',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: AppConstants.defaultPadding),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _SummaryItem(
                                icon: Icons.timer,
                                label: 'Duration',
                                value: _formatDuration(duration),
                              ),
                              _SummaryItem(
                                icon: Icons.fitness_center,
                                label: 'Exercises',
                                value: '${template.exercises.length}',
                              ),
                              _SummaryItem(
                                icon: Icons.local_fire_department,
                                label: 'Est. Calories',
                                value: '${(template.estimatedDuration * 8).round()}', // Rough estimate: 8 calories per minute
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

            // Action Buttons
            Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    },
                    child: const Text('Back to Home'),
                  ),
                ),
                const SizedBox(height: AppConstants.smallPadding),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const WorkoutHistoryScreen(),
                        ),
                      );
                    },
                    child: const Text('View History'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    final seconds = duration.inSeconds % 60;

    if (hours > 0) {
      return '${hours}h ${minutes}m ${seconds}s';
    } else if (minutes > 0) {
      return '${minutes}m ${seconds}s';
    } else {
      return '${seconds}s';
    }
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
        Icon(
          icon,
          color: theme.colorScheme.primary,
          size: 32,
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.7),
          ),
        ),
      ],
    );
  }
}