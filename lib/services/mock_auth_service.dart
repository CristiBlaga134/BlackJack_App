import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

// Temporary mock auth service for testing without Firebase
// Replace with real AuthService once Firebase is configured

class MockAuthService {
  static const String _isLoggedInKey = 'isLoggedIn';
  static const String _userIdKey = 'userId';
  static const String _usernameKey = 'username';
  static const String _emailKey = 'email';

  // Simulated current user
  String? _currentUserId;
  UserModel? _currentUserModel;
  bool _initialized = false;

  // Get current user ID (simulated)
  Future<String?> get currentUserId async {
    if (!_initialized) {
      await _initialize();
    }
    return _currentUserId;
  }

  // Initialize user from SharedPreferences
  Future<void> _initialize() async {
    if (_initialized) return;

    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool(_isLoggedInKey) ?? false;

    if (isLoggedIn) {
      _currentUserId = prefs.getString(_userIdKey);
      final username = prefs.getString(_usernameKey) ?? 'Player';
      final email = prefs.getString(_emailKey) ?? '';

      if (_currentUserId != null) {
        _currentUserModel = UserModel(
          uid: _currentUserId!,
          username: username,
          email: email,
        );
      }
    }

    _initialized = true;
  }

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    await _initialize();
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isLoggedInKey) ?? false;
  }

  // Get user data
  Future<UserModel?> getUserData(String uid) async {
    if (_currentUserModel != null && _currentUserModel!.uid == uid) {
      return _currentUserModel;
    }

    final prefs = await SharedPreferences.getInstance();
    final username = prefs.getString(_usernameKey) ?? 'Player';
    final email = prefs.getString(_emailKey) ?? '';

    return UserModel(
      uid: uid,
      username: username,
      email: email,
    );
  }

  // Register with email and password
  Future<UserModel> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String username,
  }) async {
    // Simulate registration delay
    await Future.delayed(const Duration(milliseconds: 500));

    // Basic validation
    if (email.isEmpty || !email.contains('@')) {
      throw 'Please enter a valid email';
    }
    if (password.length < 6) {
      throw 'Password must be at least 6 characters';
    }
    if (username.length < 3) {
      throw 'Username must be at least 3 characters';
    }

    // Generate a simple user ID
    final userId = 'user_${DateTime.now().millisecondsSinceEpoch}';

    // Create user model
    final userModel = UserModel(
      uid: userId,
      username: username,
      email: email,
    );

    // Save to shared preferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isLoggedInKey, true);
    await prefs.setString(_userIdKey, userId);
    await prefs.setString(_usernameKey, username);
    await prefs.setString(_emailKey, email);

    _currentUserId = userId;
    _currentUserModel = userModel;
    _initialized = true;

    return userModel;
  }

  // Sign in with email and password
  Future<UserModel> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    // Simulate login delay
    await Future.delayed(const Duration(milliseconds: 500));

    // Basic validation
    if (email.isEmpty || !email.contains('@')) {
      throw 'Please enter a valid email';
    }
    if (password.isEmpty) {
      throw 'Please enter your password';
    }

    // Check if user exists in shared preferences
    final prefs = await SharedPreferences.getInstance();
    final savedEmail = prefs.getString(_emailKey);

    // For mock auth, we'll accept any credentials after first registration
    // or create a new user if none exists
    if (savedEmail == null || savedEmail.isEmpty) {
      throw 'No account found. Please register first.';
    }

    final userId = prefs.getString(_userIdKey) ?? 'user_mock';
    final username = prefs.getString(_usernameKey) ?? 'Player';

    // Create user model
    final userModel = UserModel(
      uid: userId,
      username: username,
      email: savedEmail,
    );

    // Update login state
    await prefs.setBool(_isLoggedInKey, true);

    _currentUserId = userId;
    _currentUserModel = userModel;
    _initialized = true;

    return userModel;
  }

  // Sign out
  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isLoggedInKey, false);
    _currentUserId = null;
    _currentUserModel = null;
  }
}
