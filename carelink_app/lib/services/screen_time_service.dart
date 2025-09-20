import 'dart:io';
import 'package:flutter/material.dart';
import 'package:usage_stats/usage_stats.dart';
import 'package:app_usage/app_usage.dart';
import 'package:device_info_plus/device_info_plus.dart';

class ScreenTimeService {
  static final ScreenTimeService _instance = ScreenTimeService._internal();
  factory ScreenTimeService() => _instance;
  ScreenTimeService._internal();

  static ScreenTimeService get instance => _instance;

  // Get today's screen time data
  Future<Map<String, dynamic>> getTodayScreenTime() async {
    try {
      DateTime now = DateTime.now();
      DateTime startOfDay = DateTime(now.year, now.month, now.day);
      DateTime endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);

      if (Platform.isAndroid) {
        return await _getAndroidScreenTime(startOfDay, endOfDay);
      } else if (Platform.isIOS) {
        return await _getIOSScreenTime(startOfDay, endOfDay);
      }
    } catch (e) {
      debugPrint('Error getting today screen time: $e');
    }

    return _getMockScreenTimeData();
  }

  // Get weekly screen time data
  Future<List<Map<String, dynamic>>> getWeeklyScreenTime() async {
    try {
      DateTime now = DateTime.now();
      DateTime startOfWeek = now.subtract(Duration(days: 7));

      List<Map<String, dynamic>> weeklyData = [];

      for (int i = 0; i < 7; i++) {
        DateTime date = startOfWeek.add(Duration(days: i));
        DateTime startOfDay = DateTime(date.year, date.month, date.day);
        DateTime endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

        Map<String, dynamic> dayData;
        if (Platform.isAndroid) {
          dayData = await _getAndroidScreenTime(startOfDay, endOfDay);
        } else if (Platform.isIOS) {
          dayData = await _getIOSScreenTime(startOfDay, endOfDay);
        } else {
          dayData = _getMockScreenTimeData();
        }

        dayData['date'] = date;
        weeklyData.add(dayData);
      }

      return weeklyData;
    } catch (e) {
      debugPrint('Error getting weekly screen time: $e');
      return _getMockWeeklyData();
    }
  }

  // Android screen time implementation
  Future<Map<String, dynamic>> _getAndroidScreenTime(DateTime start, DateTime end) async {
    try {
      // Check if usage stats permission is granted
      bool isGranted = await UsageStats.checkUsagePermission() ?? false;
      
      if (!isGranted) {
        // Request permission
        UsageStats.grantUsagePermission();
        return _getMockScreenTimeData();
      }

      // Get usage stats
      List<UsageInfo> usageStats = await UsageStats.queryUsageStats(start, end) ?? [];
      
      int totalScreenTime = 0;
      int totalUnlocks = 0;
      Map<String, int> appUsage = {};
      List<Map<String, dynamic>> apps = [];

      for (UsageInfo info in usageStats) {
        final timeInForegroundStr = info.totalTimeInForeground;
        if (timeInForegroundStr != null) {
          // Try to parse the time as an integer
          final timeInForeground = int.tryParse(timeInForegroundStr.toString()) ?? 0;
          if (timeInForeground > 0) {
            totalScreenTime += timeInForeground;
            
            appUsage[info.packageName ?? 'Unknown'] = timeInForeground;
            
            apps.add({
              'name': _getAppDisplayName(info.packageName ?? 'Unknown'),
              'packageName': info.packageName,
              'timeInForeground': timeInForeground,
              'firstTimeStamp': info.firstTimeStamp,
              'lastTimeStamp': info.lastTimeStamp,
              'lastTimeUsed': info.lastTimeUsed,
            });
          }
        }
      }

      // Sort apps by usage time
      apps.sort((a, b) => (b['timeInForeground'] ?? 0).compareTo(a['timeInForeground'] ?? 0));

      return {
        'totalScreenTime': totalScreenTime,
        'totalUnlocks': totalUnlocks,
        'mostUsedApps': apps.take(10).toList(),
        'appUsage': appUsage,
        'hasRealData': true,
      };
    } catch (e) {
      debugPrint('Error getting Android screen time: $e');
      return _getMockScreenTimeData();
    }
  }

  // iOS screen time implementation
  Future<Map<String, dynamic>> _getIOSScreenTime(DateTime start, DateTime end) async {
    try {
      // iOS screen time requires special entitlements and approval
      // For now, we'll use app_usage package for basic data
      List<AppUsageInfo> appUsage = await AppUsage().getAppUsage(start, end);
      
      int totalScreenTime = 0;
      List<Map<String, dynamic>> apps = [];

      for (AppUsageInfo info in appUsage) {
        int usageTime = info.usage.inMilliseconds;
        totalScreenTime += usageTime;
        
        apps.add({
          'name': info.appName,
          'packageName': info.packageName,
          'timeInForeground': usageTime,
          'startDate': info.startDate,
          'endDate': info.endDate,
        });
      }

      // Sort apps by usage time
      apps.sort((a, b) => (b['timeInForeground'] ?? 0).compareTo(a['timeInForeground'] ?? 0));

      return {
        'totalScreenTime': totalScreenTime,
        'totalUnlocks': 0, // Not available on iOS without special entitlements
        'mostUsedApps': apps.take(10).toList(),
        'hasRealData': true,
      };
    } catch (e) {
      debugPrint('Error getting iOS screen time: $e');
      return _getMockScreenTimeData();
    }
  }

  // Get app display name from package name
  String _getAppDisplayName(String packageName) {
    Map<String, String> commonApps = {
      'com.android.chrome': 'Chrome',
      'com.google.android.youtube': 'YouTube',
      'com.facebook.katana': 'Facebook',
      'com.instagram.android': 'Instagram',
      'com.twitter.android': 'Twitter',
      'com.whatsapp': 'WhatsApp',
      'com.snapchat.android': 'Snapchat',
      'com.tiktok.app': 'TikTok',
      'com.spotify.music': 'Spotify',
      'com.netflix.mediaclient': 'Netflix',
      'com.android.vending': 'Play Store',
      'com.google.android.gm': 'Gmail',
      'com.google.android.apps.maps': 'Google Maps',
      'com.amazon.mShop.android.shopping': 'Amazon',
      'com.uber.app': 'Uber',
    };

    return commonApps[packageName] ?? packageName.split('.').last;
  }

  // Mock screen time data for fallback
  Map<String, dynamic> _getMockScreenTimeData() {
    return {
      'totalScreenTime': 4 * 60 * 60 * 1000, // 4 hours in milliseconds
      'totalUnlocks': 85,
      'mostUsedApps': [
        {
          'name': 'Social Media',
          'packageName': 'com.example.social',
          'timeInForeground': 1.5 * 60 * 60 * 1000, // 1.5 hours
        },
        {
          'name': 'Entertainment',
          'packageName': 'com.example.entertainment',
          'timeInForeground': 1 * 60 * 60 * 1000, // 1 hour
        },
        {
          'name': 'Productivity',
          'packageName': 'com.example.productivity',
          'timeInForeground': 45 * 60 * 1000, // 45 minutes
        },
        {
          'name': 'Games',
          'packageName': 'com.example.games',
          'timeInForeground': 30 * 60 * 1000, // 30 minutes
        },
        {
          'name': 'News',
          'packageName': 'com.example.news',
          'timeInForeground': 15 * 60 * 1000, // 15 minutes
        },
      ],
      'hasRealData': false,
    };
  }

  // Mock weekly data for fallback
  List<Map<String, dynamic>> _getMockWeeklyData() {
    List<Map<String, dynamic>> weeklyData = [];
    DateTime now = DateTime.now();

    for (int i = 6; i >= 0; i--) {
      DateTime date = now.subtract(Duration(days: i));
      weeklyData.add({
        'date': date,
        'totalScreenTime': (3 + (i % 3)) * 60 * 60 * 1000, // 3-5 hours varying
        'totalUnlocks': 70 + (i * 5),
        'mostUsedApps': [
          {
            'name': 'Social Media',
            'timeInForeground': (1 + (i % 2) * 0.5) * 60 * 60 * 1000,
          },
          {
            'name': 'Entertainment',
            'timeInForeground': (0.8 + (i % 3) * 0.3) * 60 * 60 * 1000,
          },
        ],
        'hasRealData': false,
      });
    }

    return weeklyData;
  }

  // Format screen time duration
  String formatScreenTime(int milliseconds) {
    Duration duration = Duration(milliseconds: milliseconds);
    
    if (duration.inHours > 0) {
      int hours = duration.inHours;
      int minutes = duration.inMinutes.remainder(60);
      return '${hours}h ${minutes}m';
    } else {
      int minutes = duration.inMinutes;
      return '${minutes}m';
    }
  }

  // Get screen time category based on duration
  String getScreenTimeCategory(int milliseconds) {
    int hours = Duration(milliseconds: milliseconds).inHours;
    
    if (hours < 2) {
      return 'Low';
    } else if (hours < 4) {
      return 'Moderate';
    } else if (hours < 6) {
      return 'High';
    } else {
      return 'Very High';
    }
  }

  // Get screen time health assessment
  Map<String, dynamic> getScreenTimeAssessment(int milliseconds) {
    int hours = Duration(milliseconds: milliseconds).inHours;
    
    if (hours < 2) {
      return {
        'status': 'Excellent',
        'color': Colors.green,
        'message': 'Great job managing your screen time!',
        'recommendation': 'Keep up the good work with balanced device usage.',
      };
    } else if (hours < 4) {
      return {
        'status': 'Good',
        'color': Colors.lightGreen,
        'message': 'Your screen time is within a healthy range.',
        'recommendation': 'Consider taking regular breaks every hour.',
      };
    } else if (hours < 6) {
      return {
        'status': 'Moderate',
        'color': Colors.orange,
        'message': 'Your screen time is getting high.',
        'recommendation': 'Try to reduce usage by 30 minutes daily.',
      };
    } else {
      return {
        'status': 'High',
        'color': Colors.red,
        'message': 'Your screen time is concerning.',
        'recommendation': 'Consider digital detox breaks and app usage limits.',
      };
    }
  }

  // Check if usage stats permission is granted (Android)
  Future<bool> hasUsageStatsPermission() async {
    if (Platform.isAndroid) {
      try {
        return await UsageStats.checkUsagePermission() ?? false;
      } catch (e) {
        debugPrint('Error checking usage stats permission: $e');
        return false;
      }
    }
    return true; // iOS doesn't need this permission check
  }

  // Request usage stats permission (Android)
  Future<void> requestUsageStatsPermission() async {
    if (Platform.isAndroid) {
      try {
        await UsageStats.grantUsagePermission();
      } catch (e) {
        debugPrint('Error requesting usage stats permission: $e');
      }
    }
  }
}