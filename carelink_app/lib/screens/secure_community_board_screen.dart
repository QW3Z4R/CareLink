import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/encryption_service.dart';
import '../services/database_service.dart';
import '../models/models.dart';

class SecureCommunityBoardScreen extends StatefulWidget {
  const SecureCommunityBoardScreen({super.key});

  @override
  State<SecureCommunityBoardScreen> createState() => _SecureCommunityBoardScreenState();
}

class _SecureCommunityBoardScreenState extends State<SecureCommunityBoardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _encryptionService = EncryptionService();
  List<EncryptedConversation> _conversations = [];
  bool _isLoading = true;
  String? _currentUserId;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _initializeSecureCommunity();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _initializeSecureCommunity() async {
    await _encryptionService.initialize();
    _currentUserId = await _encryptionService.getCurrentUserId();
    await _loadConversations();
  }

  Future<void> _loadConversations() async {
    if (_currentUserId == null) return;
    
    setState(() => _isLoading = true);
    
    try {
      final conversations = await DatabaseService.instance.getEncryptedConversations(_currentUserId!);
      setState(() {
        _conversations = conversations.cast<EncryptedConversation>();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading conversations: $e')),
        );
      }
    }
  }

  Future<void> _createNewConversation() async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (context) => _ConversationCreationDialog(),
    );

    if (result != null && _currentUserId != null) {
      try {
        final conversationId = await _encryptionService.generateSessionKey(DateTime.now().millisecondsSinceEpoch.toString());
        
        final conversation = EncryptedConversation(
          id: conversationId,
          title: result['title']!,
          description: result['description']!,
          creatorId: _currentUserId!,
          createdAt: DateTime.now(),
          participantIds: [_currentUserId!],
        );

        await DatabaseService.instance.createEncryptedConversation(conversation);
        await _loadConversations();
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('🔐 Secure conversation created!')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error creating conversation: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.security, size: 20),
            SizedBox(width: 8),
            Text('Secure Community'),
          ],
        ),
        backgroundColor: const Color(0xFF26A69A),
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(icon: Icon(Icons.chat_bubble_outline), text: 'Conversations'),
            Tab(icon: Icon(Icons.info_outline), text: 'Security Info'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildConversationsTab(),
          _buildSecurityInfoTab(),
        ],
      ),
      floatingActionButton: _tabController.index == 0
          ? FloatingActionButton.extended(
              onPressed: _createNewConversation,
              backgroundColor: const Color(0xFF26A69A),
              icon: const Icon(Icons.add_comment, color: Colors.white),
              label: const Text('New Chat', style: TextStyle(color: Colors.white)),
            )
          : null,
    );
  }

  Widget _buildConversationsTab() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Initializing secure messaging...'),
          ],
        ),
      );
    }

    if (_conversations.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.security, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'No secure conversations yet',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'All messages are end-to-end encrypted\nwith AES-256-GCM',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _createNewConversation,
              icon: const Icon(Icons.add_comment),
              label: const Text('Start Secure Chat'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF26A69A),
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadConversations,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _conversations.length,
        itemBuilder: (context, index) {
          final conversation = _conversations[index];
          return _ConversationCard(
            conversation: conversation,
            onTap: () => _openConversation(conversation),
            isOwn: conversation.creatorId == _currentUserId,
          );
        },
      ),
    );
  }

  Widget _buildSecurityInfoTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SecurityInfoCard(
            icon: Icons.enhanced_encryption,
            title: 'End-to-End Encryption',
            description: 'All messages are encrypted with AES-256-GCM before leaving your device. Only you and the recipient can read them.',
            color: Colors.green,
          ),
          const SizedBox(height: 16),
          _SecurityInfoCard(
            icon: Icons.vpn_key,
            title: 'Forward Secrecy',
            description: 'Each conversation uses unique session keys that can be rotated for additional security.',
            color: Colors.blue,
          ),
          const SizedBox(height: 16),
          _SecurityInfoCard(
            icon: Icons.privacy_tip,
            title: 'Privacy First',
            description: 'Your encryption keys are stored locally on your device and never shared with our servers.',
            color: Colors.orange,
          ),
          const SizedBox(height: 16),
          _SecurityInfoCard(
            icon: Icons.verified,
            title: 'Message Integrity',
            description: 'Each message includes a hash to verify it hasn\'t been tampered with.',
            color: Colors.purple,
          ),
          const SizedBox(height: 24),
          FutureBuilder<String>(
            future: _encryptionService.getUserPublicId(),
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.fingerprint, color: Color(0xFF26A69A)),
                            SizedBox(width: 8),
                            Text(
                              'Your Public ID',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey[300]!),
                          ),
                          child: Text(
                            snapshot.data!.substring(0, 16) + '...',
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'This identifier is derived from your encryption key and is safe to share.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }

  void _openConversation(EncryptedConversation conversation) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SecureConversationScreen(conversation: conversation),
      ),
    );
  }
}

class _ConversationCard extends StatelessWidget {
  final EncryptedConversation conversation;
  final VoidCallback onTap;
  final bool isOwn;

  const _ConversationCard({
    required this.conversation,
    required this.onTap,
    required this.isOwn,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.lock,
                    size: 16,
                    color: conversation.isActive ? Colors.green : Colors.grey,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      conversation.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (isOwn)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF26A69A).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Created by you',
                        style: TextStyle(
                          fontSize: 10,
                          color: Color(0xFF26A69A),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
              if (conversation.description.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  conversation.description,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.people, size: 14, color: Colors.grey[500]),
                  const SizedBox(width: 4),
                  Text(
                    '${conversation.participantIds.length} participants',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[500],
                    ),
                  ),
                  const Spacer(),
                  Text(
                    DateFormat('MMM d, HH:mm').format(conversation.createdAt),
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SecurityInfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color color;

  const _SecurityInfoCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConversationCreationDialog extends StatefulWidget {
  @override
  State<_ConversationCreationDialog> createState() => _ConversationCreationDialogState();
}

class _ConversationCreationDialogState extends State<_ConversationCreationDialog> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.security, color: Color(0xFF26A69A)),
          SizedBox(width: 8),
          Text('Create Secure Chat'),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(
              labelText: 'Chat Title',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.title),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _descriptionController,
            decoration: const InputDecoration(
              labelText: 'Description (optional)',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.description),
            ),
            maxLines: 3,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.green.withOpacity(0.3)),
            ),
            child: const Row(
              children: [
                Icon(Icons.lock, color: Colors.green, size: 16),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'This conversation will be end-to-end encrypted',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.green,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_titleController.text.trim().isNotEmpty) {
              Navigator.pop(context, {
                'title': _titleController.text.trim(),
                'description': _descriptionController.text.trim(),
              });
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF26A69A),
            foregroundColor: Colors.white,
          ),
          child: const Text('Create'),
        ),
      ],
    );
  }
}

// Secure conversation screen for actual messaging
class SecureConversationScreen extends StatefulWidget {
  final EncryptedConversation conversation;

  const SecureConversationScreen({
    super.key,
    required this.conversation,
  });

  @override
  State<SecureConversationScreen> createState() => _SecureConversationScreenState();
}

class _SecureConversationScreenState extends State<SecureConversationScreen> {
  final _messageController = TextEditingController();
  final _encryptionService = EncryptionService();
  List<DecryptedCommunityMessage> _messages = [];
  bool _isLoading = true;
  String? _currentUserId;

  @override
  void initState() {
    super.initState();
    _initializeConversation();
  }

  Future<void> _initializeConversation() async {
    await _encryptionService.initialize();
    _currentUserId = await _encryptionService.getCurrentUserId();
    await _loadMessages();
  }

  Future<void> _loadMessages() async {
    setState(() => _isLoading = true);
    
    try {
      final encryptedMessages = await DatabaseService.instance.getEncryptedMessages(widget.conversation.id);
      final decryptedMessages = <DecryptedCommunityMessage>[];
      
      for (final encMsg in encryptedMessages) {
        final encryptedMessage = EncryptedMessage(
          id: encMsg.id,
          senderId: encMsg.senderId,
          conversationId: encMsg.conversationId,
          encryptedContent: encMsg.encryptedContent,
          iv: encMsg.iv,
          timestamp: encMsg.timestamp.millisecondsSinceEpoch,
          messageHash: encMsg.messageHash,
        );
        
        final decryptedContent = await _encryptionService.decryptMessage(encryptedMessage);
        if (decryptedContent != null) {
          decryptedMessages.add(DecryptedCommunityMessage(
            id: encMsg.id,
            conversationId: encMsg.conversationId,
            senderId: encMsg.senderId,
            content: decryptedContent,
            timestamp: encMsg.timestamp,
            isOwn: encMsg.senderId == _currentUserId,
            senderDisplayName: encMsg.senderId == _currentUserId ? 'You' : 'Anonymous',
          ));
        }
      }
      
      setState(() {
        _messages = decryptedMessages;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading messages: $e')),
        );
      }
    }
  }

  Future<void> _sendMessage() async {
    final content = _messageController.text.trim();
    if (content.isEmpty || _currentUserId == null) return;

    try {
      final encryptedMessage = await _encryptionService.encryptMessage(content, widget.conversation.id);
      
      final dbMessage = EncryptedCommunityMessage(
        id: encryptedMessage.id,
        conversationId: encryptedMessage.conversationId,
        senderId: encryptedMessage.senderId,
        encryptedContent: encryptedMessage.encryptedContent,
        iv: encryptedMessage.iv,
        messageHash: encryptedMessage.messageHash,
        timestamp: DateTime.fromMillisecondsSinceEpoch(encryptedMessage.timestamp),
      );
      
      await DatabaseService.instance.insertEncryptedMessage(dbMessage);
      _messageController.clear();
      await _loadMessages();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error sending message: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.conversation.title),
            const Row(
              children: [
                Icon(Icons.lock, size: 12),
                SizedBox(width: 4),
                Text(
                  'End-to-end encrypted',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
                ),
              ],
            ),
          ],
        ),
        backgroundColor: const Color(0xFF26A69A),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadMessages,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _messages.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.message, size: 64, color: Colors.grey),
                            SizedBox(height: 16),
                            Text('No messages yet'),
                            Text(
                              'Start the conversation!',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _messages.length,
                        itemBuilder: (context, index) {
                          final message = _messages[index];
                          return _MessageBubble(message: message);
                        },
                      ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.2),
                  spreadRadius: 1,
                  blurRadius: 4,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: 'Type a secure message...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      prefixIcon: const Icon(Icons.lock_outline),
                    ),
                    maxLines: null,
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: const Color(0xFF26A69A),
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white),
                    onPressed: _sendMessage,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final DecryptedCommunityMessage message;

  const _MessageBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: message.isOwn ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!message.isOwn) ...[
            CircleAvatar(
              radius: 16,
              backgroundColor: Colors.grey[300],
              child: Text(
                message.senderDisplayName?.substring(0, 1).toUpperCase() ?? 'A',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: message.isOwn ? const Color(0xFF26A69A) : Colors.grey[200],
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!message.isOwn)
                    Text(
                      message.senderDisplayName ?? 'Anonymous',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),
                  Text(
                    message.content,
                    style: TextStyle(
                      color: message.isOwn ? Colors.white : Colors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.lock,
                        size: 10,
                        color: message.isOwn ? Colors.white70 : Colors.grey,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        DateFormat('HH:mm').format(message.timestamp),
                        style: TextStyle(
                          fontSize: 10,
                          color: message.isOwn ? Colors.white70 : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (message.isOwn) ...[
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 16,
              backgroundColor: const Color(0xFF26A69A),
              child: const Text(
                'Y',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}