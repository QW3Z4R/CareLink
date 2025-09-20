import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:carelink_app/services/database_service.dart';
import 'package:carelink_app/models/models.dart';
import 'package:carelink_app/screens/guided_exercises_screen.dart';
import 'package:carelink_app/screens/screen_time_screen.dart';
import 'package:carelink_app/screens/assessment_screen.dart';
import 'package:carelink_app/screens/analytics_screen.dart';
import 'package:carelink_app/screens/permissions_setup_screen.dart';
import 'package:carelink_app/screens/mental_health_resources_screen.dart';
import 'package:carelink_app/screens/secure_community_board_screen.dart';
import 'package:carelink_app/screens/notification_settings_screen.dart';
import 'package:carelink_app/config/health_standards.dart';
import 'package:intl/intl.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  User? _user;
  List<MoodEntry> _recentMoodEntries = [];
  List<Habit> _todayHabits = [];
  List<Assessment> _recentAssessments = [];

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    final user = await DatabaseService.instance.getCurrentUserProfile();
    final moodEntries = await DatabaseService.instance.getMoodEntries(limit: 7);
    final habits = await DatabaseService.instance.getHabitsForDate(DateTime.now());
    final assessments = await DatabaseService.instance.getAssessments();

    setState(() {
      _user = user;
      _recentMoodEntries = moodEntries;
      _todayHabits = habits;
      _recentAssessments = assessments.take(3).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Good ${_getGreeting()}!',
              style: const TextStyle(fontSize: 16),
            ),
            Text(
              _user?.name ?? 'User',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        backgroundColor: Theme.of(context).primaryColor,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NotificationSettingsScreen()),
            ),
            tooltip: 'Notification Settings',
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              switch (value) {
                case 'permissions':
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PermissionsSetupScreen(),
                    ),
                  );
                  break;
                case 'mental_health':
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const MentalHealthResourcesScreen(),
                    ),
                  );
                  break;
                case 'settings':
                  // TODO: Implement settings screen
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'mental_health',
                child: Row(
                  children: [
                    Icon(Icons.support_agent, color: Colors.teal),
                    SizedBox(width: 8),
                    Text('Mental Health Resources'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'permissions',
                child: Row(
                  children: [
                    Icon(Icons.security, color: Colors.orange),
                    SizedBox(width: 8),
                    Text('Permissions Setup'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'settings',
                child: Row(
                  children: [
                    Icon(Icons.settings, color: Colors.grey),
                    SizedBox(width: 8),
                    Text('Settings'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadDashboardData,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildQuickStats(),
              const SizedBox(height: 24),
              _buildTodayHabits(),
              const SizedBox(height: 24),
              _buildMoodOverview(),
              const SizedBox(height: 24),
              _buildQuickActions(),
              const SizedBox(height: 24),
              _buildRecentAssessments(),
            ],
          ),
        ),
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Morning';
    if (hour < 17) return 'Afternoon';
    return 'Evening';
  }

  Widget _buildQuickStats() {
    final habitsCompleted = _todayHabits.where((h) => h.isCompleted).length;
    final totalHabits = _todayHabits.length;
    final latestMood = _recentMoodEntries.isNotEmpty ? _recentMoodEntries.first : null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Today\'s Progress',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Habits',
                    '$habitsCompleted/$totalHabits',
                    Icons.check_circle,
                    Colors.green,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    'Current Mood',
                    latestMood?.mood ?? 'Not set',
                    Icons.mood,
                    Colors.orange,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildTodayHabits() {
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
                  'Today\'s Habits',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: () {
                    // Navigate to habits screen
                  },
                  child: const Text('View All'),
                ),
              ],
            ),
            if (_todayHabits.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16.0),
                child: Text('No habits for today. Create some!'),
              )
            else
              ..._todayHabits.take(3).map((habit) => CheckboxListTile(
                title: Text(habit.name),
                subtitle: Text(habit.description),
                value: habit.isCompleted,
                onChanged: (value) async {
                  await DatabaseService.instance.updateHabitCompletion(
                    habit.id!,
                    value ?? false,
                  );
                  _loadDashboardData();
                },
              )),
          ],
        ),
      ),
    );
  }

  Widget _buildMoodOverview() {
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
                  'Mood Overview',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: () {
                    // Navigate to mood journal
                  },
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_recentMoodEntries.isEmpty)
              const Text('No mood entries yet. Start tracking!')
            else
              SizedBox(
                height: 80,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _recentMoodEntries.length,
                  itemBuilder: (context, index) {
                    final entry = _recentMoodEntries[index];
                    return Container(
                      width: 60,
                      margin: const EdgeInsets.only(right: 8),
                      child: Column(
                        children: [
                          CircleAvatar(
                            backgroundColor: _getMoodColor(entry.mood),
                            child: Text(
                              _getMoodEmoji(entry.mood),
                              style: const TextStyle(fontSize: 20),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            DateFormat('M/d').format(entry.timestamp),
                            style: const TextStyle(fontSize: 10),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Color _getMoodColor(String mood) {
    switch (mood.toLowerCase()) {
      case 'happy':
        return Colors.yellow;
      case 'sad':
        return Colors.blue;
      case 'anxious':
        return Colors.red;
      case 'calm':
        return Colors.green;
      case 'excited':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  String _getMoodEmoji(String mood) {
    switch (mood.toLowerCase()) {
      case 'happy':
        return '😊';
      case 'sad':
        return '😢';
      case 'anxious':
        return '😰';
      case 'calm':
        return '😌';
      case 'excited':
        return '🤩';
      default:
        return '😐';
    }
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Actions',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        // Prominent Get Help card
        _buildGetHelpCard(),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildActionCard(
                'Guided Exercise',
                Icons.self_improvement,
                Colors.purple,
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const GuidedExercisesScreen()),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionCard(
                'Screen Time',
                Icons.phone_android,
                Colors.indigo,
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ScreenTimeScreen()),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildActionCard(
                'Analytics',
                Icons.analytics,
                Colors.teal,
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AnalyticsScreen()),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionCard(
                'Assessment',
                Icons.quiz,
                Colors.deepOrange,
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AssessmentScreen()),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Secure Community Board - Full width card
        _buildSecureCommunityCard(),
      ],
    );
  }

  Widget _buildActionCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSecureCommunityCard() {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const SecureCommunityBoardScreen()),
      ),
      child: Card(
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFF26A69A).withOpacity(0.1),
                const Color(0xFF26A69A).withOpacity(0.05),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF26A69A),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.security,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Secure Community',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF26A69A),
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'End-to-end encrypted chat with AES-256-GCM',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey,
                      ),
                    ),
                    SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.lock, size: 14, color: Colors.green),
                        SizedBox(width: 4),
                        Text(
                          'Your privacy guaranteed',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.green,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                color: Color(0xFF26A69A),
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentAssessments() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Recent Assessments',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (_recentAssessments.isEmpty)
              const Text('No assessments yet. Take your first one!')
            else
              ..._recentAssessments.map((assessment) => ListTile(
                leading: CircleAvatar(
                  backgroundColor: Theme.of(context).primaryColor,
                  child: Text(
                    assessment.totalScore.toString(),
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                title: Text(assessment.type.toUpperCase()),
                subtitle: Text(assessment.recommendation),
                trailing: Text(
                  DateFormat('M/d').format(assessment.timestamp),
                ),
              )),
          ],
        ),
      ),
    );
  }

  Widget _buildGetHelpCard() {
    return Card(
      color: Colors.teal[50],
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const MentalHealthResourcesScreen()),
        ),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.teal,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Icon(
                  Icons.support_agent,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Need Support?',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.teal,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Access local helplines, therapists, and crisis support',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.teal,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.red[100],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            '24/7 Available',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.green[100],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'Location-Based',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                color: Colors.teal,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}