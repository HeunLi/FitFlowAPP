import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

// Auth Service Provider
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

// Current User Provider
final currentUserProvider = StateNotifierProvider<CurrentUserNotifier, UserModel?>((ref) {
  final authService = ref.read(authServiceProvider);
  return CurrentUserNotifier(authService);
});

// Auth State Provider
final authStateProvider = StateNotifierProvider<AuthStateNotifier, AuthState>((ref) {
  final authService = ref.read(authServiceProvider);
  return AuthStateNotifier(authService);
});

// Is Authenticated Provider
final isAuthenticatedProvider = Provider<bool>((ref) {
  final authState = ref.watch(authStateProvider);
  final currentUser = ref.watch(currentUserProvider);
  return authState == AuthState.authenticated && currentUser != null;
});

// Current User Notifier
class CurrentUserNotifier extends StateNotifier<UserModel?> {
  CurrentUserNotifier(this._authService) : super(null) {
    _initialize();
  }

  final AuthService _authService;

  Future<void> _initialize() async {
    await _authService.initialize();
    state = _authService.currentUser;
  }

  Future<bool> createUser({
    required String email,
    required String displayName,
    required DateTime dateOfBirth,
    required Gender gender,
    required double height,
    required double currentWeight,
    double? targetWeight,
    required FitnessLevel fitnessLevel,
    required List<FitnessGoal> fitnessGoals,
    bool isMetricSystem = true,
  }) async {
    final success = await _authService.createUser(
      email: email,
      displayName: displayName,
      dateOfBirth: dateOfBirth,
      gender: gender,
      height: height,
      currentWeight: currentWeight,
      targetWeight: targetWeight,
      fitnessLevel: fitnessLevel,
      fitnessGoals: fitnessGoals,
      isMetricSystem: isMetricSystem,
    );

    if (success) {
      state = _authService.currentUser;
    }

    return success;
  }

  Future<bool> updateUser(UserModel updatedUser) async {
    final success = await _authService.updateUser(updatedUser);

    if (success) {
      state = _authService.currentUser;
    }

    return success;
  }

  Future<bool> updateUserProfile({
    String? displayName,
    double? height,
    double? currentWeight,
    double? targetWeight,
    FitnessLevel? fitnessLevel,
    List<FitnessGoal>? fitnessGoals,
    bool? isMetricSystem,
  }) async {
    final success = await _authService.updateUserProfile(
      displayName: displayName,
      height: height,
      currentWeight: currentWeight,
      targetWeight: targetWeight,
      fitnessLevel: fitnessLevel,
      fitnessGoals: fitnessGoals,
      isMetricSystem: isMetricSystem,
    );

    if (success) {
      state = _authService.currentUser;
    }

    return success;
  }

  Future<void> signOut() async {
    await _authService.signOut();
    state = null;
  }

  Future<bool> deleteAccount() async {
    final success = await _authService.deleteAccount();

    if (success) {
      state = null;
    }

    return success;
  }
}

// Auth State Notifier
class AuthStateNotifier extends StateNotifier<AuthState> {
  AuthStateNotifier(this._authService) : super(AuthState.loading) {
    _initialize();
  }

  final AuthService _authService;

  Future<void> _initialize() async {
    await _authService.initialize();
    state = _authService.authState;
  }

  void setAuthState(AuthState newState) {
    state = newState;
  }
}

// User Profile Form Provider (for form validation)
final userProfileFormProvider = StateNotifierProvider<UserProfileFormNotifier, UserProfileFormState>((ref) {
  return UserProfileFormNotifier();
});

class UserProfileFormState {
  final String email;
  final String displayName;
  final DateTime? dateOfBirth;
  final Gender? gender;
  final double? height;
  final double? currentWeight;
  final double? targetWeight;
  final FitnessLevel? fitnessLevel;
  final List<FitnessGoal> fitnessGoals;
  final bool isMetricSystem;
  final Map<String, String> errors;
  final bool isValid;

  const UserProfileFormState({
    this.email = '',
    this.displayName = '',
    this.dateOfBirth,
    this.gender,
    this.height,
    this.currentWeight,
    this.targetWeight,
    this.fitnessLevel,
    this.fitnessGoals = const [],
    this.isMetricSystem = true,
    this.errors = const {},
    this.isValid = false,
  });

  UserProfileFormState copyWith({
    String? email,
    String? displayName,
    DateTime? dateOfBirth,
    Gender? gender,
    double? height,
    double? currentWeight,
    double? targetWeight,
    FitnessLevel? fitnessLevel,
    List<FitnessGoal>? fitnessGoals,
    bool? isMetricSystem,
    Map<String, String>? errors,
    bool? isValid,
  }) {
    return UserProfileFormState(
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      height: height ?? this.height,
      currentWeight: currentWeight ?? this.currentWeight,
      targetWeight: targetWeight ?? this.targetWeight,
      fitnessLevel: fitnessLevel ?? this.fitnessLevel,
      fitnessGoals: fitnessGoals ?? this.fitnessGoals,
      isMetricSystem: isMetricSystem ?? this.isMetricSystem,
      errors: errors ?? this.errors,
      isValid: isValid ?? this.isValid,
    );
  }
}

class UserProfileFormNotifier extends StateNotifier<UserProfileFormState> {
  UserProfileFormNotifier() : super(const UserProfileFormState()) {
    _validate();
  }

  final AuthService _authService = AuthService();

  void updateEmail(String email) {
    state = state.copyWith(email: email);
    _validate();
  }

  void updateDisplayName(String displayName) {
    state = state.copyWith(displayName: displayName);
    _validate();
  }

  void updateDateOfBirth(DateTime dateOfBirth) {
    state = state.copyWith(dateOfBirth: dateOfBirth);
    _validate();
  }

  void updateGender(Gender gender) {
    state = state.copyWith(gender: gender);
    _validate();
  }

  void updateHeight(double height) {
    state = state.copyWith(height: height);
    _validate();
  }

  void updateCurrentWeight(double currentWeight) {
    state = state.copyWith(currentWeight: currentWeight);
    _validate();
  }

  void updateTargetWeight(double? targetWeight) {
    state = state.copyWith(targetWeight: targetWeight);
    _validate();
  }

  void updateFitnessLevel(FitnessLevel fitnessLevel) {
    state = state.copyWith(fitnessLevel: fitnessLevel);
    _validate();
  }

  void updateFitnessGoals(List<FitnessGoal> fitnessGoals) {
    state = state.copyWith(fitnessGoals: fitnessGoals);
    _validate();
  }

  void updateIsMetricSystem(bool isMetricSystem) {
    state = state.copyWith(isMetricSystem: isMetricSystem);
    _validate();
  }

  void reset() {
    state = const UserProfileFormState();
  }

  void loadFromUser(UserModel user) {
    state = UserProfileFormState(
      email: user.email,
      displayName: user.displayName,
      dateOfBirth: user.dateOfBirth,
      gender: user.gender,
      height: user.height,
      currentWeight: user.currentWeight,
      targetWeight: user.targetWeight,
      fitnessLevel: user.fitnessLevel,
      fitnessGoals: user.fitnessGoals,
      isMetricSystem: user.isMetricSystem,
    );
    _validate();
  }

  void _validate() {
    final errors = <String, String>{};

    // Email validation
    if (state.email.isEmpty) {
      errors['email'] = 'Email is required';
    } else if (!_authService.isValidEmail(state.email)) {
      errors['email'] = 'Please enter a valid email';
    }

    // Display name validation
    if (state.displayName.isEmpty) {
      errors['displayName'] = 'Display name is required';
    } else if (!_authService.isValidDisplayName(state.displayName)) {
      errors['displayName'] = 'Display name must be at least 2 characters';
    }

    // Date of birth validation
    if (state.dateOfBirth == null) {
      errors['dateOfBirth'] = 'Date of birth is required';
    } else if (!_authService.isValidAge(state.dateOfBirth!)) {
      errors['dateOfBirth'] = 'Age must be between 13 and 120 years';
    }

    // Gender validation
    if (state.gender == null) {
      errors['gender'] = 'Gender is required';
    }

    // Height validation
    if (state.height == null) {
      errors['height'] = 'Height is required';
    } else if (!_authService.isValidHeight(state.height!)) {
      errors['height'] = 'Height must be between 100-250 cm';
    }

    // Current weight validation
    if (state.currentWeight == null) {
      errors['currentWeight'] = 'Current weight is required';
    } else if (!_authService.isValidWeight(state.currentWeight!)) {
      errors['currentWeight'] = 'Weight must be between 30-300 kg';
    }

    // Target weight validation (optional)
    if (state.targetWeight != null && !_authService.isValidWeight(state.targetWeight!)) {
      errors['targetWeight'] = 'Target weight must be between 30-300 kg';
    }

    // Fitness level validation
    if (state.fitnessLevel == null) {
      errors['fitnessLevel'] = 'Fitness level is required';
    }

    // Fitness goals validation
    if (state.fitnessGoals.isEmpty) {
      errors['fitnessGoals'] = 'At least one fitness goal is required';
    }

    final isValid = errors.isEmpty;

    state = state.copyWith(
      errors: errors,
      isValid: isValid,
    );
  }
}