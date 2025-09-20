import 'dart:math';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/auth_models.dart';
import 'database_service.dart';

class AuthService extends ChangeNotifier {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();
  static AuthService get instance => _instance;

  AuthUser? _currentUser;
  String? _currentSessionToken;
  bool _isAuthenticated = false;

  // Getters
  AuthUser? get currentUser => _currentUser;
  String? get sessionToken => _currentSessionToken;
  bool get isAuthenticated => _isAuthenticated && _currentUser != null;

  /// Initialize auth service and check for existing session
  Future<void> initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final sessionToken = prefs.getString('session_token');
      final userId = prefs.getString('user_id');

      if (sessionToken != null && userId != null) {
        // Validate session
        final isValid = await _validateSession(sessionToken, userId);
        if (isValid) {
          _currentSessionToken = sessionToken;
          _currentUser = await DatabaseService.instance.getAuthUser(userId);
          _isAuthenticated = true;
          notifyListeners();
        } else {
          await _clearSession();
        }
      }
    } catch (e) {
      debugPrint('Auth initialization error: $e');
      await _clearSession();
    }
  }

  /// Register new user with email and password
  Future<AuthResult> registerWithEmail({
    required String email,
    required String password,
    required String name,
    required String username,
  }) async {
    try {
      // Check if user already exists
      final existingUser = await DatabaseService.instance.getAuthUserByEmail(email);
      if (existingUser != null) {
        return AuthResult.failure('Email already registered');
      }

      // Check if username already exists
      final existingUsername = await DatabaseService.instance.getAuthUserByUsername(username);
      if (existingUsername != null) {
        return AuthResult.failure('Username already taken');
      }

      // Hash password
      final passwordHash = _hashPassword(password);

      // Create user
      final user = AuthUser(
        email: email.toLowerCase(),
        username: username.toLowerCase(),
        passwordHash: passwordHash,
        name: name,
        isVerified: true, // Auto-verify for demo
        createdAt: DateTime.now(),
        authMethod: AuthMethod.email,
      );

      // Save to database
      final savedUser = await DatabaseService.instance.createAuthUser(user);
      if (savedUser == null) {
        return AuthResult.failure('Failed to create user');
      }

      // Create session
      final sessionToken = await _createSession(savedUser);
      await _saveSession(savedUser.id!, sessionToken);

      _currentUser = savedUser;
      _currentSessionToken = sessionToken;
      _isAuthenticated = true;
      notifyListeners();

      return AuthResult.success(savedUser, sessionToken);
    } catch (e) {
      debugPrint('Registration error: $e');
      return AuthResult.failure('Registration failed: ${e.toString()}');
    }
  }

  /// Login with email and password
  Future<AuthResult> loginWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      // Get user by email
      final user = await DatabaseService.instance.getAuthUserByEmail(email.toLowerCase());
      if (user == null) {
        return AuthResult.failure('User not found');
      }

      // Verify password
      if (!_verifyPassword(password, user.passwordHash!)) {
        return AuthResult.failure('Invalid password');
      }

      // Update last login
      final updatedUser = user.copyWith(lastLoginAt: DateTime.now());
      await DatabaseService.instance.updateAuthUser(updatedUser);

      // Create session
      final sessionToken = await _createSession(updatedUser);
      await _saveSession(updatedUser.id!, sessionToken);

      _currentUser = updatedUser;
      _currentSessionToken = sessionToken;
      _isAuthenticated = true;
      notifyListeners();

      return AuthResult.success(updatedUser, sessionToken);
    } catch (e) {
      debugPrint('Login error: $e');
      return AuthResult.failure('Login failed: ${e.toString()}');
    }
  }

  /// Register new user with mobile number
  Future<AuthResult> registerWithMobile({
    required String mobileNumber,
    required String name,
    required String username,
  }) async {
    try {
      // Check if user already exists
      final existingUser = await DatabaseService.instance.getAuthUserByMobile(mobileNumber);
      if (existingUser != null) {
        return AuthResult.failure('Mobile number already registered');
      }

      // Check if username already exists
      final existingUsername = await DatabaseService.instance.getAuthUserByUsername(username);
      if (existingUsername != null) {
        return AuthResult.failure('Username already taken');
      }

      // Create user (unverified initially)
      final user = AuthUser(
        mobileNumber: mobileNumber,
        username: username.toLowerCase(),
        name: name,
        isVerified: false,
        createdAt: DateTime.now(),
        authMethod: AuthMethod.mobile,
      );

      // Save to database
      final savedUser = await DatabaseService.instance.createAuthUser(user);
      if (savedUser == null) {
        return AuthResult.failure('Failed to create user');
      }

      // Send OTP
      final otpSent = await sendOtp(mobileNumber);
      if (!otpSent) {
        return AuthResult.failure('Failed to send OTP');
      }

      return AuthResult.success(savedUser, '');
    } catch (e) {
      debugPrint('Mobile registration error: $e');
      return AuthResult.failure('Registration failed: ${e.toString()}');
    }
  }

  /// Send OTP to mobile number
  Future<bool> sendOtp(String mobileNumber) async {
    try {
      // Generate 6-digit OTP
      final otp = _generateOtp();
      
      // Create OTP record
      final otpVerification = OtpVerification(
        mobileNumber: mobileNumber,
        otpCode: otp,
        createdAt: DateTime.now(),
        expiresAt: DateTime.now().add(const Duration(minutes: 10)),
      );

      // Save to database
      await DatabaseService.instance.createOtpVerification(otpVerification);

      // In a real app, send SMS here
      // For demo, we'll just log it
      debugPrint('📱 OTP sent to $mobileNumber: $otp');
      
      return true;
    } catch (e) {
      debugPrint('OTP send error: $e');
      return false;
    }
  }

  /// Verify OTP and complete mobile authentication
  Future<AuthResult> verifyOtpAndLogin({
    required String mobileNumber,
    required String otpCode,
  }) async {
    try {
      // Get and validate OTP
      final otpVerification = await DatabaseService.instance.getValidOtp(mobileNumber, otpCode);
      if (otpVerification == null) {
        return AuthResult.failure('Invalid or expired OTP');
      }

      // Mark OTP as used
      await DatabaseService.instance.markOtpAsUsed(otpVerification.id!);

      // Get user
      final user = await DatabaseService.instance.getAuthUserByMobile(mobileNumber);
      if (user == null) {
        return AuthResult.failure('User not found');
      }

      // Update user as verified and last login
      final updatedUser = user.copyWith(
        isVerified: true,
        lastLoginAt: DateTime.now(),
      );
      await DatabaseService.instance.updateAuthUser(updatedUser);

      // Create session
      final sessionToken = await _createSession(updatedUser);
      await _saveSession(updatedUser.id!, sessionToken);

      _currentUser = updatedUser;
      _currentSessionToken = sessionToken;
      _isAuthenticated = true;
      notifyListeners();

      return AuthResult.success(updatedUser, sessionToken);
    } catch (e) {
      debugPrint('OTP verification error: $e');
      return AuthResult.failure('Verification failed: ${e.toString()}');
    }
  }

  /// Login with mobile number (sends OTP)
  Future<AuthResult> loginWithMobile(String mobileNumber) async {
    try {
      // Check if user exists
      final user = await DatabaseService.instance.getAuthUserByMobile(mobileNumber);
      if (user == null) {
        return AuthResult.failure('Mobile number not registered');
      }

      // Send OTP
      final otpSent = await sendOtp(mobileNumber);
      if (!otpSent) {
        return AuthResult.failure('Failed to send OTP');
      }

      return AuthResult.success(user, '');
    } catch (e) {
      debugPrint('Mobile login error: $e');
      return AuthResult.failure('Login failed: ${e.toString()}');
    }
  }

  /// Sign out user
  Future<void> signOut() async {
    try {
      if (_currentSessionToken != null && _currentUser?.id != null) {
        await DatabaseService.instance.invalidateSession(_currentSessionToken!);
      }
      await _clearSession();
    } catch (e) {
      debugPrint('Sign out error: $e');
      await _clearSession();
    }
  }

  /// Private helper methods

  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  bool _verifyPassword(String password, String hash) {
    return _hashPassword(password) == hash;
  }

  String _generateOtp() {
    final random = Random();
    return (100000 + random.nextInt(900000)).toString();
  }

  String _generateSessionToken() {
    final random = Random.secure();
    final bytes = List<int>.generate(32, (i) => random.nextInt(256));
    return base64Url.encode(bytes);
  }

  Future<String> _createSession(AuthUser user) async {
    final sessionToken = _generateSessionToken();
    final session = UserSession(
      userId: user.id!,
      sessionToken: sessionToken,
      createdAt: DateTime.now(),
      expiresAt: DateTime.now().add(const Duration(days: 30)),
      deviceInfo: 'Web Browser',
    );

    await DatabaseService.instance.createUserSession(session);
    return sessionToken;
  }

  Future<bool> _validateSession(String sessionToken, String userId) async {
    try {
      final session = await DatabaseService.instance.getUserSession(sessionToken);
      return session != null && session.isValid && session.userId == userId;
    } catch (e) {
      return false;
    }
  }

  Future<void> _saveSession(String userId, String sessionToken) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_id', userId);
    await prefs.setString('session_token', sessionToken);
  }

  Future<void> _clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_id');
    await prefs.remove('session_token');
    
    _currentUser = null;
    _currentSessionToken = null;
    _isAuthenticated = false;
    notifyListeners();
  }

  /// Mark onboarding as completed for the current user
  Future<void> markOnboardingCompleted() async {
    if (_currentUser == null) return;

    try {
      final updatedUser = _currentUser!.copyWith(onboardingCompleted: true);
      final savedUser = await DatabaseService.instance.updateAuthUser(updatedUser);
      
      if (savedUser != null) {
        _currentUser = savedUser;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error marking onboarding completed: $e');
    }
  }
}