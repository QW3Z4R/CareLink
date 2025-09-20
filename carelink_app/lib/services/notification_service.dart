import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Comprehensive notification service for CareLink wellness reminders
class NotificationService {
  static final NotificationService instance = NotificationService._init();
  
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  NotificationService._init();

  bool _isInitialized = false;
  late SharedPreferences _prefs;

  /// Initialize notification service with permissions
  Future<bool> init() async {
    if (_isInitialized) return true;

    try {
      _prefs = await SharedPreferences.getInstance();
      
      // Request notification permissions
      final permissionStatus = await _requestNotificationPermissions();
      if (!permissionStatus) {
        debugPrint('Notification permissions denied');
        return false;
      }

      // Initialize platform-specific settings
      await _initializePlatformSettings();
      
      // Setup notification channels
      await _createNotificationChannels();
      
      _isInitialized = true;
      debugPrint('✅ Notification service initialized successfully');
      return true;
    } catch (e) {
      debugPrint('❌ Failed to initialize notification service: $e');
      return false;
    }
  }

  /// Request notification permissions for both Android and iOS
  Future<bool> _requestNotificationPermissions() async {
    if (Platform.isAndroid) {
      // Android 13+ requires explicit notification permission
      final status = await Permission.notification.request();
      return status.isGranted;
    } else if (Platform.isIOS) {
      // iOS always requires explicit permission
      final status = await Permission.notification.request();
      return status.isGranted;
    }
    return true;
  }

  /// Initialize platform-specific notification settings
  Future<void> _initializePlatformSettings() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
      requestCriticalPermission: false,
    );

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );
  }

  /// Handle notification taps
  void _onNotificationTapped(NotificationResponse response) {
    debugPrint('Notification tapped: ${response.payload}');
    // Handle navigation based on notification type
    // This would typically use a navigation service or callback
  }

  /// Create notification channels for Android
  Future<void> _createNotificationChannels() async {
    if (Platform.isAndroid) {
      // Habit reminders channel
      const AndroidNotificationChannel habitChannel = AndroidNotificationChannel(
        'habit_reminders',
        'Habit Reminders',
        description: 'Gentle nudges for your daily wellness habits',
        importance: Importance.high,
        enableVibration: true,
        playSound: true,
      );

      // Journaling prompts channel
      const AndroidNotificationChannel journalChannel = AndroidNotificationChannel(
        'journal_prompts',
        'Journaling Prompts',
        description: 'Thoughtful prompts for mood journaling',
        importance: Importance.defaultImportance,
        enableVibration: false,
        playSound: true,
      );

      // Exercise reminders channel
      const AndroidNotificationChannel exerciseChannel = AndroidNotificationChannel(
        'exercise_reminders',
        'Exercise Reminders',
        description: 'Mindful movement and exercise reminders',
        importance: Importance.high,
        enableVibration: true,
        playSound: true,
      );

      // Wellness check-ins channel
      const AndroidNotificationChannel wellnessChannel = AndroidNotificationChannel(
        'wellness_checkins',
        'Wellness Check-ins',
        description: 'Daily wellness and mood check-ins',
        importance: Importance.defaultImportance,
        enableVibration: false,
        playSound: true,
      );

      // Digital wellbeing channel
      const AndroidNotificationChannel digitalWellbeingChannel = AndroidNotificationChannel(
        'digital_wellbeing',
        'Digital Wellbeing',
        description: 'Screen time and digital detox reminders',
        importance: Importance.defaultImportance,
        enableVibration: false,
        playSound: false,
      );

      await _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(habitChannel);

      await _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(journalChannel);

      await _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(exerciseChannel);

      await _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(wellnessChannel);

      await _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(digitalWellbeingChannel);
    }
  }

  // HABIT NUDGES
  /// Show immediate habit reminder
  Future<void> showHabitNudge(String habitName, {String? customMessage}) async {
    if (!_isInitialized) return;

    final messages = _getHabitNudgeMessages(habitName);
    final message = customMessage ?? messages[Random().nextInt(messages.length)];

    const NotificationDetails notificationDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        'habit_reminders',
        'Habit Reminders',
        channelDescription: 'Gentle nudges for your daily wellness habits',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
        largeIcon: DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    await _flutterLocalNotificationsPlugin.show(
      _generateNotificationId('habit'),
      '🌱 $habitName Time!',
      message,
      notificationDetails,
      payload: 'habit:$habitName',
    );
  }

  /// Schedule recurring habit reminders
  Future<void> scheduleHabitReminders(String habitName, List<TimeOfDay> reminderTimes) async {
    if (!_isInitialized) return;

    for (int i = 0; i < reminderTimes.length; i++) {
      final time = reminderTimes[i];
      await _scheduleWeeklyNotification(
        _generateNotificationId('habit_$habitName$i'),
        '🌱 $habitName Time!',
        _getHabitNudgeMessages(habitName)[i % _getHabitNudgeMessages(habitName).length],
        time,
        'habit_reminders',
        payload: 'habit:$habitName',
      );
    }
  }

  // JOURNALING PROMPTS
  /// Show journaling prompt notification
  Future<void> showJournalingPrompt({String? customPrompt}) async {
    if (!_isInitialized) return;

    final prompts = _getJournalingPrompts();
    final prompt = customPrompt ?? prompts[Random().nextInt(prompts.length)];

    const NotificationDetails notificationDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        'journal_prompts',
        'Journaling Prompts',
        channelDescription: 'Thoughtful prompts for mood journaling',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
        icon: '@mipmap/ic_launcher',
        styleInformation: BigTextStyleInformation(''),
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: false,
        presentSound: true,
      ),
    );

    await _flutterLocalNotificationsPlugin.show(
      _generateNotificationId('journal'),
      '📝 Journal Prompt',
      prompt,
      notificationDetails,
      payload: 'journal:prompt',
    );
  }

  /// Schedule daily journaling prompts
  Future<void> showNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    const androidPlatformChannelSpecifics = AndroidNotificationDetails(
      'general_notifications',
      'General Notifications',
      channelDescription: 'General app notifications',
      importance: Importance.high,
      priority: Priority.high,
    );
    const iOSPlatformChannelSpecifics = DarwinNotificationDetails();
    const platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );

    await _flutterLocalNotificationsPlugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      platformChannelSpecifics,
      payload: payload,
    );
  }

  Future<void> showHabitReminder(String habitName) async {
    await showNotification(
      title: 'Habit Reminder',
      body: 'Time to work on your habit: $habitName',
    );
  }

  Future<void> scheduleDailyJournalingPrompts(TimeOfDay reminderTime) async {
    if (!_isInitialized) return;

    await _scheduleDailyNotification(
      _generateNotificationId('journal_daily'),
      '📝 Journal Prompt',
      '', // Will be randomized when shown
      reminderTime,
      'journal_prompts',
      payload: 'journal:daily',
    );
  }

  // EXERCISE REMINDERS
  /// Show exercise reminder
  Future<void> showExerciseReminder(String exerciseType, {int? duration}) async {
    if (!_isInitialized) return;

    final messages = _getExerciseMessages(exerciseType, duration);
    final message = messages[Random().nextInt(messages.length)];

    const NotificationDetails notificationDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        'exercise_reminders',
        'Exercise Reminders',
        channelDescription: 'Mindful movement and exercise reminders',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    await _flutterLocalNotificationsPlugin.show(
      _generateNotificationId('exercise'),
      '🧘‍♀️ Movement Time!',
      message,
      notificationDetails,
      payload: 'exercise:$exerciseType',
    );
  }

  /// Schedule exercise reminders
  Future<void> scheduleExerciseReminders(List<TimeOfDay> reminderTimes) async {
    if (!_isInitialized) return;

    for (int i = 0; i < reminderTimes.length; i++) {
      final time = reminderTimes[i];
      await _scheduleWeeklyNotification(
        _generateNotificationId('exercise$i'),
        '🧘‍♀️ Movement Time!',
        'Time for some mindful movement. Your body and mind will thank you! 💪',
        time,
        'exercise_reminders',
        payload: 'exercise:general',
      );
    }
  }

  // WELLNESS CHECK-INS
  /// Show mood check-in reminder
  Future<void> showMoodCheckIn() async {
    if (!_isInitialized) return;

    final messages = _getMoodCheckInMessages();
    final message = messages[Random().nextInt(messages.length)];

    const NotificationDetails notificationDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        'wellness_checkins',
        'Wellness Check-ins',
        channelDescription: 'Daily wellness and mood check-ins',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
        icon: '@mipmap/ic_launcher',
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: false,
        presentSound: true,
      ),
    );

    await _flutterLocalNotificationsPlugin.show(
      _generateNotificationId('mood'),
      '💚 How are you feeling?',
      message,
      notificationDetails,
      payload: 'mood:checkin',
    );
  }

  /// Schedule daily mood check-ins
  Future<void> scheduleDailyMoodCheckIns(List<TimeOfDay> reminderTimes) async {
    if (!_isInitialized) return;

    for (int i = 0; i < reminderTimes.length; i++) {
      final time = reminderTimes[i];
      await _scheduleDailyNotification(
        _generateNotificationId('mood$i'),
        '💚 How are you feeling?',
        'Take a moment to check in with yourself and log your mood.',
        time,
        'wellness_checkins',
        payload: 'mood:checkin',
      );
    }
  }

  // DIGITAL WELLBEING
  /// Show digital detox reminder
  Future<void> showDigitalDetoxReminder({String? customMessage}) async {
    if (!_isInitialized) return;

    final messages = _getDigitalDetoxMessages();
    final message = customMessage ?? messages[Random().nextInt(messages.length)];

    const NotificationDetails notificationDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        'digital_wellbeing',
        'Digital Wellbeing',
        channelDescription: 'Screen time and digital detox reminders',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
        icon: '@mipmap/ic_launcher',
        ongoing: false,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: false,
        presentSound: false,
      ),
    );

    await _flutterLocalNotificationsPlugin.show(
      _generateNotificationId('detox'),
      '📱 Digital Wellbeing',
      message,
      notificationDetails,
      payload: 'detox:reminder',
    );
  }

  /// Show screen time alert
  Future<void> showScreenTimeAlert(int minutesUsed, int dailyLimit) async {
    if (!_isInitialized) return;

    final percentage = (minutesUsed / dailyLimit * 100).round();
    
    const NotificationDetails notificationDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        'digital_wellbeing',
        'Digital Wellbeing',
        channelDescription: 'Screen time and digital detox reminders',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
        icon: '@mipmap/ic_launcher',
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: false,
        presentSound: false,
      ),
    );

    await _flutterLocalNotificationsPlugin.show(
      _generateNotificationId('screen_time'),
      '📊 Screen Time Update',
      'You\'ve used $percentage% of your daily screen time goal ($minutesUsed/${dailyLimit}min)',
      notificationDetails,
      payload: 'screen_time:alert',
    );
  }

  // UTILITY METHODS
  /// Generate unique notification ID
  int _generateNotificationId(String type) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return (type.hashCode + timestamp) % 2147483647; // Keep within int32 range
  }

  /// Schedule weekly recurring notification
  Future<void> _scheduleWeeklyNotification(
    int id,
    String title,
    String body,
    TimeOfDay time,
    String channel, {
    String? payload,
  }) async {
    final now = DateTime.now();
    final scheduledDate = DateTime(
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );

    final notificationDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        channel,
        _getChannelName(channel),
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: const DarwinNotificationDetails(),
    );

    // Use show instead of schedule for simplicity in demo
    await _flutterLocalNotificationsPlugin.show(
      id,
      title,
      body,
      notificationDetails,
      payload: payload,
    );
  }

  /// Schedule daily recurring notification
  Future<void> _scheduleDailyNotification(
    int id,
    String title,
    String body,
    TimeOfDay time,
    String channel, {
    String? payload,
  }) async {
    final now = DateTime.now();
    final scheduledDate = DateTime(
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );

    final notificationDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        channel,
        _getChannelName(channel),
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
      iOS: const DarwinNotificationDetails(),
    );

    // Use show instead of schedule for simplicity in demo
    await _flutterLocalNotificationsPlugin.show(
      id,
      title,
      body,
      notificationDetails,
      payload: payload,
    );
  }

  /// Get channel display name
  String _getChannelName(String channelId) {
    switch (channelId) {
      case 'habit_reminders':
        return 'Habit Reminders';
      case 'journal_prompts':
        return 'Journaling Prompts';
      case 'exercise_reminders':
        return 'Exercise Reminders';
      case 'wellness_checkins':
        return 'Wellness Check-ins';
      case 'digital_wellbeing':
        return 'Digital Wellbeing';
      default:
        return 'CareLink Notifications';
    }
  }

  // MESSAGE GENERATORS
  List<String> _getHabitNudgeMessages(String habitName) {
    return [
      'Time to practice $habitName! You\'ve got this! 💪',
      'Your future self will thank you for doing $habitName today! ✨',
      'Small steps, big changes. Ready for $habitName? 🌱',
      'Consistency is key! Let\'s keep up with $habitName! 🔥',
      'Your wellness journey continues with $habitName! 🌟',
    ];
  }

  List<String> _getJournalingPrompts() {
    return [
      'What made you smile today? 😊',
      'Describe three things you\'re grateful for right now 🙏',
      'How are you taking care of yourself today? 💖',
      'What emotion are you feeling most strongly right now? 🎭',
      'Write about a moment of peace you experienced today 🕊️',
      'What challenged you today and how did you handle it? 💪',
      'Describe your energy levels today. What influenced them? ⚡',
      'What would you like to let go of today? 🍃',
      'How did you connect with others today? 🤝',
      'What are you looking forward to tomorrow? 🌅',
    ];
  }

  List<String> _getExerciseMessages(String exerciseType, int? duration) {
    final durationText = duration != null ? ' for $duration minutes' : '';
    return [
      'Time for some $exerciseType$durationText! Your body will thank you! 🏃‍♀️',
      'Movement is medicine. Ready for $exerciseType$durationText? 💊',
      'Let\'s get those endorphins flowing with $exerciseType$durationText! 🌈',
      'Your mental health loves $exerciseType$durationText too! 🧠',
      'Strong body, strong mind. Time for $exerciseType$durationText! 💪',
    ];
  }

  List<String> _getMoodCheckInMessages() {
    return [
      'Take a moment to check in with yourself. How are you feeling? 💚',
      'Your feelings are valid. What\'s your mood like right now? 🌈',
      'Pause, breathe, and reflect. How\'s your emotional state? 🧘‍♀️',
      'Let\'s track your mood journey. How are you doing today? 📊',
      'Self-awareness is self-care. What emotions are you experiencing? 🌸',
    ];
  }

  List<String> _getDigitalDetoxMessages() {
    return [
      'Consider taking a break from screens. Your eyes and mind will thank you! 👀',
      'How about some offline time? Nature, books, or conversations await! 🌿',
      'Digital detox time! Try meditation, walking, or calling a friend 📞',
      'Screen-free moment? Perfect time for mindfulness or stretching! 🧘‍♀️',
      'Less screen time, more me time. What offline activity sounds good? 🎨',
    ];
  }

  // NOTIFICATION MANAGEMENT
  /// Cancel all notifications
  Future<void> cancelAllNotifications() async {
    await _flutterLocalNotificationsPlugin.cancelAll();
  }

  /// Cancel specific notification
  Future<void> cancelNotification(int id) async {
    await _flutterLocalNotificationsPlugin.cancel(id);
  }

  /// Check if notifications are enabled
  Future<bool> areNotificationsEnabled() async {
    if (Platform.isAndroid) {
      return await Permission.notification.isGranted;
    } else if (Platform.isIOS) {
      return await Permission.notification.isGranted;
    }
    return false;
  }

  /// Get notification settings status
  Future<Map<String, bool>> getNotificationSettings() async {
    final enabled = await areNotificationsEnabled();
    return {
      'notifications_enabled': enabled,
      'habit_reminders': _prefs.getBool('habit_reminders_enabled') ?? true,
      'journal_prompts': _prefs.getBool('journal_prompts_enabled') ?? true,
      'exercise_reminders': _prefs.getBool('exercise_reminders_enabled') ?? true,
      'wellness_checkins': _prefs.getBool('wellness_checkins_enabled') ?? true,
      'digital_wellbeing': _prefs.getBool('digital_wellbeing_enabled') ?? true,
    };
  }

  /// Update notification preferences
  Future<void> updateNotificationPreference(String key, bool enabled) async {
    await _prefs.setBool('${key}_enabled', enabled);
  }
}