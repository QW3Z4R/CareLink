import 'dart:math';
import 'package:flutter/material.dart';
import '../services/notification_service.dart';
import '../services/database_service.dart';
import '../models/models.dart';

/// Intelligent notification scheduler that adapts to user behavior and preferences
class SmartNotificationScheduler {
  static final SmartNotificationScheduler _instance = SmartNotificationScheduler._internal();
  factory SmartNotificationScheduler() => _instance;
  SmartNotificationScheduler._internal();

  final _notificationService = NotificationService.instance;
  final _random = Random();

  /// Initialize smart scheduling based on user's current habits and preferences
  Future<void> initializeSmartScheduling() async {
    try {
      // Get user's habits to create personalized reminders
      final habits = await DatabaseService.instance.getHabitsForDate(DateTime.now());
      
      // Schedule habit-specific reminders
      for (final habit in habits) {
        await _scheduleHabitReminders(habit);
      }

      // Schedule general wellness notifications
      await _scheduleWellnessReminders();
      
      // Schedule adaptive journaling prompts
      await _scheduleAdaptiveJournalingPrompts();
      
      // Schedule exercise reminders based on user activity
      await _scheduleExerciseReminders();
      
      debugPrint('✅ Smart notification scheduling initialized');
    } catch (e) {
      debugPrint('❌ Smart scheduling error: $e');
    }
  }

  /// Schedule reminders for specific habits
  Future<void> _scheduleHabitReminders(Habit habit) async {
    if (!habit.isCompleted) {
      // Schedule reminder 2 hours after their usual completion time, if available
      final reminderTimes = _generateOptimalReminderTimes(habit.name);
      
      for (final time in reminderTimes) {
        // Add some randomization to avoid predictability
        final randomizedTime = TimeOfDay(
          hour: time.hour,
          minute: time.minute + _random.nextInt(15), // Random 0-15 minute delay
        );
        
        await _notificationService.scheduleHabitReminders(habit.name, [randomizedTime]);
      }
    }
  }

  /// Generate optimal reminder times based on habit type and user patterns
  List<TimeOfDay> _generateOptimalReminderTimes(String habitName) {
    final habitLower = habitName.toLowerCase();
    
    // Morning habits (6 AM - 10 AM)
    if (habitLower.contains('meditation') || 
        habitLower.contains('exercise') || 
        habitLower.contains('water') ||
        habitLower.contains('vitamins')) {
      return [
        TimeOfDay(hour: 7 + _random.nextInt(2), minute: _random.nextInt(60)), // 7-8 AM
        TimeOfDay(hour: 9 + _random.nextInt(1), minute: _random.nextInt(60)), // 9-9:59 AM
      ];
    }
    
    // Evening habits (6 PM - 9 PM)
    if (habitLower.contains('reading') || 
        habitLower.contains('journal') || 
        habitLower.contains('gratitude') ||
        habitLower.contains('sleep')) {
      return [
        TimeOfDay(hour: 18 + _random.nextInt(2), minute: _random.nextInt(60)), // 6-7 PM
        TimeOfDay(hour: 20 + _random.nextInt(1), minute: _random.nextInt(60)), // 8-8:59 PM
      ];
    }
    
    // Midday habits (12 PM - 3 PM)
    if (habitLower.contains('walk') || 
        habitLower.contains('lunch') || 
        habitLower.contains('break')) {
      return [
        TimeOfDay(hour: 12 + _random.nextInt(2), minute: _random.nextInt(60)), // 12-1 PM
        TimeOfDay(hour: 14 + _random.nextInt(1), minute: _random.nextInt(60)), // 2-2:59 PM
      ];
    }
    
    // Default flexible times
    return [
      TimeOfDay(hour: 10 + _random.nextInt(2), minute: _random.nextInt(60)), // 10-11 AM
      TimeOfDay(hour: 15 + _random.nextInt(2), minute: _random.nextInt(60)), // 3-4 PM
      TimeOfDay(hour: 19 + _random.nextInt(2), minute: _random.nextInt(60)), // 7-8 PM
    ];
  }

  /// Schedule general wellness check-ins
  Future<void> _scheduleWellnessReminders() async {
    // Morning check-in
    final morningTime = TimeOfDay(
      hour: 9 + _random.nextInt(2), // 9-10 AM
      minute: _random.nextInt(60),
    );
    
    // Evening reflection
    final eveningTime = TimeOfDay(
      hour: 19 + _random.nextInt(2), // 7-8 PM
      minute: _random.nextInt(60),
    );
    
    await _notificationService.scheduleDailyMoodCheckIns([morningTime, eveningTime]);
  }

  /// Schedule adaptive journaling prompts based on user engagement
  Future<void> _scheduleAdaptiveJournalingPrompts() async {
    // Get user's mood entries to understand their journaling patterns
    final recentEntries = await DatabaseService.instance.getMoodEntries(limit: 7);
    
    TimeOfDay optimalTime;
    
    if (recentEntries.isNotEmpty) {
      // Find the most common hour for mood entries
      final hours = recentEntries.map((entry) => entry.timestamp.hour).toList();
      final mostCommonHour = _findMostCommonValue(hours) ?? 20; // Default to 8 PM
      
      optimalTime = TimeOfDay(
        hour: mostCommonHour,
        minute: _random.nextInt(30), // Random 0-30 minutes
      );
    } else {
      // Default evening time for new users
      optimalTime = TimeOfDay(
        hour: 20 + _random.nextInt(2), // 8-9 PM
        minute: _random.nextInt(60),
      );
    }
    
    await _notificationService.scheduleDailyJournalingPrompts(optimalTime);
  }

  /// Schedule exercise reminders based on user activity patterns
  Future<void> _scheduleExerciseReminders() async {
    // Morning exercise motivation
    final morningTime = TimeOfDay(
      hour: 7 + _random.nextInt(2), // 7-8 AM
      minute: _random.nextInt(30),
    );
    
    // Afternoon movement break
    final afternoonTime = TimeOfDay(
      hour: 14 + _random.nextInt(2), // 2-3 PM
      minute: _random.nextInt(60),
    );
    
    // Evening wind-down exercise
    final eveningTime = TimeOfDay(
      hour: 18 + _random.nextInt(2), // 6-7 PM
      minute: _random.nextInt(60),
    );
    
    await _notificationService.scheduleExerciseReminders([
      morningTime,
      afternoonTime,
      eveningTime,
    ]);
  }

  /// Trigger context-aware notifications based on user behavior
  Future<void> triggerContextualNotifications() async {
    final now = DateTime.now();
    
    // Check if it's been a while since last mood entry
    final recentMoodEntries = await DatabaseService.instance.getMoodEntries(limit: 1);
    if (recentMoodEntries.isEmpty || 
        now.difference(recentMoodEntries.first.timestamp).inHours > 24) {
      await _notificationService.showMoodCheckIn();
    }
    
    // Check for incomplete habits
    final todayHabits = await DatabaseService.instance.getHabitsForDate(now);
    final incompleteHabits = todayHabits.where((habit) => !habit.isCompleted).toList();
    
    if (incompleteHabits.isNotEmpty && _isOptimalReminderTime(now)) {
      final randomHabit = incompleteHabits[_random.nextInt(incompleteHabits.length)];
      await _notificationService.showHabitNudge(randomHabit.name);
    }
  }

  /// Adaptive notification frequency based on user engagement
  Future<void> adjustNotificationFrequency() async {
    // Analyze user's app usage patterns
    final recentMoodEntries = await DatabaseService.instance.getMoodEntries(limit: 7);
    final recentAssessments = await DatabaseService.instance.getAssessments();
    
    // High engagement users get more personalized notifications
    if (recentMoodEntries.length >= 5 && recentAssessments.isNotEmpty) {
      await _enableHighEngagementNotifications();
    } 
    // Low engagement users get gentler, less frequent notifications
    else if (recentMoodEntries.length <= 2) {
      await _enableLowEngagementNotifications();
    }
  }

  /// Enable notifications for highly engaged users
  Future<void> _enableHighEngagementNotifications() async {
    // More frequent but more specific notifications
    await _notificationService.updateNotificationPreference('habit_reminders', true);
    await _notificationService.updateNotificationPreference('journal_prompts', true);
    await _notificationService.updateNotificationPreference('exercise_reminders', true);
    
    // Schedule additional motivational notifications
    if (_random.nextBool()) {
      await _notificationService.showJournalingPrompt(
        customPrompt: 'You\'re doing great with your wellness journey! What positive change have you noticed recently? 🌟'
      );
    }
  }

  /// Enable gentler notifications for users with low engagement
  Future<void> _enableLowEngagementNotifications() async {
    // Focus on essential notifications only
    await _notificationService.updateNotificationPreference('habit_reminders', true);
    await _notificationService.updateNotificationPreference('journal_prompts', false);
    await _notificationService.updateNotificationPreference('exercise_reminders', false);
    
    // Send encouraging re-engagement notification
    if (_random.nextBool()) {
      await _notificationService.showMoodCheckIn();
    }
  }

  /// Send personalized milestone notifications
  Future<void> sendMilestoneNotifications() async {
    final user = await DatabaseService.instance.getUser();
    if (user == null) return;
    
    final daysSinceCreation = DateTime.now().difference(user.createdAt).inDays;
    
    // Weekly milestone
    if (daysSinceCreation % 7 == 0 && daysSinceCreation > 0) {
      await _notificationService.showHabitNudge(
        'Weekly Milestone',
        customMessage: '🎉 You\'ve been on your wellness journey for ${daysSinceCreation ~/ 7} week${daysSinceCreation ~/ 7 > 1 ? 's' : ''}! Keep going! 💪'
      );
    }
    
    // Monthly milestone
    if (daysSinceCreation % 30 == 0 && daysSinceCreation >= 30) {
      await _notificationService.showJournalingPrompt(
        customPrompt: '🏆 One month milestone! Reflect on your growth: What has changed for the better in your life? 🌱'
      );
    }
  }

  /// Send seasonal wellness tips
  Future<void> sendSeasonalNotifications() async {
    final now = DateTime.now();
    final month = now.month;
    
    // Spring wellness (March-May)
    if (month >= 3 && month <= 5) {
      await _notificationService.showExerciseReminder(
        'Outdoor Activity',
        duration: 20,
      );
    }
    // Summer hydration (June-August)
    else if (month >= 6 && month <= 8) {
      await _notificationService.showHabitNudge(
        'Hydration',
        customMessage: '☀️ Summer reminder: Stay hydrated! Your body and mind need extra water in the heat. 💧'
      );
    }
    // Fall routine (September-November)
    else if (month >= 9 && month <= 11) {
      await _notificationService.showJournalingPrompt(
        customPrompt: '🍂 As seasons change, how are you adapting your wellness routine? What feels different this fall? 🧘‍♀️'
      );
    }
    // Winter self-care (December-February)
    else {
      await _notificationService.showDigitalDetoxReminder(
        customMessage: '❄️ Winter wellness: Consider a cozy offline activity like reading, crafting, or calling a friend! 📞'
      );
    }
  }

  // UTILITY METHODS

  /// Find the most common value in a list
  int? _findMostCommonValue(List<int> values) {
    if (values.isEmpty) return null;
    
    final frequency = <int, int>{};
    for (final value in values) {
      frequency[value] = (frequency[value] ?? 0) + 1;
    }
    
    return frequency.entries
        .reduce((a, b) => a.value > b.value ? a : b)
        .key;
  }

  /// Check if current time is optimal for reminders
  bool _isOptimalReminderTime(DateTime now) {
    final hour = now.hour;
    // Avoid early morning (before 7 AM) and late night (after 10 PM)
    return hour >= 7 && hour <= 22;
  }

  /// Clear all scheduled notifications
  Future<void> clearAllScheduledNotifications() async {
    await _notificationService.cancelAllNotifications();
  }

  /// Reschedule all notifications (useful after settings changes)
  Future<void> rescheduleAllNotifications() async {
    await clearAllScheduledNotifications();
    await initializeSmartScheduling();
  }
}