import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../home/home_screen.dart';

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();
  int _currentStep = 0;

  // Form controllers
  final _emailController = TextEditingController();
  final _nameController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  final _targetWeightController = TextEditingController();

  // Form values
  DateTime? _dateOfBirth;
  Gender? _selectedGender;
  FitnessLevel? _selectedFitnessLevel;
  Set<FitnessGoal> _selectedGoals = {};
  bool _isMetricSystem = true;

  @override
  void initState() {
    super.initState();
    // Load any existing form data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final formState = ref.read(userProfileFormProvider);

      _emailController.text = formState.email;
      _nameController.text = formState.displayName;
      if (formState.height != null) {
        _heightController.text = formState.height.toString();
      }
      if (formState.currentWeight != null) {
        _weightController.text = formState.currentWeight.toString();
      }
      if (formState.targetWeight != null) {
        _targetWeightController.text = formState.targetWeight.toString();
      }

      _dateOfBirth = formState.dateOfBirth;
      _selectedGender = formState.gender;
      _selectedFitnessLevel = formState.fitnessLevel;
      _selectedGoals = formState.fitnessGoals.toSet();
      _isMetricSystem = formState.isMetricSystem;
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _nameController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _targetWeightController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final formState = ref.watch(userProfileFormProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile Setup'),
        leading: _currentStep > 0
            ? IconButton(
                onPressed: () => setState(() => _currentStep--),
                icon: const Icon(Icons.arrow_back),
              )
            : null,
        actions: [
          TextButton(
            onPressed: _currentStep < 2 ? _nextStep : _completeSetup,
            child: Text(
              _currentStep < 2 ? 'Next' : 'Complete',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.primary,
              ),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            // Progress Indicator
            LinearProgressIndicator(
              value: (_currentStep + 1) / 3,
              backgroundColor: theme.colorScheme.surfaceVariant,
            ),

            // Form Content
            Expanded(
              child: Scrollbar(
                controller: _scrollController,
                child: SingleChildScrollView(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(AppConstants.defaultPadding),
                  child: _buildCurrentStep(theme, formState),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentStep(ThemeData theme, UserProfileFormState formState) {
    switch (_currentStep) {
      case 0:
        return _buildBasicInfoStep(theme, formState);
      case 1:
        return _buildPhysicalInfoStep(theme, formState);
      case 2:
        return _buildGoalsStep(theme, formState);
      default:
        return Container();
    }
  }

  Widget _buildBasicInfoStep(ThemeData theme, UserProfileFormState formState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Basic Information',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: AppConstants.smallPadding),
        Text(
          'Let\'s start with some basic information about you.',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.7),
          ),
        ),
        const SizedBox(height: AppConstants.largePadding),

        // Email Field
        TextFormField(
          controller: _emailController,
          decoration: const InputDecoration(
            labelText: 'Email Address',
            hintText: 'Enter your email',
            prefixIcon: Icon(Icons.email),
          ),
          keyboardType: TextInputType.emailAddress,
          validator: (value) => formState.errors['email'],
          onChanged: (value) {
            ref.read(userProfileFormProvider.notifier).updateEmail(value);
          },
        ),
        const SizedBox(height: AppConstants.defaultPadding),

        // Display Name Field
        TextFormField(
          controller: _nameController,
          decoration: const InputDecoration(
            labelText: 'Display Name',
            hintText: 'Enter your name',
            prefixIcon: Icon(Icons.person),
          ),
          validator: (value) => formState.errors['displayName'],
          onChanged: (value) {
            ref.read(userProfileFormProvider.notifier).updateDisplayName(value);
          },
        ),
        const SizedBox(height: AppConstants.defaultPadding),

        // Date of Birth Field
        InkWell(
          onTap: _selectDateOfBirth,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
            decoration: BoxDecoration(
              border: Border.all(color: theme.colorScheme.outline),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  color: theme.colorScheme.onSurface.withOpacity(0.6),
                ),
                const SizedBox(width: 12),
                Text(
                  _dateOfBirth != null
                      ? '${_dateOfBirth!.day}/${_dateOfBirth!.month}/${_dateOfBirth!.year}'
                      : 'Select Date of Birth',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: _dateOfBirth != null
                        ? theme.colorScheme.onSurface
                        : theme.colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (formState.errors['dateOfBirth'] != null) ...[
          const SizedBox(height: 4),
          Text(
            formState.errors['dateOfBirth']!,
            style: TextStyle(
              color: theme.colorScheme.error,
              fontSize: 12,
            ),
          ),
        ],
        const SizedBox(height: AppConstants.defaultPadding),

        // Gender Selection
        Text(
          'Gender',
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: AppConstants.smallPadding),
        Wrap(
          spacing: 8,
          children: Gender.values.map((gender) {
            return ChoiceChip(
              label: Text(_formatGender(gender)),
              selected: _selectedGender == gender,
              onSelected: (selected) {
                if (selected) {
                  setState(() => _selectedGender = gender);
                  ref.read(userProfileFormProvider.notifier).updateGender(gender);
                }
              },
            );
          }).toList(),
        ),
        if (formState.errors['gender'] != null) ...[
          const SizedBox(height: 4),
          Text(
            formState.errors['gender']!,
            style: TextStyle(
              color: theme.colorScheme.error,
              fontSize: 12,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPhysicalInfoStep(ThemeData theme, UserProfileFormState formState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Physical Information',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: AppConstants.smallPadding),
        Text(
          'Help us personalize your fitness recommendations.',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.7),
          ),
        ),
        const SizedBox(height: AppConstants.largePadding),

        // Unit System Toggle
        SwitchListTile(
          title: const Text('Use Metric System'),
          subtitle: Text(_isMetricSystem ? 'cm, kg' : 'ft, lbs'),
          value: _isMetricSystem,
          onChanged: (value) {
            setState(() => _isMetricSystem = value);
            ref.read(userProfileFormProvider.notifier).updateIsMetricSystem(value);
          },
        ),
        const SizedBox(height: AppConstants.defaultPadding),

        // Height Field
        TextFormField(
          controller: _heightController,
          decoration: InputDecoration(
            labelText: 'Height',
            hintText: _isMetricSystem ? 'Enter height in cm' : 'Enter height in inches',
            prefixIcon: const Icon(Icons.height),
            suffixText: _isMetricSystem ? 'cm' : 'in',
          ),
          keyboardType: TextInputType.number,
          validator: (value) => formState.errors['height'],
          onChanged: (value) {
            final height = double.tryParse(value);
            if (height != null) {
              ref.read(userProfileFormProvider.notifier).updateHeight(height);
            }
          },
        ),
        const SizedBox(height: AppConstants.defaultPadding),

        // Current Weight Field
        TextFormField(
          controller: _weightController,
          decoration: InputDecoration(
            labelText: 'Current Weight',
            hintText: _isMetricSystem ? 'Enter weight in kg' : 'Enter weight in lbs',
            prefixIcon: const Icon(Icons.monitor_weight),
            suffixText: _isMetricSystem ? 'kg' : 'lbs',
          ),
          keyboardType: TextInputType.number,
          validator: (value) => formState.errors['currentWeight'],
          onChanged: (value) {
            final weight = double.tryParse(value);
            if (weight != null) {
              ref.read(userProfileFormProvider.notifier).updateCurrentWeight(weight);
            }
          },
        ),
        const SizedBox(height: AppConstants.defaultPadding),

        // Target Weight Field (Optional)
        TextFormField(
          controller: _targetWeightController,
          decoration: InputDecoration(
            labelText: 'Target Weight (Optional)',
            hintText: _isMetricSystem ? 'Enter target weight in kg' : 'Enter target weight in lbs',
            prefixIcon: const Icon(Icons.flag),
            suffixText: _isMetricSystem ? 'kg' : 'lbs',
          ),
          keyboardType: TextInputType.number,
          validator: (value) => formState.errors['targetWeight'],
          onChanged: (value) {
            final weight = double.tryParse(value);
            ref.read(userProfileFormProvider.notifier).updateTargetWeight(weight);
          },
        ),
        const SizedBox(height: AppConstants.defaultPadding),

        // Fitness Level
        Text(
          'Current Fitness Level',
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: AppConstants.smallPadding),
        Column(
          children: FitnessLevel.values.map((level) {
            return RadioListTile<FitnessLevel>(
              title: Text(_formatFitnessLevel(level)),
              subtitle: Text(_getFitnessLevelDescription(level)),
              value: level,
              groupValue: _selectedFitnessLevel,
              onChanged: (value) {
                setState(() => _selectedFitnessLevel = value);
                if (value != null) {
                  ref.read(userProfileFormProvider.notifier).updateFitnessLevel(value);
                }
              },
            );
          }).toList(),
        ),
        if (formState.errors['fitnessLevel'] != null) ...[
          Text(
            formState.errors['fitnessLevel']!,
            style: TextStyle(
              color: theme.colorScheme.error,
              fontSize: 12,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildGoalsStep(ThemeData theme, UserProfileFormState formState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Fitness Goals',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: AppConstants.smallPadding),
        Text(
          'Select your fitness goals. You can choose multiple options.',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.7),
          ),
        ),
        const SizedBox(height: AppConstants.largePadding),

        // Fitness Goals
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: FitnessGoal.values.map((goal) {
            final isSelected = _selectedGoals.contains(goal);
            return FilterChip(
              label: Text(_formatFitnessGoal(goal)),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    _selectedGoals.add(goal);
                  } else {
                    _selectedGoals.remove(goal);
                  }
                });
                ref.read(userProfileFormProvider.notifier).updateFitnessGoals(_selectedGoals.toList());
              },
            );
          }).toList(),
        ),
        if (formState.errors['fitnessGoals'] != null) ...[
          const SizedBox(height: 8),
          Text(
            formState.errors['fitnessGoals']!,
            style: TextStyle(
              color: theme.colorScheme.error,
              fontSize: 12,
            ),
          ),
        ],
        const SizedBox(height: AppConstants.largePadding),

        // Summary Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.person,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Profile Summary',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppConstants.defaultPadding),

                _buildSummaryItem('Name', _nameController.text),
                _buildSummaryItem('Age', _dateOfBirth != null ? '${DateTime.now().difference(_dateOfBirth!).inDays ~/ 365} years' : 'Not set'),
                _buildSummaryItem('Height', _heightController.text.isNotEmpty ? '${_heightController.text} ${_isMetricSystem ? 'cm' : 'in'}' : 'Not set'),
                _buildSummaryItem('Weight', _weightController.text.isNotEmpty ? '${_weightController.text} ${_isMetricSystem ? 'kg' : 'lbs'}' : 'Not set'),
                _buildSummaryItem('Fitness Level', _selectedFitnessLevel != null ? _formatFitnessLevel(_selectedFitnessLevel!) : 'Not set'),
                _buildSummaryItem('Goals', _selectedGoals.isNotEmpty ? _selectedGoals.map(_formatFitnessGoal).join(', ') : 'Not set'),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }

  void _nextStep() {
    if (_validateCurrentStep()) {
      setState(() => _currentStep++);
    }
  }

  bool _validateCurrentStep() {
    switch (_currentStep) {
      case 0:
        return _emailController.text.isNotEmpty &&
               _nameController.text.isNotEmpty &&
               _dateOfBirth != null &&
               _selectedGender != null;
      case 1:
        return _heightController.text.isNotEmpty &&
               _weightController.text.isNotEmpty &&
               _selectedFitnessLevel != null;
      case 2:
        return _selectedGoals.isNotEmpty;
      default:
        return true;
    }
  }

  Future<void> _completeSetup() async {
    if (!_validateCurrentStep()) return;

    try {
      final success = await ref.read(currentUserProvider.notifier).createUser(
        email: _emailController.text.trim(),
        displayName: _nameController.text.trim(),
        dateOfBirth: _dateOfBirth!,
        gender: _selectedGender!,
        height: double.parse(_heightController.text),
        currentWeight: double.parse(_weightController.text),
        targetWeight: _targetWeightController.text.isNotEmpty
            ? double.parse(_targetWeightController.text)
            : null,
        fitnessLevel: _selectedFitnessLevel!,
        fitnessGoals: _selectedGoals.toList(),
        isMetricSystem: _isMetricSystem,
      );

      if (success && mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const HomeScreen(),
          ),
        );
      }
      // On failure, remain on the screen for user to retry
    } catch (e) {
      // On error, remain on the screen for user to retry
    }
  }

  Future<void> _selectDateOfBirth() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? DateTime.now().subtract(const Duration(days: 365 * 25)),
      firstDate: DateTime.now().subtract(const Duration(days: 365 * 100)),
      lastDate: DateTime.now().subtract(const Duration(days: 365 * 13)),
    );

    if (picked != null && picked != _dateOfBirth) {
      setState(() => _dateOfBirth = picked);
      ref.read(userProfileFormProvider.notifier).updateDateOfBirth(picked);
    }
  }

  String _formatGender(Gender gender) {
    switch (gender) {
      case Gender.male:
        return 'Male';
      case Gender.female:
        return 'Female';
      case Gender.other:
        return 'Other';
    }
  }

  String _formatFitnessLevel(FitnessLevel level) {
    switch (level) {
      case FitnessLevel.beginner:
        return 'Beginner';
      case FitnessLevel.intermediate:
        return 'Intermediate';
      case FitnessLevel.advanced:
        return 'Advanced';
    }
  }

  String _getFitnessLevelDescription(FitnessLevel level) {
    switch (level) {
      case FitnessLevel.beginner:
        return 'New to fitness or returning after a break';
      case FitnessLevel.intermediate:
        return 'Regular exercise routine for 6+ months';
      case FitnessLevel.advanced:
        return 'Experienced with consistent training for 2+ years';
    }
  }

  String _formatFitnessGoal(FitnessGoal goal) {
    switch (goal) {
      case FitnessGoal.weightLoss:
        return 'Weight Loss';
      case FitnessGoal.muscleGain:
        return 'Muscle Gain';
      case FitnessGoal.generalFitness:
        return 'General Fitness';
      case FitnessGoal.endurance:
        return 'Endurance';
      case FitnessGoal.strength:
        return 'Strength';
      case FitnessGoal.flexibility:
        return 'Flexibility';
    }
  }
}