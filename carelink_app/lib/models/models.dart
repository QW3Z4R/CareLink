class User {
  final int? id;
  final String? authUserId;  // Link to AuthUser
  final String name;
  final String email;
  final List<String> wellbeingGoals;
  final DateTime createdAt;

  User({
    this.id,
    this.authUserId,
    required this.name,
    required this.email,
    required this.wellbeingGoals,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'auth_user_id': authUserId,
      'name': name,
      'email': email,
      'wellbeing_goals': wellbeingGoals.join(','),
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      authUserId: map['auth_user_id']?.toString(),
      name: map['name'],
      email: map['email'],
      wellbeingGoals: map['wellbeing_goals'].split(','),
      createdAt: DateTime.parse(map['created_at']),
    );
  }
}

class MoodEntry {
  final int? id;
  final String mood;
  final String? notes;
  final int rating; // 1-10
  final DateTime timestamp;

  MoodEntry({
    this.id,
    required this.mood,
    this.notes,
    required this.rating,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'mood': mood,
      'notes': notes,
      'rating': rating,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory MoodEntry.fromMap(Map<String, dynamic> map) {
    return MoodEntry(
      id: map['id'],
      mood: map['mood'],
      notes: map['notes'],
      rating: map['rating'],
      timestamp: DateTime.parse(map['timestamp']),
    );
  }
}

class Habit {
  final int? id;
  final String name;
  final String description;
  final String category;
  final bool isCompleted;
  final DateTime date;

  Habit({
    this.id,
    required this.name,
    required this.description,
    required this.category,
    this.isCompleted = false,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category,
      'is_completed': isCompleted ? 1 : 0,
      'date': date.toIso8601String(),
    };
  }

  factory Habit.fromMap(Map<String, dynamic> map) {
    return Habit(
      id: map['id'],
      name: map['name'],
      description: map['description'],
      category: map['category'],
      isCompleted: map['is_completed'] == 1,
      date: DateTime.parse(map['date']),
    );
  }
}

class Assessment {
  final int? id;
  final String type; // stress, mood, sleep, anxiety
  final Map<String, int> scores;
  final int totalScore;
  final String recommendation;
  final DateTime timestamp;

  Assessment({
    this.id,
    required this.type,
    required this.scores,
    required this.totalScore,
    required this.recommendation,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type,
      'scores': scores.toString(),
      'total_score': totalScore,
      'recommendation': recommendation,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory Assessment.fromMap(Map<String, dynamic> map) {
    return Assessment(
      id: map['id'],
      type: map['type'],
      scores: Map<String, int>.from(map['scores']),
      totalScore: map['total_score'],
      recommendation: map['recommendation'],
      timestamp: DateTime.parse(map['timestamp']),
    );
  }
}

class ScreenTimeLog {
  final int? id;
  final String appName;
  final int minutes;
  final DateTime date;

  ScreenTimeLog({
    this.id,
    required this.appName,
    required this.minutes,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'app_name': appName,
      'minutes': minutes,
      'date': date.toIso8601String(),
    };
  }

  factory ScreenTimeLog.fromMap(Map<String, dynamic> map) {
    return ScreenTimeLog(
      id: map['id'],
      appName: map['app_name'],
      minutes: map['minutes'],
      date: DateTime.parse(map['date']),
    );
  }
}

class CommunityPost {
  final int? id;
  final String title;
  final String content;
  final String author;
  final DateTime timestamp;
  final int likes;

  CommunityPost({
    this.id,
    required this.title,
    required this.content,
    required this.author,
    required this.timestamp,
    this.likes = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'author': author,
      'timestamp': timestamp.toIso8601String(),
      'likes': likes,
    };
  }

  factory CommunityPost.fromMap(Map<String, dynamic> map) {
    return CommunityPost(
      id: map['id'],
      title: map['title'],
      content: map['content'],
      author: map['author'],
      timestamp: DateTime.parse(map['timestamp']),
      likes: map['likes'],
    );
  }
}

/// Encrypted community conversation model
class EncryptedConversation {
  final String id;
  final String title;
  final String description;
  final String creatorId;
  final DateTime createdAt;
  final List<String> participantIds;
  final bool isActive;
  final String? encryptedSessionKey;

  EncryptedConversation({
    required this.id,
    required this.title,
    required this.description,
    required this.creatorId,
    required this.createdAt,
    required this.participantIds,
    this.isActive = true,
    this.encryptedSessionKey,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'creator_id': creatorId,
      'created_at': createdAt.toIso8601String(),
      'participant_ids': participantIds.join(','),
      'is_active': isActive,
      'encrypted_session_key': encryptedSessionKey,
    };
  }

  factory EncryptedConversation.fromMap(Map<String, dynamic> map) {
    return EncryptedConversation(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      creatorId: map['creator_id'],
      createdAt: DateTime.parse(map['created_at']),
      participantIds: (map['participant_ids'] as String).split(','),
      isActive: map['is_active'] ?? true,
      encryptedSessionKey: map['encrypted_session_key'],
    );
  }
}

/// Encrypted community message model for database storage
class EncryptedCommunityMessage {
  final String id;
  final String conversationId;
  final String senderId;
  final String encryptedContent;
  final String iv;
  final String messageHash;
  final DateTime timestamp;
  final bool isDeleted;

  EncryptedCommunityMessage({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.encryptedContent,
    required this.iv,
    required this.messageHash,
    required this.timestamp,
    this.isDeleted = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'conversation_id': conversationId,
      'sender_id': senderId,
      'encrypted_content': encryptedContent,
      'iv': iv,
      'message_hash': messageHash,
      'timestamp': timestamp.toIso8601String(),
      'is_deleted': isDeleted,
    };
  }

  factory EncryptedCommunityMessage.fromMap(Map<String, dynamic> map) {
    return EncryptedCommunityMessage(
      id: map['id'],
      conversationId: map['conversation_id'],
      senderId: map['sender_id'],
      encryptedContent: map['encrypted_content'],
      iv: map['iv'],
      messageHash: map['message_hash'],
      timestamp: DateTime.parse(map['timestamp']),
      isDeleted: map['is_deleted'] ?? false,
    );
  }
}

/// Decrypted message for UI display
class DecryptedCommunityMessage {
  final String id;
  final String conversationId;
  final String senderId;
  final String content;
  final DateTime timestamp;
  final bool isOwn;
  final String? senderDisplayName;

  DecryptedCommunityMessage({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.content,
    required this.timestamp,
    required this.isOwn,
    this.senderDisplayName,
  });
}