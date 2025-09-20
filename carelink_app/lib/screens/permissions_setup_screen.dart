import 'package:flutter/material.dart';
import '../services/permissions_service.dart';
import '../services/screen_time_service.dart';
import '../services/location_service.dart';

class PermissionsSetupScreen extends StatefulWidget {
  const PermissionsSetupScreen({super.key});

  @override
  State<PermissionsSetupScreen> createState() => _PermissionsSetupScreenState();
}

class _PermissionsSetupScreenState extends State<PermissionsSetupScreen> {
  Map<String, bool> _permissions = {};
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _checkCurrentPermissions();
  }

  Future<void> _checkCurrentPermissions() async {
    setState(() {
      _isLoading = true;
    });

    try {
      Map<String, bool> permissions = {};
      
      // Check location permission
      permissions['location'] = await PermissionsService.instance.isLocationPermissionGranted();
      
      // Check screen time permission
      permissions['screen_time'] = await ScreenTimeService.instance.hasUsageStatsPermission();
      
      // Check if location service is available
      permissions['location_service'] = await LocationService.instance.isLocationServiceAvailable();

      setState(() {
        _permissions = permissions;
      });
    } catch (e) {
      debugPrint('Error checking permissions: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _requestAllPermissions() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final results = await PermissionsService.instance.requestPermissionsWithExplanation(context);
      
      setState(() {
        _permissions.addAll(results);
      });

      _showPermissionResults(results);
    } catch (e) {
      debugPrint('Error requesting permissions: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error requesting permissions. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showPermissionResults(Map<String, bool> results) {
    final granted = results.values.where((granted) => granted).length;
    final total = results.length;

    String message;
    Color backgroundColor;

    if (granted == total) {
      message = 'All permissions granted! CareLink now has full access to provide personalized wellness insights.';
      backgroundColor = Colors.green;
    } else if (granted > 0) {
      message = '$granted of $total permissions granted. Some features may be limited.';
      backgroundColor = Colors.orange;
    } else {
      message = 'No permissions granted. CareLink will use mock data for demonstration.';
      backgroundColor = Colors.red;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Permissions Setup'),
        backgroundColor: Theme.of(context).primaryColor,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildIntroCard(),
                  const SizedBox(height: 24),
                  _buildPermissionsList(),
                  const SizedBox(height: 24),
                  _buildActionButtons(),
                  const SizedBox(height: 24),
                  _buildPrivacyInfo(),
                ],
              ),
            ),
    );
  }

  Widget _buildIntroCard() {
    return Card(
      color: Theme.of(context).primaryColor.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.security,
                  color: Theme.of(context).primaryColor,
                  size: 32,
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Enhance Your Wellness Experience',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'CareLink can provide more accurate and personalized wellness insights with your permission to access certain device features. All data stays private and secure on your device.',
            ),
            const SizedBox(height: 12),
            const Text(
              'You can grant permissions now or skip and enable them later in your device settings.',
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPermissionsList() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Required Permissions',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildPermissionItem(
              'Location Access',
              'Get location-based wellness recommendations and track outdoor activities',
              Icons.location_on,
              Colors.blue,
              _permissions['location'] ?? false,
              () => _requestSinglePermission('location'),
            ),
            const Divider(),
            _buildPermissionItem(
              'Screen Time Tracking',
              'Monitor device usage patterns and provide digital wellness insights',
              Icons.phone_android,
              Colors.orange,
              _permissions['screen_time'] ?? false,
              () => _requestSinglePermission('screen_time'),
            ),
            const Divider(),
            _buildPermissionItem(
              'Notifications',
              'Send helpful reminders and wellness notifications',
              Icons.notifications,
              Colors.green,
              _permissions['notifications'] ?? false,
              () => _requestSinglePermission('notifications'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPermissionItem(
    String title,
    String description,
    IconData icon,
    Color color,
    bool isGranted,
    VoidCallback onTap,
  ) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: color),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text(description),
      trailing: isGranted
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.green[100],
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check, color: Colors.green, size: 16),
                  SizedBox(width: 4),
                  Text(
                    'Granted',
                    style: TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            )
          : TextButton(
              onPressed: onTap,
              child: const Text('Grant'),
            ),
    );
  }

  Future<void> _requestSinglePermission(String permissionType) async {
    try {
      bool granted = false;

      switch (permissionType) {
        case 'location':
          granted = await PermissionsService.instance.isLocationPermissionGranted();
          if (!granted) {
            final results = await PermissionsService.instance.requestAllPermissions();
            granted = results['location'] ?? false;
          }
          break;
        case 'screen_time':
          await ScreenTimeService.instance.requestUsageStatsPermission();
          granted = await ScreenTimeService.instance.hasUsageStatsPermission();
          break;
        case 'notifications':
          final results = await PermissionsService.instance.requestAllPermissions();
          granted = results['notifications'] ?? false;
          break;
      }

      setState(() {
        _permissions[permissionType] = granted;
      });

      if (granted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${permissionType.replaceAll('_', ' ')} permission granted!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      debugPrint('Error requesting $permissionType permission: $e');
    }
  }

  Widget _buildActionButtons() {
    final allGranted = _permissions.values.every((granted) => granted);
    final someGranted = _permissions.values.any((granted) => granted);

    return Column(
      children: [
        if (!allGranted)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _requestAllPermissions,
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text(
                'Grant All Permissions',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: Text(
              allGranted ? 'Continue' : 'Skip for Now',
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ),
        if (someGranted) ...[
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => PermissionsService.instance.openAppSettings(),
            child: const Text('Open App Settings'),
          ),
        ],
      ],
    );
  }

  Widget _buildPrivacyInfo() {
    return Card(
      color: Colors.grey[50],
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.privacy_tip,
                  color: Colors.grey[600],
                ),
                const SizedBox(width: 8),
                Text(
                  'Your Privacy Matters',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '• All data is processed locally on your device\n'
              '• No personal information is shared with third parties\n'
              '• You can revoke permissions at any time\n'
              '• Data is used only to improve your wellness experience',
              style: TextStyle(color: Colors.grey[700]),
            ),
            const SizedBox(height: 12),
            Text(
              'Learn more about our privacy practices in the app settings.',
              style: TextStyle(
                color: Colors.grey[600],
                fontStyle: FontStyle.italic,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}