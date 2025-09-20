import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

/// End-to-end encryption service using AES-256-GCM for community board messages
/// Provides secure message encryption/decryption with forward secrecy
class EncryptionService {
  static final EncryptionService _instance = EncryptionService._internal();
  factory EncryptionService() => _instance;
  EncryptionService._internal();

  static const String _userKeyPrefix = 'user_encryption_key_';
  static const String _sessionKeyPrefix = 'session_key_';
  static const String _publicKeyPrefix = 'public_key_';
  static const String _privateKeyPrefix = 'private_key_';
  
  final _uuid = const Uuid();
  late SharedPreferences _prefs;
  bool _initialized = false;

  /// Initialize the encryption service
  Future<void> initialize() async {
    if (_initialized) return;
    
    _prefs = await SharedPreferences.getInstance();
    await _ensureUserKeyExists();
    _initialized = true;
  }

  /// Ensure user has an encryption key pair
  Future<void> _ensureUserKeyExists() async {
    final userId = await _getUserId();
    final privateKeyExists = _prefs.containsKey('$_privateKeyPrefix$userId');
    
    if (!privateKeyExists) {
      await _generateUserKeyPair(userId);
    }
  }

  /// Generate a new key pair for the user
  Future<void> _generateUserKeyPair(String userId) async {
    // Generate 256-bit AES key for this user
    final random = Random.secure();
    final keyBytes = Uint8List(32); // 256 bits
    for (int i = 0; i < keyBytes.length; i++) {
      keyBytes[i] = random.nextInt(256);
    }
    
    final base64Key = base64Encode(keyBytes);
    await _prefs.setString('$_privateKeyPrefix$userId', base64Key);
    
    // Generate public identifier (hash of private key)
    final publicId = sha256.convert(keyBytes).toString();
    await _prefs.setString('$_publicKeyPrefix$userId', publicId);
  }

  /// Get or create user ID
  Future<String> _getUserId() async {
    String? userId = _prefs.getString('user_id');
    if (userId == null) {
      userId = _uuid.v4();
      await _prefs.setString('user_id', userId);
    }
    return userId;
  }

  /// Generate a session key for a conversation
  Future<String> generateSessionKey(String conversationId) async {
    final random = Random.secure();
    final keyBytes = Uint8List(32); // 256 bits
    for (int i = 0; i < keyBytes.length; i++) {
      keyBytes[i] = random.nextInt(256);
    }
    
    final base64Key = base64Encode(keyBytes);
    await _prefs.setString('$_sessionKeyPrefix$conversationId', base64Key);
    return base64Key;
  }

  /// Get session key for a conversation
  Future<String?> getSessionKey(String conversationId) async {
    return _prefs.getString('$_sessionKeyPrefix$conversationId');
  }

  /// Encrypt a message using AES-256-GCM
  Future<EncryptedMessage> encryptMessage(String message, String conversationId) async {
    if (!_initialized) await initialize();

    // Get or create session key
    String? sessionKey = await getSessionKey(conversationId);
    sessionKey ??= await generateSessionKey(conversationId);
    
    final keyBytes = base64Decode(sessionKey);
    final key = Key(keyBytes);
    
    // Generate random IV (96 bits for GCM)
    final iv = IV.fromSecureRandom(12);
    
    // Create encrypter with AES-GCM
    final encrypter = Encrypter(AES(key, mode: AESMode.gcm));
    
    // Encrypt the message
    final encrypted = encrypter.encrypt(message, iv: iv);
    
    // Get user info for message metadata
    final userId = await _getUserId();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    
    return EncryptedMessage(
      id: _uuid.v4(),
      senderId: userId,
      conversationId: conversationId,
      encryptedContent: encrypted.base64,
      iv: iv.base64,
      timestamp: timestamp,
      messageHash: _generateMessageHash(message, timestamp),
    );
  }

  /// Decrypt a message using AES-256-GCM
  Future<String?> decryptMessage(EncryptedMessage encryptedMessage) async {
    if (!_initialized) await initialize();

    try {
      // Get session key
      final sessionKey = await getSessionKey(encryptedMessage.conversationId);
      if (sessionKey == null) {
        throw Exception('Session key not found for conversation');
      }
      
      final keyBytes = base64Decode(sessionKey);
      final key = Key(keyBytes);
      final iv = IV.fromBase64(encryptedMessage.iv);
      
      // Create encrypter with AES-GCM
      final encrypter = Encrypter(AES(key, mode: AESMode.gcm));
      
      // Decrypt the message
      final encrypted = Encrypted.fromBase64(encryptedMessage.encryptedContent);
      final decrypted = encrypter.decrypt(encrypted, iv: iv);
      
      // Verify message integrity
      final expectedHash = _generateMessageHash(decrypted, encryptedMessage.timestamp);
      if (expectedHash != encryptedMessage.messageHash) {
        throw Exception('Message integrity check failed');
      }
      
      return decrypted;
    } catch (e) {
      print('Decryption error: $e');
      return null;
    }
  }

  /// Generate hash for message integrity
  String _generateMessageHash(String message, int timestamp) {
    final combined = '$message:$timestamp';
    return sha256.convert(utf8.encode(combined)).toString();
  }

  /// Get user's public identifier
  Future<String> getUserPublicId() async {
    if (!_initialized) await initialize();
    
    final userId = await _getUserId();
    return _prefs.getString('$_publicKeyPrefix$userId') ?? '';
  }

  /// Rotate session key for forward secrecy
  Future<void> rotateSessionKey(String conversationId) async {
    await _prefs.remove('$_sessionKeyPrefix$conversationId');
    await generateSessionKey(conversationId);
  }

  /// Clear all encryption data (for logout/reset)
  Future<void> clearEncryptionData() async {
    final keys = _prefs.getKeys().where((key) => 
      key.startsWith(_userKeyPrefix) ||
      key.startsWith(_sessionKeyPrefix) ||
      key.startsWith(_publicKeyPrefix) ||
      key.startsWith(_privateKeyPrefix)
    );
    
    for (final key in keys) {
      await _prefs.remove(key);
    }
    
    _initialized = false;
  }

  /// Export encrypted backup of user keys (password protected)
  Future<String> exportEncryptedBackup(String password) async {
    if (!_initialized) await initialize();
    
    final userId = await _getUserId();
    final privateKey = _prefs.getString('$_privateKeyPrefix$userId');
    final publicKey = _prefs.getString('$_publicKeyPrefix$userId');
    
    if (privateKey == null || publicKey == null) {
      throw Exception('User keys not found');
    }
    
    final backup = {
      'userId': userId,
      'privateKey': privateKey,
      'publicKey': publicKey,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };
    
    // Encrypt backup with password
    final passwordKey = Key.fromBase64(base64Encode(sha256.convert(utf8.encode(password)).bytes));
    final iv = IV.fromSecureRandom(16);
    final encrypter = Encrypter(AES(passwordKey));
    
    final encrypted = encrypter.encrypt(jsonEncode(backup), iv: iv);
    
    return jsonEncode({
      'data': encrypted.base64,
      'iv': iv.base64,
    });
  }

  /// Import encrypted backup (password protected)
  Future<bool> importEncryptedBackup(String encryptedBackup, String password) async {
    try {
      final backupData = jsonDecode(encryptedBackup);
      final passwordKey = Key.fromBase64(base64Encode(sha256.convert(utf8.encode(password)).bytes));
      final iv = IV.fromBase64(backupData['iv']);
      final encrypter = Encrypter(AES(passwordKey));
      
      final encrypted = Encrypted.fromBase64(backupData['data']);
      final decrypted = encrypter.decrypt(encrypted, iv: iv);
      final backup = jsonDecode(decrypted);
      
      // Restore keys
      await _prefs.setString('user_id', backup['userId']);
      await _prefs.setString('$_privateKeyPrefix${backup['userId']}', backup['privateKey']);
      await _prefs.setString('$_publicKeyPrefix${backup['userId']}', backup['publicKey']);
      
      _initialized = true;
      return true;
    } catch (e) {
      print('Backup import error: $e');
      return false;
    }
  }
}

/// Encrypted message data structure
class EncryptedMessage {
  final String id;
  final String senderId;
  final String conversationId;
  final String encryptedContent;
  final String iv;
  final int timestamp;
  final String messageHash;

  EncryptedMessage({
    required this.id,
    required this.senderId,
    required this.conversationId,
    required this.encryptedContent,
    required this.iv,
    required this.timestamp,
    required this.messageHash,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'senderId': senderId,
      'conversationId': conversationId,
      'encryptedContent': encryptedContent,
      'iv': iv,
      'timestamp': timestamp,
      'messageHash': messageHash,
    };
  }

  factory EncryptedMessage.fromJson(Map<String, dynamic> json) {
    return EncryptedMessage(
      id: json['id'],
      senderId: json['senderId'],
      conversationId: json['conversationId'],
      encryptedContent: json['encryptedContent'],
      iv: json['iv'],
      timestamp: json['timestamp'],
      messageHash: json['messageHash'],
    );
  }
}

/// Community board service with end-to-end encryption
class SecureCommunityService {
  static final SecureCommunityService _instance = SecureCommunityService._internal();
  factory SecureCommunityService() => _instance;
  SecureCommunityService._internal();

  final _encryptionService = EncryptionService();
  final List<EncryptedMessage> _localMessages = [];

  /// Initialize the secure community service
  Future<void> initialize() async {
    await _encryptionService.initialize();
  }

  /// Send an encrypted message to the community
  Future<bool> sendMessage(String message, String conversationId) async {
    try {
      final encryptedMessage = await _encryptionService.encryptMessage(message, conversationId);
      
      // Store locally (in real app, this would sync to server)
      _localMessages.add(encryptedMessage);
      
      // In a real implementation, you would send this to your server
      // await _sendToServer(encryptedMessage);
      
      return true;
    } catch (e) {
      print('Error sending message: $e');
      return false;
    }
  }

  /// Get and decrypt messages for a conversation
  Future<List<DecryptedMessage>> getMessages(String conversationId) async {
    final conversationMessages = _localMessages
        .where((msg) => msg.conversationId == conversationId)
        .toList();
    
    final decryptedMessages = <DecryptedMessage>[];
    
    for (final encMsg in conversationMessages) {
      final decrypted = await _encryptionService.decryptMessage(encMsg);
      if (decrypted != null) {
        decryptedMessages.add(DecryptedMessage(
          id: encMsg.id,
          senderId: encMsg.senderId,
          content: decrypted,
          timestamp: encMsg.timestamp,
          isOwn: encMsg.senderId == await _encryptionService._getUserId(),
        ));
      }
    }
    
    // Sort by timestamp
    decryptedMessages.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    return decryptedMessages;
  }

  /// Create a new encrypted conversation
  Future<String> createConversation() async {
    final conversationId = const Uuid().v4();
    await _encryptionService.generateSessionKey(conversationId);
    return conversationId;
  }

  /// Rotate encryption keys for forward secrecy
  Future<void> rotateConversationKey(String conversationId) async {
    await _encryptionService.rotateSessionKey(conversationId);
  }

  /// Get user's public identifier for the community
  Future<String> getUserPublicId() async {
    return await _encryptionService.getUserPublicId();
  }
}

/// Decrypted message for display
class DecryptedMessage {
  final String id;
  final String senderId;
  final String content;
  final int timestamp;
  final bool isOwn;

  DecryptedMessage({
    required this.id,
    required this.senderId,
    required this.content,
    required this.timestamp,
    required this.isOwn,
  });

  DateTime get dateTime => DateTime.fromMillisecondsSinceEpoch(timestamp);
}

// Helper methods for demo
extension EncryptionServiceExtension on EncryptionService {
  Future<String> getCurrentUserId() async {
    return await _getUserId(); // Use the existing method
  }
}