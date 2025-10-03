import '../models/user_model.dart';
import 'local_storage_service.dart';

enum AuthState { authenticated, unauthenticated, loading }

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final LocalStorageService _localStorage = LocalStorageService();

  UserModel? _currentUser;
  AuthState _authState = AuthState.loading;

  UserModel? get currentUser => _currentUser;
  AuthState get authState => _authState;
  bool get isAuthenticated => _authState == AuthState.authenticated && _currentUser != null;
  String get currentUserId => _currentUser?.id ?? '';

  Future<void> initialize() async {
    try {
      _authState = AuthState.loading;
      _currentUser = await _localStorage.loadUser();

      if (_currentUser != null) {
        _authState = AuthState.authenticated;
      } else {
        _authState = AuthState.unauthenticated;
      }
    } catch (e) {
      print('Error initializing auth service: $e');
      _authState = AuthState.unauthenticated;
    }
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
    try {
      _authState = AuthState.loading;

      final now = DateTime.now();
      final user = UserModel(
        id: _generateUserId(),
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
        createdAt: now,
        updatedAt: now,
        isOnboardingComplete: true,
      );

      await _localStorage.saveUser(user);
      _currentUser = user;
      _authState = AuthState.authenticated;

      return true;
    } catch (e) {
      print('Error creating user: $e');
      _authState = AuthState.unauthenticated;
      return false;
    }
  }

  Future<bool> updateUser(UserModel updatedUser) async {
    try {
      final user = updatedUser.copyWith(
        updatedAt: DateTime.now(),
      );

      await _localStorage.saveUser(user);
      _currentUser = user;
      return true;
    } catch (e) {
      print('Error updating user: $e');
      return false;
    }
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
    if (_currentUser == null) return false;

    final updatedUser = _currentUser!.copyWith(
      displayName: displayName,
      height: height,
      currentWeight: currentWeight,
      targetWeight: targetWeight,
      fitnessLevel: fitnessLevel,
      fitnessGoals: fitnessGoals,
      isMetricSystem: isMetricSystem,
      updatedAt: DateTime.now(),
    );

    return await updateUser(updatedUser);
  }

  Future<void> signOut() async {
    try {
      await _localStorage.clearAllData();
      _currentUser = null;
      _authState = AuthState.unauthenticated;
    } catch (e) {
      print('Error signing out: $e');
    }
  }

  Future<bool> deleteAccount() async {
    try {
      await _localStorage.clearAllData();
      _currentUser = null;
      _authState = AuthState.unauthenticated;
      return true;
    } catch (e) {
      print('Error deleting account: $e');
      return false;
    }
  }

  // Helper methods
  String _generateUserId() {
    return 'user_${DateTime.now().millisecondsSinceEpoch}_${_generateRandomString(8)}';
  }

  String _generateRandomString(int length) {
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final random = DateTime.now().millisecondsSinceEpoch;
    return List.generate(length, (index) => chars[random % chars.length]).join();
  }

  // Validation helpers
  bool isValidEmail(String email) {
    return RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email);
  }

  bool isValidDisplayName(String name) {
    return name.trim().length >= 2;
  }

  bool isValidHeight(double height) {
    return height >= 100 && height <= 250; // cm
  }

  bool isValidWeight(double weight) {
    return weight >= 30 && weight <= 300; // kg
  }

  bool isValidAge(DateTime dateOfBirth) {
    final age = DateTime.now().difference(dateOfBirth).inDays ~/ 365;
    return age >= 13 && age <= 120;
  }

  // Mock authentication methods for future Firebase integration
  Future<bool> signInWithEmail(String email, String password) async {
    // This will be replaced with Firebase Auth
    throw UnimplementedError('Email authentication not implemented yet');
  }

  Future<bool> signInWithGoogle() async {
    // This will be replaced with Firebase Auth + Google Sign In
    throw UnimplementedError('Google authentication not implemented yet');
  }

  Future<bool> signInWithApple() async {
    // This will be replaced with Firebase Auth + Apple Sign In
    throw UnimplementedError('Apple authentication not implemented yet');
  }

  Future<bool> resetPassword(String email) async {
    // This will be replaced with Firebase Auth
    throw UnimplementedError('Password reset not implemented yet');
  }
}