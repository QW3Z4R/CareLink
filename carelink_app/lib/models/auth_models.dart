import 'package:flutter/foundation.dart';

/// Authentication user model
class AuthUser {
  final String? id;
  final String? email;
  final String? mobileNumber;
  final String? username;
  final String? passwordHash;
  final String name;
  final bool isVerified;
  final bool onboardingCompleted;
  final DateTime createdAt;
  final DateTime? lastLoginAt;
  final AuthMethod authMethod;

  AuthUser({
    this.id,
    this.email,
    this.mobileNumber,
    this.username,
    this.passwordHash,
    required this.name,
    this.isVerified = false,
    this.onboardingCompleted = false,
    required this.createdAt,
    this.lastLoginAt,
    required this.authMethod,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'mobile_number': mobileNumber,
      'username': username,
      'password_hash': passwordHash,
      'name': name,
      'is_verified': isVerified ? 1 : 0,
      'onboarding_completed': onboardingCompleted ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
      'last_login_at': lastLoginAt?.toIso8601String(),
      'auth_method': authMethod.name,
    };
  }

  factory AuthUser.fromMap(Map<String, dynamic> map) {
    return AuthUser(
      id: map['id']?.toString(),
      email: map['email'],
      mobileNumber: map['mobile_number'],
      username: map['username'],
      passwordHash: map['password_hash'],
      name: map['name'] ?? '',
      isVerified: (map['is_verified'] ?? 0) == 1,
      onboardingCompleted: (map['onboarding_completed'] ?? 0) == 1,
      createdAt: DateTime.parse(map['created_at']),
      lastLoginAt: map['last_login_at'] != null 
          ? DateTime.parse(map['last_login_at']) 
          : null,
      authMethod: AuthMethod.values.firstWhere(
        (method) => method.name == map['auth_method'],
        orElse: () => AuthMethod.email,
      ),
    );
  }

  AuthUser copyWith({
    String? id,
    String? email,
    String? mobileNumber,
    String? username,
    String? passwordHash,
    String? name,
    bool? isVerified,
    bool? onboardingCompleted,
    DateTime? createdAt,
    DateTime? lastLoginAt,
    AuthMethod? authMethod,
  }) {
    return AuthUser(
      id: id ?? this.id,
      email: email ?? this.email,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      username: username ?? this.username,
      passwordHash: passwordHash ?? this.passwordHash,
      name: name ?? this.name,
      isVerified: isVerified ?? this.isVerified,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      authMethod: authMethod ?? this.authMethod,
    );
  }
}

/// OTP verification model
class OtpVerification {
  final String? id;
  final String mobileNumber;
  final String otpCode;
  final DateTime createdAt;
  final DateTime expiresAt;
  final bool isUsed;
  final String? userId;

  OtpVerification({
    this.id,
    required this.mobileNumber,
    required this.otpCode,
    required this.createdAt,
    required this.expiresAt,
    this.isUsed = false,
    this.userId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'mobile_number': mobileNumber,
      'otp_code': otpCode,
      'created_at': createdAt.toIso8601String(),
      'expires_at': expiresAt.toIso8601String(),
      'is_used': isUsed ? 1 : 0,
      'user_id': userId,
    };
  }

  factory OtpVerification.fromMap(Map<String, dynamic> map) {
    return OtpVerification(
      id: map['id']?.toString(),
      mobileNumber: map['mobile_number'],
      otpCode: map['otp_code'],
      createdAt: DateTime.parse(map['created_at']),
      expiresAt: DateTime.parse(map['expires_at']),
      isUsed: (map['is_used'] ?? 0) == 1,
      userId: map['user_id']?.toString(),
    );
  }

  bool get isExpired => DateTime.now().isAfter(expiresAt);
  bool get isValid => !isUsed && !isExpired;

  OtpVerification copyWith({
    String? id,
    String? mobileNumber,
    String? otpCode,
    DateTime? createdAt,
    DateTime? expiresAt,
    bool? isUsed,
    String? userId,
  }) {
    return OtpVerification(
      id: id ?? this.id,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      otpCode: otpCode ?? this.otpCode,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      isUsed: isUsed ?? this.isUsed,
      userId: userId ?? this.userId,
    );
  }
}

/// User session model
class UserSession {
  final String? id;
  final String userId;
  final String sessionToken;
  final DateTime createdAt;
  final DateTime expiresAt;
  final bool isActive;
  final String? deviceInfo;

  UserSession({
    this.id,
    required this.userId,
    required this.sessionToken,
    required this.createdAt,
    required this.expiresAt,
    this.isActive = true,
    this.deviceInfo,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'session_token': sessionToken,
      'created_at': createdAt.toIso8601String(),
      'expires_at': expiresAt.toIso8601String(),
      'is_active': isActive ? 1 : 0,
      'device_info': deviceInfo,
    };
  }

  factory UserSession.fromMap(Map<String, dynamic> map) {
    return UserSession(
      id: map['id']?.toString(),
      userId: map['user_id'],
      sessionToken: map['session_token'],
      createdAt: DateTime.parse(map['created_at']),
      expiresAt: DateTime.parse(map['expires_at']),
      isActive: (map['is_active'] ?? 1) == 1,
      deviceInfo: map['device_info'],
    );
  }

  bool get isExpired => DateTime.now().isAfter(expiresAt);
  bool get isValid => isActive && !isExpired;

  UserSession copyWith({
    String? id,
    String? userId,
    String? sessionToken,
    DateTime? createdAt,
    DateTime? expiresAt,
    bool? isActive,
    String? deviceInfo,
  }) {
    return UserSession(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      sessionToken: sessionToken ?? this.sessionToken,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      isActive: isActive ?? this.isActive,
      deviceInfo: deviceInfo ?? this.deviceInfo,
    );
  }
}

/// Authentication methods enum
enum AuthMethod {
  email,
  mobile,
}

/// Authentication result
class AuthResult {
  final bool success;
  final AuthUser? user;
  final String? error;
  final String? sessionToken;

  AuthResult({
    required this.success,
    this.user,
    this.error,
    this.sessionToken,
  });

  bool get isSuccess => success;

  factory AuthResult.success(AuthUser user, String sessionToken) {
    return AuthResult(
      success: true,
      user: user,
      sessionToken: sessionToken,
    );
  }

  factory AuthResult.failure(String error) {
    return AuthResult(
      success: false,
      error: error,
    );
  }
}