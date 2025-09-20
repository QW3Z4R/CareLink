import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:postgres/postgres.dart';
import '../models/models.dart';
import '../models/auth_models.dart';
import '../config/database_config.dart';
import 'auth_service.dart';

class DatabaseService extends ChangeNotifier {
  static final DatabaseService _instance = DatabaseService._internal();
  static DatabaseService get instance => _instance;
  DatabaseService._internal();

  PostgreSQLConnection? _connection;
  bool _isInitialized = false;

  // Fallback in-memory storage for when PostgreSQL is not available
  final List<User> _users = [];
  final List<MoodEntry> _moodEntries = [];
  final List<Habit> _habits = [];
  final List<Assessment> _assessments = [];
  final List<ScreenTimeLog> _screenTimeLogs = [];
  final List<CommunityPost> _communityPosts = [];
  
  // Authentication related lists
  final List<AuthUser> _authUsers = [];
  final List<OtpVerification> _otpVerifications = [];
  final List<UserSession> _userSessions = [];

  bool get isConnectedToPostgres => _connection != null;

  Future<void> initializeDatabase() async {
    if (_isInitialized) return;
    
    try {
      // Try to connect to PostgreSQL
      await _connectToPostgres();
      if (_connection != null) {
        debugPrint('✅ Connected to PostgreSQL database: ${DatabaseConfig.database}');
        await _createTablesIfNotExists();
        await _createDemoDataInPostgres();
      } else {
        debugPrint('⚠️ PostgreSQL connection failed, using in-memory storage');
        _createDemoData();
      }
    } catch (e) {
      debugPrint('❌ Database initialization error: $e');
      debugPrint('⚠️ Falling back to in-memory storage');
      _createDemoData();
    }
    
    _isInitialized = true;
  }

  Future<void> _connectToPostgres() async {
    try {
      _connection = PostgreSQLConnection(
        DatabaseConfig.host,
        DatabaseConfig.port,
        DatabaseConfig.database,
        username: DatabaseConfig.username,
        password: DatabaseConfig.password,
        useSSL: DatabaseConfig.sslEnabled,
        timeoutInSeconds: DatabaseConfig.connectionTimeoutSeconds,
        queryTimeoutInSeconds: DatabaseConfig.queryTimeoutSeconds,
      );
      
      await _connection!.open();
      
      // Create auth_users table if it doesn't exist
      await _connection!.execute('''
        CREATE TABLE IF NOT EXISTS auth_users (
          id SERIAL PRIMARY KEY,
          email VARCHAR(255) UNIQUE,
          mobile_number VARCHAR(20) UNIQUE,
          password_hash VARCHAR(255),
          name VARCHAR(255) NOT NULL,
          is_verified BOOLEAN DEFAULT FALSE,
          onboarding_completed BOOLEAN DEFAULT FALSE,
          created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
          last_login_at TIMESTAMP,
          auth_method VARCHAR(20) NOT NULL
        );
      ''');
      
    } catch (e) {
      debugPrint('PostgreSQL connection error: $e');
      _connection = null;
    }
  }

  Future<void> _createTablesIfNotExists() async {
    if (_connection == null) return;

    try {
      // Create auth_users table
      await _connection!.execute('''
        CREATE TABLE IF NOT EXISTS auth_users (
          id VARCHAR(255) PRIMARY KEY,
          email VARCHAR(255) UNIQUE,
          mobile_number VARCHAR(20) UNIQUE,
          password_hash VARCHAR(255),
          name VARCHAR(255) NOT NULL,
          is_verified BOOLEAN DEFAULT FALSE,
          onboarding_completed BOOLEAN DEFAULT FALSE,
          created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
          last_login_at TIMESTAMP,
          auth_method VARCHAR(50) DEFAULT 'email'
        )
      ''');

      // Create user sessions table
      await _connection!.execute('''
        CREATE TABLE IF NOT EXISTS user_sessions (
          id SERIAL PRIMARY KEY,
          user_id VARCHAR(255) REFERENCES auth_users(id) ON DELETE CASCADE,
          session_token VARCHAR(255) UNIQUE NOT NULL,
          created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
          expires_at TIMESTAMP NOT NULL,
          is_active BOOLEAN DEFAULT TRUE
        )
      ''');

      // Create OTP verifications table
      await _connection!.execute('''
        CREATE TABLE IF NOT EXISTS otp_verifications (
          id SERIAL PRIMARY KEY,
          identifier VARCHAR(255) NOT NULL,
          otp_code VARCHAR(10) NOT NULL,
          purpose VARCHAR(50) NOT NULL,
          created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
          expires_at TIMESTAMP NOT NULL,
          is_verified BOOLEAN DEFAULT FALSE,
          attempts INTEGER DEFAULT 0
        )
      ''');

      // Create users table for profile data
      await _connection!.execute('''
        CREATE TABLE IF NOT EXISTS users (
          id SERIAL PRIMARY KEY,
          auth_user_id VARCHAR(255) REFERENCES auth_users(id) ON DELETE CASCADE,
          name VARCHAR(255) NOT NULL,
          email VARCHAR(255),
          wellbeing_goals TEXT[],
          created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
      ''');

      // Create other tables as needed
      await _connection!.execute('''
        CREATE TABLE IF NOT EXISTS mood_entries (
          id SERIAL PRIMARY KEY,
          user_id INTEGER REFERENCES users(id) ON DELETE CASCADE,
          mood VARCHAR(50) NOT NULL,
          notes TEXT,
          rating INTEGER CHECK (rating >= 1 AND rating <= 10),
          timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
      ''');

      await _connection!.execute('''
        CREATE TABLE IF NOT EXISTS habits (
          id SERIAL PRIMARY KEY,
          user_id INTEGER REFERENCES users(id) ON DELETE CASCADE,
          name VARCHAR(255) NOT NULL,
          description TEXT,
          category VARCHAR(100),
          target_frequency INTEGER DEFAULT 1 CHECK (target_frequency > 0),
          current_streak INTEGER DEFAULT 0 CHECK (current_streak >= 0),
          best_streak INTEGER DEFAULT 0 CHECK (best_streak >= 0),
          is_completed BOOLEAN DEFAULT FALSE,
          created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
      ''');

      await _connection!.execute('''
        CREATE TABLE IF NOT EXISTS assessments (
          id SERIAL PRIMARY KEY,
          user_id INTEGER REFERENCES users(id) ON DELETE CASCADE,
          type VARCHAR(100) NOT NULL,
          scores JSONB,
          total_score INTEGER NOT NULL CHECK (total_score >= 0),
          recommendation TEXT,
          timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
      ''');

      await _connection!.execute('''
        CREATE TABLE IF NOT EXISTS screen_time_logs (
          id SERIAL PRIMARY KEY,
          user_id INTEGER REFERENCES users(id) ON DELETE CASCADE,
          app_name VARCHAR(255) NOT NULL,
          minutes INTEGER NOT NULL CHECK (minutes >= 0),
          date DATE DEFAULT CURRENT_DATE
        )
      ''');

      await _connection!.execute('''
        CREATE TABLE IF NOT EXISTS community_posts (
          id SERIAL PRIMARY KEY,
          user_id INTEGER REFERENCES users(id) ON DELETE CASCADE,
          title VARCHAR(255) NOT NULL,
          content TEXT NOT NULL,
          author VARCHAR(255) NOT NULL,
          likes INTEGER DEFAULT 0 CHECK (likes >= 0),
          timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
      ''');

      // Create indexes for better performance
      await _connection!.execute('CREATE INDEX IF NOT EXISTS idx_auth_users_email ON auth_users(email)');
      await _connection!.execute('CREATE INDEX IF NOT EXISTS idx_auth_users_mobile ON auth_users(mobile_number)');
      await _connection!.execute('CREATE INDEX IF NOT EXISTS idx_user_sessions_token ON user_sessions(session_token)');
      await _connection!.execute('CREATE INDEX IF NOT EXISTS idx_user_sessions_user_id ON user_sessions(user_id)');
      await _connection!.execute('CREATE INDEX IF NOT EXISTS idx_users_auth_user_id ON users(auth_user_id)');

      debugPrint('✅ Database tables created/verified');
    } catch (e) {
      debugPrint('❌ Error creating tables: $e');
    }
  }

  Future<void> _createDemoDataInPostgres() async {
    if (_connection == null) return;

    try {
      // Check if demo data already exists
      final result = await _connection!.query('SELECT COUNT(*) as count FROM auth_users');
      if (result.isNotEmpty && result.first[0] as int > 0) {
        debugPrint('Demo data already exists in PostgreSQL');
        return;
      }

      // Create demo auth user
      await _connection!.execute('''
        INSERT INTO auth_users (email, name, is_verified, onboarding_completed, auth_method)
        VALUES ('demo@carelink.com', 'Demo User', true, true, 'email')
        ON CONFLICT (email) DO NOTHING
      ''');

      debugPrint('✅ Demo data created in PostgreSQL');
    } catch (e) {
      debugPrint('❌ Error creating demo data: $e');
    }
  }

  void _createDemoData() {
    // Create demo user
    final user = User(
      id: 1,
      name: "Demo User",
      email: "demo@carelink.com",
      wellbeingGoals: ["Reduce stress", "Better sleep"],
      createdAt: DateTime.now(),
    );
    _users.add(user);

    // Create demo mood entry
    final moodEntry = MoodEntry(
      id: 1,
      mood: "Happy",
      notes: "Feeling great today!",
      rating: 8,
      timestamp: DateTime.now(),
    );
    _moodEntries.add(moodEntry);

    // Create demo habit
    final habit = Habit(
      id: 1,
      name: "Drink 8 glasses of water",
      description: "Stay hydrated throughout the day",
      category: "Health",
      isCompleted: false,
      date: DateTime.now(),
    );
    _habits.add(habit);

    // Create demo assessment
    final assessment = Assessment(
      id: 1,
      type: "stress",
      scores: {"anxiety": 3, "stress": 4, "mood": 7},
      totalScore: 14,
      recommendation: "Consider meditation and regular exercise",
      timestamp: DateTime.now(),
    );
    _assessments.add(assessment);

    // Create demo screen time log
    final log = ScreenTimeLog(
      id: 1,
      appName: "Social Media",
      minutes: 120,
      date: DateTime.now(),
    );
    _screenTimeLogs.add(log);

    // Create demo community post
    final post = CommunityPost(
      id: 1,
      title: "Welcome to CareLink!",
      content: "This is a demo post about mental wellness",
      author: "Demo User",
      timestamp: DateTime.now(),
      likes: 5,
    );
    _communityPosts.add(post);
  }

  Future<void> createUser(User user) async {
    await initializeDatabase();
    final newUser = User(
      id: _users.length + 1,
      name: user.name,
      email: user.email,
      wellbeingGoals: user.wellbeingGoals,
      createdAt: user.createdAt,
    );
    _users.add(newUser);
    notifyListeners();
  }

  Future<User?> getUser([int? userId]) async {
    await initializeDatabase();
    return _users.isNotEmpty ? _users.first : null;
  }

  /// Get user profile by auth user ID
  Future<User?> getUserByAuthId(String authUserId) async {
    await initializeDatabase();
    try {
      return _users.firstWhere((user) => user.authUserId == authUserId);
    } catch (e) {
      return null;
    }
  }

  /// Get current authenticated user's profile
  Future<User?> getCurrentUserProfile() async {
    await initializeDatabase();
    
    // For in-memory storage, find user by email matching current auth user
    // In a real implementation, this would use the auth_user_id foreign key
    try {
      // Get current auth user first
      final currentAuthUser = AuthService.instance.currentUser;
      if (currentAuthUser == null) return null;
      
      // Find user profile by authUserId link or email fallback
      User? user;
      if (currentAuthUser.id != null) {
        user = await getUserByAuthId(currentAuthUser.id!);
      }
      
      // Fallback: find by email if no authUserId link exists
      if (user == null && currentAuthUser.email != null) {
        try {
          user = _users.firstWhere((u) => u.email == currentAuthUser.email);
        } catch (e) {
          // No user found
        }
      }
      
      return user;
    } catch (e) {
      debugPrint('Error getting current user profile: $e');
      return null;
    }
  }

  Future<void> insertMoodEntry(MoodEntry entry) async {
    await initializeDatabase();
    final newEntry = MoodEntry(
      id: _moodEntries.length + 1,
      mood: entry.mood,
      notes: entry.notes,
      rating: entry.rating,
      timestamp: entry.timestamp,
    );
    _moodEntries.add(newEntry);
    notifyListeners();
  }

  Future<List<MoodEntry>> getMoodEntries({int? limit}) async {
    await initializeDatabase();
    return _moodEntries;
  }

  Future<void> insertHabit(Habit habit) async {
    await initializeDatabase();
    final newHabit = Habit(
      id: _habits.length + 1,
      name: habit.name,
      description: habit.description,
      category: habit.category,
      isCompleted: habit.isCompleted,
      date: habit.date,
    );
    _habits.add(newHabit);
    notifyListeners();
  }

  Future<List<Habit>> getHabits() async {
    await initializeDatabase();
    return _habits;
  }

  Future<List<Habit>> getHabitsForDate(DateTime date) async {
    await initializeDatabase();
    return _habits;
  }

  Future<void> updateHabitCompletion(int habitId, bool isCompleted) async {
    await initializeDatabase();
    final index = _habits.indexWhere((h) => h.id == habitId);
    if (index != -1) {
      final habit = _habits[index];
      final updatedHabit = Habit(
        id: habit.id,
        name: habit.name,
        description: habit.description,
        category: habit.category,
        isCompleted: isCompleted,
        date: habit.date,
      );
      _habits[index] = updatedHabit;
      notifyListeners();
    }
  }

  Future<void> insertAssessment(Assessment assessment) async {
    await initializeDatabase();
    final newAssessment = Assessment(
      id: _assessments.length + 1,
      type: assessment.type,
      scores: assessment.scores,
      totalScore: assessment.totalScore,
      recommendation: assessment.recommendation,
      timestamp: assessment.timestamp,
    );
    _assessments.add(newAssessment);
    notifyListeners();
  }

  Future<List<Assessment>> getAssessments() async {
    await initializeDatabase();
    return _assessments;
  }

  Future<void> insertScreenTimeLog(ScreenTimeLog log) async {
    await initializeDatabase();
    final newLog = ScreenTimeLog(
      id: _screenTimeLogs.length + 1,
      appName: log.appName,
      minutes: log.minutes,
      date: log.date,
    );
    _screenTimeLogs.add(newLog);
    notifyListeners();
  }

  Future<List<ScreenTimeLog>> getScreenTimeLogs() async {
    await initializeDatabase();
    return _screenTimeLogs;
  }

  Future<void> insertCommunityPost(CommunityPost post) async {
    await initializeDatabase();
    final newPost = CommunityPost(
      id: _communityPosts.length + 1,
      title: post.title,
      content: post.content,
      author: post.author,
      timestamp: post.timestamp,
      likes: post.likes,
    );
    _communityPosts.add(newPost);
    notifyListeners();
  }

  Future<List<CommunityPost>> getCommunityPosts() async {
    await initializeDatabase();
    return _communityPosts;
  }

  Future<void> likeCommunityPost(int postId) async {
    await initializeDatabase();
    final index = _communityPosts.indexWhere((p) => p.id == postId);
    if (index != -1) {
      final post = _communityPosts[index];
      final updatedPost = CommunityPost(
        id: post.id,
        title: post.title,
        content: post.content,
        author: post.author,
        timestamp: post.timestamp,
        likes: post.likes + 1,
      );
      _communityPosts[index] = updatedPost;
      notifyListeners();
    }
  }

  Future<void> createEncryptedConversation(dynamic conversation) async {}
  
  Future<List<dynamic>> getEncryptedMessages(String conversationId) async {
    return [];
  }
  
  Future<List<EncryptedConversation>> getEncryptedConversations(String userId) async {
    return [];
  }
  
  Future<void> insertEncryptedMessage(dynamic message) async {}

  // Authentication methods

  /// Create new auth user
  Future<AuthUser?> createAuthUser(AuthUser user) async {
    await initializeDatabase();
    
    if (_connection != null) {
      // Use PostgreSQL
      try {
        // Generate a UUID for the user
        final userId = 'user_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(999999)}';
        
        final result = await _connection!.query('''
            INSERT INTO auth_users (id, email, mobile_number, username, password_hash, name, is_verified, onboarding_completed, auth_method)
            VALUES (@id, @email, @mobile_number, @username, @password_hash, @name, @is_verified, @onboarding_completed, @auth_method)
            RETURNING id, email, mobile_number, username, password_hash, name, is_verified, onboarding_completed, created_at, last_login_at, auth_method
          ''', substitutionValues: {
            'id': userId,
            'email': user.email,
            'mobile_number': user.mobileNumber,
            'username': user.username,
            'password_hash': user.passwordHash,
            'name': user.name,
            'is_verified': user.isVerified,
            'onboarding_completed': user.onboardingCompleted,
            'auth_method': user.authMethod.name,
          });
        
        if (result.isNotEmpty) {
          final row = result.first;
          return AuthUser(
            id: row[0].toString(),
            email: row[1] as String?,
            mobileNumber: row[2] as String?,
            username: row[3] as String?,
            passwordHash: row[4] as String?,
            name: row[5] as String,
            isVerified: row[6] as bool,
            onboardingCompleted: row[7] as bool,
            createdAt: row[8] as DateTime,
            lastLoginAt: row[9] as DateTime?,
            authMethod: AuthMethod.values.firstWhere((e) => e.name == row[10]),
          );
        }
      } catch (e) {
        debugPrint('PostgreSQL createAuthUser error: $e');
      }
    }
    
    // Fallback to in-memory storage
    final newUser = user.copyWith(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
    );
    _authUsers.add(newUser);
    notifyListeners();
    return newUser;
  }

  /// Get auth user by ID
  Future<AuthUser?> getAuthUser(String userId) async {
    await initializeDatabase();
    try {
      return _authUsers.firstWhere((user) => user.id == userId);
    } catch (e) {
      return null;
    }
  }

  /// Get auth user by email
  Future<AuthUser?> getAuthUserByEmail(String email) async {
    await initializeDatabase();
    
    if (_connection != null) {
      // Use PostgreSQL
      try {
        final result = await _connection!.query(
          'SELECT id, email, mobile_number, username, password_hash, name, is_verified, onboarding_completed, created_at, last_login_at, auth_method FROM auth_users WHERE LOWER(email) = LOWER(@email)',
          substitutionValues: {'email': email},
        );
        
        if (result.isNotEmpty) {
          final row = result.first;
          return AuthUser(
            id: row[0].toString(),
            email: row[1] as String?,
            mobileNumber: row[2] as String?,
            username: row[3] as String?,
            passwordHash: row[4] as String?,
            name: row[5] as String,
            isVerified: row[6] as bool,
            onboardingCompleted: row[7] as bool,
            createdAt: row[8] as DateTime,
            lastLoginAt: row[9] as DateTime?,
            authMethod: AuthMethod.values.firstWhere((e) => e.name == row[10]),
          );
        }
      } catch (e) {
        debugPrint('PostgreSQL getAuthUserByEmail error: $e');
      }
    }
    
    // Fallback to in-memory storage
    try {
      return _authUsers.firstWhere((user) => user.email?.toLowerCase() == email.toLowerCase());
    } catch (e) {
      return null;
    }
  }

  /// Get auth user by mobile number
  Future<AuthUser?> getAuthUserByMobile(String mobileNumber) async {
    await initializeDatabase();
    try {
      return _authUsers.firstWhere((user) => user.mobileNumber == mobileNumber);
    } catch (e) {
      return null;
    }
  }

  /// Get auth user by username
  Future<AuthUser?> getAuthUserByUsername(String username) async {
    await initializeDatabase();
    
    if (_connection != null) {
      // Use PostgreSQL
      try {
        final result = await _connection!.query(
          'SELECT id, email, mobile_number, username, password_hash, name, is_verified, onboarding_completed, created_at, last_login_at, auth_method FROM auth_users WHERE LOWER(username) = LOWER(@username)',
          substitutionValues: {'username': username},
        );
        
        if (result.isNotEmpty) {
          final row = result.first;
          return AuthUser(
            id: row[0].toString(),
            email: row[1] as String?,
            mobileNumber: row[2] as String?,
            username: row[3] as String?,
            passwordHash: row[4] as String?,
            name: row[5] as String,
            isVerified: row[6] as bool,
            onboardingCompleted: row[7] as bool,
            createdAt: row[8] as DateTime,
            lastLoginAt: row[9] as DateTime?,
            authMethod: AuthMethod.values.firstWhere((e) => e.name == row[10]),
          );
        }
      } catch (e) {
        debugPrint('PostgreSQL getAuthUserByUsername error: $e');
      }
    }
    
    // Fallback to in-memory storage
    try {
      return _authUsers.firstWhere((user) => user.username?.toLowerCase() == username.toLowerCase());
    } catch (e) {
      return null;
    }
  }

  /// Update auth user
  Future<AuthUser?> updateAuthUser(AuthUser user) async {
    await initializeDatabase();
    
    if (_connection != null && user.id != null) {
      // Use PostgreSQL
      try {
        final result = await _connection!.query('''
            UPDATE auth_users 
            SET email = @email, mobile_number = @mobile_number, password_hash = @password_hash, 
                name = @name, is_verified = @is_verified, onboarding_completed = @onboarding_completed,
                last_login_at = @last_login_at, auth_method = @auth_method
            WHERE id = @id
            RETURNING id, email, mobile_number, password_hash, name, is_verified, onboarding_completed, created_at, last_login_at, auth_method
          ''', substitutionValues: {
            'id': int.parse(user.id!),
            'email': user.email,
            'mobile_number': user.mobileNumber,
            'password_hash': user.passwordHash,
            'name': user.name,
            'is_verified': user.isVerified,
            'onboarding_completed': user.onboardingCompleted,
            'last_login_at': user.lastLoginAt,
            'auth_method': user.authMethod.name,
          });
        
        if (result.isNotEmpty) {
          final row = result.first;
          return AuthUser(
            id: row[0].toString(),
            email: row[1] as String?,
            mobileNumber: row[2] as String?,
            passwordHash: row[3] as String?,
            name: row[4] as String,
            isVerified: row[5] as bool,
            onboardingCompleted: row[6] as bool,
            createdAt: row[7] as DateTime,
            lastLoginAt: row[8] as DateTime?,
            authMethod: AuthMethod.values.firstWhere((e) => e.name == row[9]),
          );
        }
      } catch (e) {
        debugPrint('PostgreSQL updateAuthUser error: $e');
      }
    }
    
    // Fallback to in-memory storage
    final index = _authUsers.indexWhere((u) => u.id == user.id);
    if (index != -1) {
      _authUsers[index] = user;
      notifyListeners();
      return user;
    }
    return null;
  }

  /// Create OTP verification record
  Future<void> createOtpVerification(OtpVerification otp) async {
    await initializeDatabase();
    final newOtp = otp.copyWith(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
    );
    _otpVerifications.add(newOtp);
    notifyListeners();
  }

  /// Get valid OTP for mobile number and code
  Future<OtpVerification?> getValidOtp(String mobileNumber, String otpCode) async {
    await initializeDatabase();
    final now = DateTime.now();
    
    try {
      return _otpVerifications.firstWhere((otp) =>
        otp.mobileNumber == mobileNumber &&
        otp.otpCode == otpCode &&
        !otp.isUsed &&
        otp.expiresAt.isAfter(now)
      );
    } catch (e) {
      return null;
    }
  }

  /// Mark OTP as used
  Future<void> markOtpAsUsed(String otpId) async {
    await initializeDatabase();
    final index = _otpVerifications.indexWhere((otp) => otp.id == otpId);
    if (index != -1) {
      _otpVerifications[index] = _otpVerifications[index].copyWith(isUsed: true);
      notifyListeners();
    }
  }

  /// Create user session
  Future<void> createUserSession(UserSession session) async {
    await initializeDatabase();
    
    if (_connection != null) {
      // Use PostgreSQL
      try {
        await _connection!.execute('''
          INSERT INTO user_sessions (user_id, session_token, created_at, expires_at, is_active)
          VALUES (@user_id, @session_token, @created_at, @expires_at, @is_active)
        ''', substitutionValues: {
          'user_id': session.userId,
          'session_token': session.sessionToken,
          'created_at': session.createdAt,
          'expires_at': session.expiresAt,
          'is_active': session.isActive,
        });
        debugPrint('✅ Session saved to PostgreSQL');
        return;
      } catch (e) {
        debugPrint('PostgreSQL createUserSession error: $e');
      }
    }
    
    // Fallback to in-memory storage
    final newSession = session.copyWith(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
    );
    _userSessions.add(newSession);
    notifyListeners();
  }

  /// Get user session by token
  Future<UserSession?> getUserSession(String sessionToken) async {
    await initializeDatabase();
    
    if (_connection != null) {
      // Use PostgreSQL
      try {
        final result = await _connection!.query('''
          SELECT id, user_id, session_token, created_at, expires_at, is_active
          FROM user_sessions 
          WHERE session_token = @session_token AND is_active = true AND expires_at > NOW()
        ''', substitutionValues: {
          'session_token': sessionToken,
        });
        
        if (result.isNotEmpty) {
          final row = result.first;
          return UserSession(
            id: row[0].toString(),
            userId: row[1] as String,
            sessionToken: row[2] as String,
            createdAt: row[3] as DateTime,
            expiresAt: row[4] as DateTime,
            isActive: row[5] as bool,
            deviceInfo: 'Web Browser', // Default for now
          );
        }
      } catch (e) {
        debugPrint('PostgreSQL getUserSession error: $e');
      }
    }
    
    // Fallback to in-memory storage
    try {
      return _userSessions.firstWhere((session) => 
        session.sessionToken == sessionToken && 
        session.isValid
      );
    } catch (e) {
      return null;
    }
  }

  /// Invalidate session
  Future<void> invalidateSession(String sessionToken) async {
    await initializeDatabase();
    
    if (_connection != null) {
      // Use PostgreSQL
      try {
        await _connection!.execute('''
          UPDATE user_sessions 
          SET is_active = false 
          WHERE session_token = @session_token
        ''', substitutionValues: {
          'session_token': sessionToken,
        });
        debugPrint('✅ Session invalidated in PostgreSQL');
        return;
      } catch (e) {
        debugPrint('PostgreSQL invalidateSession error: $e');
      }
    }
    
    // Fallback to in-memory storage
    final index = _userSessions.indexWhere((session) => session.sessionToken == sessionToken);
    if (index != -1) {
      _userSessions[index] = _userSessions[index].copyWith(isActive: false);
      notifyListeners();
    }
  }

  /// Clean up expired sessions and OTPs
  Future<void> cleanupExpiredData() async {
    await initializeDatabase();
    
    if (_connection != null) {
      // Use PostgreSQL
      try {
        // Clean up expired sessions
        await _connection!.execute('DELETE FROM user_sessions WHERE expires_at < NOW()');
        
        // Clean up expired OTPs
        await _connection!.execute('DELETE FROM otp_verifications WHERE expires_at < NOW()');
        
        debugPrint('✅ Expired data cleaned up from PostgreSQL');
        return;
      } catch (e) {
        debugPrint('PostgreSQL cleanupExpiredData error: $e');
      }
    }
    
    // Fallback to in-memory storage
    final now = DateTime.now();
    
    // Remove expired sessions
    _userSessions.removeWhere((session) => session.expiresAt.isBefore(now));
    
    // Remove expired OTPs
    _otpVerifications.removeWhere((otp) => otp.expiresAt.isBefore(now));
    
    notifyListeners();
  }
}