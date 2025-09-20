import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:geolocator/geolocator.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'dart:io';

class PermissionsService {
  static final PermissionsService _instance = PermissionsService._internal();
  factory PermissionsService() => _instance;
  PermissionsService._internal();

  static PermissionsService get instance => _instance;

  // Check and request all required permissions
  Future<Map<String, bool>> requestAllPermissions() async {
    Map<String, bool> permissionResults = {};

    try {
      // Location permissions
      permissionResults['location'] = await _requestLocationPermission();
      
      // Screen time / App usage permissions
      permissionResults['screen_time'] = await _requestScreenTimePermission();
      
      // Notification permissions
      permissionResults['notifications'] = await _requestNotificationPermission();
      
      // Storage permissions (Android)
      if (Platform.isAndroid) {
        permissionResults['storage'] = await _requestStoragePermission();
      }
      
      // Phone state permission (Android - for device info)
      if (Platform.isAndroid) {
        permissionResults['phone_state'] = await _requestPhoneStatePermission();
      }

    } catch (e) {
      debugPrint('Error requesting permissions: $e');
    }

    return permissionResults;
  }

  // Location permission
  Future<bool> _requestLocationPermission() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      
      if (permission == LocationPermission.deniedForever) {
        return false;
      }
      
      return permission == LocationPermission.whileInUse || 
             permission == LocationPermission.always;
    } catch (e) {
      debugPrint('Error requesting location permission: $e');
      return false;
    }
  }

  // Screen time / App usage permission
  Future<bool> _requestScreenTimePermission() async {
    try {
      if (Platform.isAndroid) {
        // Android: Request usage stats permission
        final status = await Permission.systemAlertWindow.request();
        return status.isGranted;
      } else if (Platform.isIOS) {
        // iOS: Request screen time permission (iOS 14+)
        // Note: This requires special entitlements and App Store approval
        return true; // For now, return true as it's complex to implement
      }
      return false;
    } catch (e) {
      debugPrint('Error requesting screen time permission: $e');
      return false;
    }
  }

  // Notification permission
  Future<bool> _requestNotificationPermission() async {
    try {
      final status = await Permission.notification.request();
      return status.isGranted;
    } catch (e) {
      debugPrint('Error requesting notification permission: $e');
      return false;
    }
  }

  // Storage permission (Android)
  Future<bool> _requestStoragePermission() async {
    try {
      final status = await Permission.storage.request();
      return status.isGranted;
    } catch (e) {
      debugPrint('Error requesting storage permission: $e');
      return false;
    }
  }

  // Phone state permission (Android)
  Future<bool> _requestPhoneStatePermission() async {
    try {
      final status = await Permission.phone.request();
      return status.isGranted;
    } catch (e) {
      debugPrint('Error requesting phone state permission: $e');
      return false;
    }
  }

  // Check if location permission is granted
  Future<bool> isLocationPermissionGranted() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      return permission == LocationPermission.whileInUse || 
             permission == LocationPermission.always;
    } catch (e) {
      return false;
    }
  }

  // Check if screen time permission is granted
  Future<bool> isScreenTimePermissionGranted() async {
    try {
      if (Platform.isAndroid) {
        final status = await Permission.systemAlertWindow.status;
        return status.isGranted;
      } else {
        return true; // iOS implementation would go here
      }
    } catch (e) {
      return false;
    }
  }

  // Get current location
  Future<Position?> getCurrentLocation() async {
    try {
      if (!await isLocationPermissionGranted()) {
        return null;
      }
      
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );
    } catch (e) {
      debugPrint('Error getting current location: $e');
      return null;
    }
  }

  // Open app settings for manual permission management
  Future<void> openAppSettings() async {
    try {
      await openAppSettings();
    } catch (e) {
      debugPrint('Error opening app settings: $e');
    }
  }

  // Show permission explanation dialog
  Future<bool?> showPermissionDialog(
    BuildContext context,
    String title,
    String description,
    String permissionType,
  ) async {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(
                _getPermissionIcon(permissionType),
                color: Theme.of(context).primaryColor,
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(title)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(description),
              const SizedBox(height: 16),
              const Text(
                'Why we need this permission:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(_getPermissionReason(permissionType)),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Not Now'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Grant Permission'),
            ),
          ],
        );
      },
    );
  }

  IconData _getPermissionIcon(String permissionType) {
    switch (permissionType) {
      case 'location':
        return Icons.location_on;
      case 'screen_time':
        return Icons.phone_android;
      case 'notifications':
        return Icons.notifications;
      case 'storage':
        return Icons.storage;
      default:
        return Icons.security;
    }
  }

  String _getPermissionReason(String permissionType) {
    switch (permissionType) {
      case 'location':
        return '• Provide location-based wellness recommendations\n'
               '• Track outdoor activities and exercise\n'
               '• Suggest nearby parks or wellness facilities';
      case 'screen_time':
        return '• Monitor your digital device usage\n'
               '• Provide insights on screen time patterns\n'
               '• Help maintain healthy digital habits';
      case 'notifications':
        return '• Send gentle reminders for habits\n'
               '• Notify you for mood check-ins\n'
               '• Alert for mindful breaks';
      case 'storage':
        return '• Save your wellness data locally\n'
               '• Store mood journal entries and photos\n'
               '• Cache offline content';
      default:
        return 'This permission helps improve your wellness experience.';
    }
  }

  // Request permissions with user-friendly explanations
  Future<Map<String, bool>> requestPermissionsWithExplanation(BuildContext context) async {
    Map<String, bool> results = {};

    // Location permission
    bool? locationConsent = await showPermissionDialog(
      context,
      'Location Access',
      'CareLink would like to access your location to provide personalized wellness recommendations.',
      'location',
    );
    
    if (locationConsent == true) {
      results['location'] = await _requestLocationPermission();
    } else {
      results['location'] = false;
    }

    // Screen time permission
    bool? screenTimeConsent = await showPermissionDialog(
      context,
      'Screen Time Access',
      'CareLink would like to monitor your screen time to help you maintain healthy digital habits.',
      'screen_time',
    );
    
    if (screenTimeConsent == true) {
      results['screen_time'] = await _requestScreenTimePermission();
    } else {
      results['screen_time'] = false;
    }

    // Notifications permission
    bool? notificationConsent = await showPermissionDialog(
      context,
      'Notifications',
      'CareLink would like to send you helpful reminders and wellness notifications.',
      'notifications',
    );
    
    if (notificationConsent == true) {
      results['notifications'] = await _requestNotificationPermission();
    } else {
      results['notifications'] = false;
    }

    return results;
  }

  // Get device information
  Future<Map<String, String>> getDeviceInfo() async {
    Map<String, String> deviceInfo = {};
    DeviceInfoPlugin deviceInfoPlugin = DeviceInfoPlugin();

    try {
      if (Platform.isAndroid) {
        AndroidDeviceInfo androidInfo = await deviceInfoPlugin.androidInfo;
        deviceInfo['platform'] = 'Android';
        deviceInfo['model'] = androidInfo.model;
        deviceInfo['version'] = androidInfo.version.release;
        deviceInfo['sdk'] = androidInfo.version.sdkInt.toString();
      } else if (Platform.isIOS) {
        IosDeviceInfo iosInfo = await deviceInfoPlugin.iosInfo;
        deviceInfo['platform'] = 'iOS';
        deviceInfo['model'] = iosInfo.model;
        deviceInfo['version'] = iosInfo.systemVersion;
        deviceInfo['name'] = iosInfo.name;
      }
    } catch (e) {
      debugPrint('Error getting device info: $e');
    }

    return deviceInfo;
  }
}