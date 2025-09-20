import 'package:flutter/material.dart';
import '../services/notification_service.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  final _notificationService = NotificationService.instance;
  Map<String, bool> _settings = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final settings = await _notificationService.getNotificationSettings();
    setState(() {
      _settings = settings;
      _isLoading = false;
    });
  }

  Future<void> _updateSetting(String key, bool value) async {
    await _notificationService.updateNotificationPreference(key, value);
    setState(() {
      _settings[key] = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Settings'),
        backgroundColor: const Color(0xFF26A69A),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: () => _showNotificationHelp(),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildPermissionStatus(),
                  const SizedBox(height: 24),
                  _buildNotificationCategory(
                    'Habit Reminders',
                    'habit_reminders',
                    'Gentle nudges to help you maintain healthy daily habits',
                    Icons.check_circle_outline,
                    Colors.green,
                  ),
                  const SizedBox(height: 16),
                  _buildNotificationCategory(
                    'Journaling Prompts',
                    'journal_prompts',
                    'Thoughtful questions to guide your mood journaling',
                    Icons.edit_note,
                    Colors.blue,
                  ),
                  const SizedBox(height: 16),
                  _buildNotificationCategory(
                    'Exercise Reminders',
                    'exercise_reminders',
                    'Motivation for mindful movement and exercise',
                    Icons.fitness_center,
                    Colors.orange,
                  ),
                  const SizedBox(height: 16),
                  _buildNotificationCategory(
                    'Wellness Check-ins',
                    'wellness_checkins',
                    'Daily mood and wellness self-assessments',
                    Icons.favorite,
                    Colors.pink,
                  ),
                  const SizedBox(height: 16),
                  _buildNotificationCategory(
                    'Digital Wellbeing',
                    'digital_wellbeing',
                    'Screen time alerts and digital detox reminders',
                    Icons.phone_android,
                    Colors.purple,
                  ),
                  const SizedBox(height: 32),
                  _buildTestNotifications(),
                  const SizedBox(height: 24),
                  _buildNotificationTips(),
                ],
              ),
            ),
    );
  }

  Widget _buildPermissionStatus() {
    final notificationsEnabled = _settings['notifications_enabled'] ?? false;
    
    return Card(
      color: notificationsEnabled ? Colors.green.shade50 : Colors.red.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  notificationsEnabled ? Icons.notifications_active : Icons.notifications_off,
                  color: notificationsEnabled ? Colors.green : Colors.red,
                  size: 28,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        notificationsEnabled ? 'Notifications Enabled' : 'Notifications Disabled',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: notificationsEnabled ? Colors.green.shade700 : Colors.red.shade700,
                        ),
                      ),
                      Text(
                        notificationsEnabled 
                            ? 'You\'ll receive wellness reminders and prompts'
                            : 'Enable notifications in your device settings to receive reminders',
                        style: TextStyle(
                          color: notificationsEnabled ? Colors.green.shade600 : Colors.red.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (!notificationsEnabled) ...[
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () async {
                  // This would typically open app settings
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please enable notifications in your device settings'),
                      duration: Duration(seconds: 3),
                    ),
                  );
                },
                icon: const Icon(Icons.settings),
                label: const Text('Open Settings'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationCategory(
    String title,
    String key,
    String description,
    IconData icon,
    Color color,
  ) {
    final isEnabled = _settings[key] ?? false;
    final globalEnabled = _settings['notifications_enabled'] ?? false;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                const SizedBox(width: 12),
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
                      Text(
                        description,
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: isEnabled && globalEnabled,
                  onChanged: globalEnabled
                      ? (value) => _updateSetting(key, value)
                      : null,
                  activeColor: color,
                ),
              ],
            ),
            if (isEnabled && globalEnabled) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: color.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.schedule, size: 16, color: color),
                    const SizedBox(width: 8),
                    Text(
                      _getScheduleText(key),
                      style: TextStyle(
                        fontSize: 12,
                        color: Color.lerp(color, Colors.black, 0.3),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTestNotifications() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.bug_report, color: Color(0xFF26A69A)),
                SizedBox(width: 8),
                Text(
                  'Test Notifications',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Test different notification types to see how they look and sound',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildTestButton('Habit Nudge', () => _testHabitNudge()),
                _buildTestButton('Journal Prompt', () => _testJournalPrompt()),
                _buildTestButton('Exercise Reminder', () => _testExerciseReminder()),
                _buildTestButton('Mood Check-in', () => _testMoodCheckIn()),
                _buildTestButton('Digital Detox', () => _testDigitalDetox()),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTestButton(String label, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF26A69A).withOpacity(0.1),
        foregroundColor: const Color(0xFF26A69A),
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      child: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }

  Widget _buildNotificationTips() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.lightbulb_outline, color: Colors.amber),
                SizedBox(width: 8),
                Text(
                  'Notification Tips',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildTip('🌟', 'Start with just 1-2 notification types to avoid overwhelm'),
            _buildTip('⏰', 'Set reminders at times when you\'re most likely to act on them'),
            _buildTip('🔕', 'You can always adjust or disable notifications later'),
            _buildTip('🎯', 'Notifications work best when paired with clear, achievable goals'),
            _buildTip('💡', 'Use the test buttons above to preview different notification styles'),
          ],
        ),
      ),
    );
  }

  Widget _buildTip(String emoji, String tip) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              tip,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  String _getScheduleText(String key) {
    switch (key) {
      case 'habit_reminders':
        return 'As scheduled per habit';
      case 'journal_prompts':
        return 'Daily at your preferred time';
      case 'exercise_reminders':
        return 'Based on your activity goals';
      case 'wellness_checkins':
        return 'Morning and evening';
      case 'digital_wellbeing':
        return 'When screen time limits are reached';
      default:
        return 'Customizable schedule';
    }
  }

  // Test notification methods
  Future<void> _testHabitNudge() async {
    await _notificationService.showHabitNudge('Meditation', customMessage: 'Test: Time for some mindful meditation! 🧘‍♀️');
    _showTestMessage('Habit nudge sent!');
  }

  Future<void> _testJournalPrompt() async {
    await _notificationService.showJournalingPrompt(customPrompt: 'Test: What made you smile today? 😊');
    _showTestMessage('Journal prompt sent!');
  }

  Future<void> _testExerciseReminder() async {
    await _notificationService.showExerciseReminder('Yoga', duration: 10);
    _showTestMessage('Exercise reminder sent!');
  }

  Future<void> _testMoodCheckIn() async {
    await _notificationService.showMoodCheckIn();
    _showTestMessage('Mood check-in sent!');
  }

  Future<void> _testDigitalDetox() async {
    await _notificationService.showDigitalDetoxReminder(customMessage: 'Test: How about a 5-minute break from screens? 📱✨');
    _showTestMessage('Digital detox reminder sent!');
  }

  void _showTestMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
        backgroundColor: const Color(0xFF26A69A),
      ),
    );
  }

  void _showNotificationHelp() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.help_outline, color: Color(0xFF26A69A)),
            SizedBox(width: 8),
            Text('About Notifications'),
          ],
        ),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'CareLink uses gentle, science-based notifications to support your mental health journey:',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
              SizedBox(height: 16),
              Text('🌱 Habit Reminders: Build consistency with timely nudges'),
              SizedBox(height: 8),
              Text('📝 Journal Prompts: Thoughtful questions for self-reflection'),
              SizedBox(height: 8),
              Text('🏃‍♀️ Exercise Reminders: Motivation for physical activity'),
              SizedBox(height: 8),
              Text('💚 Wellness Check-ins: Regular mood and wellbeing assessments'),
              SizedBox(height: 8),
              Text('📱 Digital Wellbeing: Healthy relationship with technology'),
              SizedBox(height: 16),
              Text(
                'All notifications are designed to be helpful, not intrusive. You have complete control over what you receive and when.',
                style: TextStyle(fontStyle: FontStyle.italic),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it!'),
          ),
        ],
      ),
    );
  }
}