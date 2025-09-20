import 'package:flutter/material.dart';
import 'package:carelink_app/models/models.dart';
import 'package:carelink_app/services/database_service.dart';
import 'package:carelink_app/config/health_standards.dart';
import 'package:carelink_app/services/screen_time_service.dart';
import 'package:carelink_app/services/permissions_service.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

class ScreenTimeScreen extends StatefulWidget {
  const ScreenTimeScreen({super.key});

  @override
  State<ScreenTimeScreen> createState() => _ScreenTimeScreenState();
}

class _ScreenTimeScreenState extends State<ScreenTimeScreen> {
  List<ScreenTimeLog> _logs = [];
  DateTime _selectedDate = DateTime.now();
  bool _isBreakTime = false;
  Map<String, dynamic> _todayScreenTime = {};
  List<Map<String, dynamic>> _weeklyScreenTime = [];
  bool _hasPermissions = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkPermissionsAndLoadData();
  }

  Future<void> _checkPermissionsAndLoadData() async {
    setState(() {
      _isLoading = true;
    });

    // Check if we have necessary permissions
    _hasPermissions = await ScreenTimeService.instance.hasUsageStatsPermission();
    
    if (!_hasPermissions) {
      _showPermissionDialog();
    }

    await _loadScreenTimeData();
    await _loadScreenTimeLogs();
    
    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _loadScreenTimeData() async {
    try {
      // Load today's data
      _todayScreenTime = await ScreenTimeService.instance.getTodayScreenTime();
      
      // Load weekly data
      _weeklyScreenTime = await ScreenTimeService.instance.getWeeklyScreenTime();
      
      setState(() {});
    } catch (e) {
      debugPrint('Error loading screen time data: $e');
    }
  }

  Future<void> _loadScreenTimeLogs() async {
    final logs = await DatabaseService.instance.getScreenTimeLogs();
    setState(() {
      _logs = logs;
    });
  }

  void _showPermissionDialog() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.security, color: Colors.orange),
              SizedBox(width: 8),
              Text('Screen Time Permissions'),
            ],
          ),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('CareLink needs access to your device usage data to provide accurate screen time tracking.'),
              SizedBox(height: 16),
              Text('We use this data to:'),
              Text('• Track your daily screen time'),
              Text('• Provide usage insights'),
              Text('• Help you maintain healthy digital habits'),
              SizedBox(height: 16),
              Text('Your data is kept private and secure on your device.',
                style: TextStyle(fontStyle: FontStyle.italic, fontSize: 12)),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                // Continue with mock data
              },
              child: const Text('Use Mock Data'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await ScreenTimeService.instance.requestUsageStatsPermission();
                await _checkPermissionsAndLoadData();
              },
              child: const Text('Grant Permission'),
            ),
          ],
        ),
      );
    });
  }

  Future<void> _startDigitalDetox() async {
    setState(() {
      _isBreakTime = true;
    });

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Digital Detox Started'),
        content: const Text(
          'Time for a break! Put your device aside and engage in a mindful activity.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _endDigitalDetox();
            },
            child: const Text('End Break'),
          ),
        ],
      ),
    );
  }

  void _endDigitalDetox() {
    setState(() {
      _isBreakTime = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Screen Time'),
        backgroundColor: Theme.of(context).primaryColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadScreenTimeData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!_hasPermissions) _buildPermissionWarning(),
                  if (!_hasPermissions) const SizedBox(height: 16),
                  _buildTodayOverview(),
                  const SizedBox(height: 24),
                  _buildHealthAssessment(),
                  const SizedBox(height: 24),
                  _buildDigitalDetoxCard(),
                  const SizedBox(height: 24),
                  _buildWeeklyChart(),
                  const SizedBox(height: 24),
                  _buildAppUsageList(),
                  const SizedBox(height: 24),
                  _buildScreenTimeGoals(),
                ],
              ),
            ),
    );
  }

  Widget _buildPermissionWarning() {
    return Card(
      color: Colors.orange[50],
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            const Icon(Icons.warning, color: Colors.orange),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Limited Data Available',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const Text(
                    'Grant usage access permissions for accurate screen time tracking.',
                    style: TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () async {
                await ScreenTimeService.instance.requestUsageStatsPermission();
                await _checkPermissionsAndLoadData();
              },
              child: const Text('Grant'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTodayOverview() {
    final totalScreenTime = _todayScreenTime['totalScreenTime'] ?? 0;
    final totalUnlocks = _todayScreenTime['totalUnlocks'] ?? 0;
    final hasRealData = _todayScreenTime['hasRealData'] ?? false;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Today\'s Usage',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                if (!hasRealData)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.orange[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Mock Data',
                      style: TextStyle(fontSize: 10, color: Colors.orange),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Total Time',
                    ScreenTimeService.instance.formatScreenTime(totalScreenTime),
                    Icons.access_time,
                    Colors.blue,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStatCard(
                    'Unlocks',
                    totalUnlocks.toString(),
                    Icons.touch_app,
                    Colors.orange,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildScreenTimeProgress(totalScreenTime),
          ],
        ),
      ),
    );
  }

  Widget _buildScreenTimeProgress(int totalScreenTime) {
    final healthStandards = HealthStandards.screenTime;
    final hours = totalScreenTime / (1000 * 60 * 60);
    
    Color progressColor;
    String message;
    
    if (hours <= (healthStandards['excellent'] ?? 2.0)) {
      progressColor = Colors.green;
      message = 'Excellent screen time management!';
    } else if (hours <= (healthStandards['good'] ?? 4.0)) {
      progressColor = Colors.lightGreen;
      message = 'Good screen time balance';
    } else if (hours <= (healthStandards['moderate'] ?? 6.0)) {
      progressColor = Colors.orange;
      message = 'Consider reducing screen time';
    } else {
      progressColor = Colors.red;
      message = 'High screen time - take breaks!';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LinearProgressIndicator(
          value: (hours / 8).clamp(0.0, 1.0), // Max 8 hours for progress bar
          backgroundColor: Colors.grey[300],
          valueColor: AlwaysStoppedAnimation<Color>(progressColor),
        ),
        const SizedBox(height: 8),
        Text(
          message,
          style: TextStyle(fontSize: 12, color: progressColor, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildHealthAssessment() {
    final totalScreenTime = _todayScreenTime['totalScreenTime'] ?? 0;
    final assessment = ScreenTimeService.instance.getScreenTimeAssessment(totalScreenTime);

    return Card(
      color: (assessment['color'] as Color).withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.assessment,
                  color: assessment['color'],
                ),
                const SizedBox(width: 8),
                Text(
                  'Health Assessment: ${assessment['status']}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: assessment['color'],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(assessment['message']),
            const SizedBox(height: 8),
            Text(
              'Recommendation: ${assessment['recommendation']}',
              style: const TextStyle(fontStyle: FontStyle.italic),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildDigitalDetoxCard() {
    return Card(
      color: _isBreakTime ? Colors.green[50] : null,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Icon(
              _isBreakTime ? Icons.nature : Icons.phone_android,
              size: 48,
              color: _isBreakTime ? Colors.green : Colors.blue,
            ),
            const SizedBox(height: 16),
            Text(
              _isBreakTime ? 'On Digital Detox Break' : 'Time for a Break?',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              _isBreakTime
                  ? 'Great job taking a break! Continue with your mindful activity.'
                  : 'Taking regular breaks from screens is important for your wellbeing.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            if (!_isBreakTime)
              ElevatedButton(
                onPressed: _startDigitalDetox,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Start Digital Detox'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyChart() {
    if (_weeklyScreenTime.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              const Text(
                'Weekly Screen Time',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Text('Loading weekly data...'),
            ],
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Weekly Screen Time',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: 8,
                  barTouchData: BarTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                          return Text(days[value.toInt() % 7]);
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          return Text('${value.toInt()}h');
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: _getWeeklyChartData(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<BarChartGroupData> _getWeeklyChartData() {
    return _weeklyScreenTime.asMap().entries.map((entry) {
      final index = entry.key;
      final data = entry.value;
      final totalScreenTime = data['totalScreenTime'] ?? 0;
      final hours = totalScreenTime / (1000 * 60 * 60);
      
      // Color based on health standards
      Color barColor;
      final healthStandards = HealthStandards.screenTime;
      if (hours <= healthStandards['excellent']) {
        barColor = Colors.green;
      } else if (hours <= healthStandards['good']) {
        barColor = Colors.lightGreen;
      } else if (hours <= healthStandards['moderate']) {
        barColor = Colors.orange;
      } else {
        barColor = Colors.red;
      }

      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: hours,
            color: barColor,
            width: 20,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      );
    }).toList();
  }

  Widget _buildAppUsageList() {
    final mostUsedApps = _todayScreenTime['mostUsedApps'] ?? [];
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Most Used Apps',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (mostUsedApps.isEmpty)
              const Text('No app usage data available')
            else
              ...mostUsedApps.take(5).map((app) => _buildAppUsageItem(app)),
          ],
        ),
      ),
    );
  }

  Widget _buildAppUsageItem(Map<String, dynamic> app) {
    final timeInForeground = app['timeInForeground'] ?? 0;
    final appName = app['name'] ?? 'Unknown App';
    final packageName = app['packageName'] ?? '';
    
    final totalScreenTime = _todayScreenTime['totalScreenTime'] ?? 1;
    final percentage = ((timeInForeground / totalScreenTime) * 100).round();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _getAppColor(packageName),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(_getAppIcon(packageName), color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  appName,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  _getAppCategory(packageName),
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                ScreenTimeService.instance.formatScreenTime(timeInForeground),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                '$percentage%',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getAppColor(String packageName) {
    final hash = packageName.hashCode;
    final colors = [Colors.blue, Colors.green, Colors.orange, Colors.purple, Colors.teal, Colors.red];
    return colors[hash.abs() % colors.length];
  }

  IconData _getAppIcon(String packageName) {
    if (packageName.contains('social') || packageName.contains('facebook') || packageName.contains('instagram')) {
      return Icons.people;
    } else if (packageName.contains('game')) {
      return Icons.games;
    } else if (packageName.contains('news')) {
      return Icons.article;
    } else if (packageName.contains('entertainment') || packageName.contains('youtube') || packageName.contains('netflix')) {
      return Icons.play_circle;
    } else {
      return Icons.apps;
    }
  }

  String _getAppCategory(String packageName) {
    if (packageName.contains('social')) {
      return 'Social Networking';
    } else if (packageName.contains('game')) {
      return 'Games';
    } else if (packageName.contains('news')) {
      return 'News';
    } else if (packageName.contains('entertainment')) {
      return 'Entertainment';
    } else {
      return 'Other';
    }
  }

  Widget _buildScreenTimeGoals() {
    final healthStandards = HealthStandards.screenTime;
    final totalScreenTime = _todayScreenTime['totalScreenTime'] ?? 0;
    final hours = totalScreenTime / (1000 * 60 * 60);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Health-Based Goals',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildGoalItem(
              'Excellent (< ${healthStandards['excellent']}h)',
              '${healthStandards['excellent']} hours',
              (hours / healthStandards['excellent']).clamp(0.0, 1.0),
              Colors.green,
            ),
            const SizedBox(height: 12),
            _buildGoalItem(
              'Good (< ${healthStandards['good']}h)',
              '${healthStandards['good']} hours',
              (hours / healthStandards['good']).clamp(0.0, 1.0),
              Colors.lightGreen,
            ),
            const SizedBox(height: 12),
            _buildGoalItem(
              'Moderate (< ${healthStandards['moderate']}h)',
              '${healthStandards['moderate']} hours',
              (hours / healthStandards['moderate']).clamp(0.0, 1.0),
              Colors.orange,
            ),
            const SizedBox(height: 16),
            Text(
              'Current usage: ${hours.toStringAsFixed(1)} hours',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGoalItem(String title, String target, double progress, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(target, style: const TextStyle(color: Colors.grey)),
          ],
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: progress,
          backgroundColor: Colors.grey[300],
          valueColor: AlwaysStoppedAnimation<Color>(color),
        ),
      ],
    );
  }
}