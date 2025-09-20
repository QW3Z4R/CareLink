import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:carelink_app/models/models.dart';
import 'package:carelink_app/services/database_service.dart';
import 'package:carelink_app/config/health_standards.dart';
import 'package:intl/intl.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  String _selectedPeriod = 'Week';
  List<String> _periods = ['Week', 'Month', '3 Months', 'Year'];
  List<MoodEntry> _moodEntries = [];
  List<Habit> _habits = [];
  List<ScreenTimeLog> _screenTimeLogs = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final moods = await DatabaseService.instance.getMoodEntries();
    final habits = await DatabaseService.instance.getHabits();
    final screenTime = await DatabaseService.instance.getScreenTimeLogs();
    
    setState(() {
      _moodEntries = moods;
      _habits = habits;
      _screenTimeLogs = screenTime;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics'),
        backgroundColor: Theme.of(context).primaryColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPeriodSelector(),
            const SizedBox(height: 24),
            _buildOverviewCards(),
            const SizedBox(height: 24),
            _buildMoodTrends(),
            const SizedBox(height: 24),
            _buildHabitProgress(),
            const SizedBox(height: 24),
            _buildScreenTimeAnalytics(),
            const SizedBox(height: 24),
            _buildWellbeingScore(),
            const SizedBox(height: 24),
            _buildInsights(),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodSelector() {
    return Row(
      children: [
        const Text(
          'Time Period: ',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        DropdownButton<String>(
          value: _selectedPeriod,
          onChanged: (value) {
            setState(() {
              _selectedPeriod = value!;
            });
          },
          items: _periods.map((period) {
            return DropdownMenuItem(
              value: period,
              child: Text(period),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildOverviewCards() {
    // Calculate average mood from recent entries
    double avgMood = _moodEntries.isNotEmpty 
        ? _moodEntries.map((e) => e.rating).reduce((a, b) => a + b) / _moodEntries.length
        : 0.0;
    
    // Calculate habit completion rate
    double habitCompletion = _habits.isNotEmpty
        ? (_habits.where((h) => h.isCompleted).length / _habits.length) * 100
        : 0.0;

    String moodAssessment = HealthStandards.getMoodAssessment(avgMood.round(), extendedScale: true);
    Color moodColor = HealthStandards.getAssessmentColor(moodAssessment);

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Avg Mood',
            '${avgMood.toStringAsFixed(1)}',
            Icons.sentiment_satisfied,
            moodColor,
            '/10 - $moodAssessment',
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            'Habits',
            '${habitCompletion.round()}%',
            Icons.check_circle,
            habitCompletion >= 80 ? Colors.green : habitCompletion >= 60 ? Colors.orange : Colors.red,
            'completion rate',
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color, String subtitle) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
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
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMoodTrends() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Mood Trends',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: false),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                          return Text(days[value.toInt() % 7]);
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          return Text(value.toInt().toString());
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  minX: 0,
                  maxX: 6,
                  minY: 1,
                  maxY: 10,
                  lineBarsData: [
                    LineChartBarData(
                      spots: _getMoodDataPoints(),
                      isCurved: true,
                      color: Colors.blue,
                      barWidth: 3,
                      dotData: const FlDotData(show: true),
                      belowBarData: BarAreaData(
                        show: true,
                        color: Colors.blue.withOpacity(0.1),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<FlSpot> _getMoodDataPoints() {
    // Generate mock mood data points
    return [
      const FlSpot(0, 6.5),
      const FlSpot(1, 7.2),
      const FlSpot(2, 6.8),
      const FlSpot(3, 8.1),
      const FlSpot(4, 7.5),
      const FlSpot(5, 8.3),
      const FlSpot(6, 7.9),
    ];
  }

  Widget _buildHabitProgress() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Habit Progress',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  centerSpaceRadius: 40,
                  sections: _getHabitSections(),
                ),
              ),
            ),
            const SizedBox(height: 16),
            _buildHabitLegend(),
          ],
        ),
      ),
    );
  }

  List<PieChartSectionData> _getHabitSections() {
    return [
      PieChartSectionData(
        color: Colors.green,
        value: 85,
        title: '85%',
        radius: 60,
        titleStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      PieChartSectionData(
        color: Colors.orange,
        value: 10,
        title: '10%',
        radius: 50,
        titleStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      PieChartSectionData(
        color: Colors.red,
        value: 5,
        title: '5%',
        radius: 40,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    ];
  }

  Widget _buildHabitLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildLegendItem('Completed', Colors.green),
        _buildLegendItem('Partial', Colors.orange),
        _buildLegendItem('Missed', Colors.red),
      ],
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          color: color,
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _buildScreenTimeAnalytics() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Screen Time Analytics',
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
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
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
                  barGroups: _getScreenTimeData(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<BarChartGroupData> _getScreenTimeData() {
    return List.generate(7, (index) {
      final hours = [4.2, 3.8, 5.1, 2.9, 6.2, 1.5, 1.2][index];
      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: hours,
            color: hours > 4 ? Colors.red : Colors.green,
            width: 20,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      );
    });
  }

  Widget _buildWellbeingScore() {
    const score = 78;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Overall Wellbeing Score',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 120,
                    height: 120,
                    child: CircularProgressIndicator(
                      value: score / 100,
                      strokeWidth: 12,
                      backgroundColor: Colors.grey[300],
                      valueColor: AlwaysStoppedAnimation<Color>(
                        score >= 70 ? Colors.green : score >= 50 ? Colors.orange : Colors.red,
                      ),
                    ),
                  ),
                  Column(
                    children: [
                      Text(
                        '$score',
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Text(
                        '/100',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _getScoreDescription(score),
              style: const TextStyle(fontSize: 14, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  String _getScoreDescription(int score) {
    if (score >= 80) return 'Excellent! You\'re maintaining great mental wellness habits.';
    if (score >= 60) return 'Good progress! Keep building those healthy habits.';
    if (score >= 40) return 'Making progress. Consider focusing on consistency.';
    return 'Let\'s work together to improve your wellbeing journey.';
  }

  Widget _buildInsights() {
    List<Widget> insights = [];
    
    // Mood analysis
    if (_moodEntries.isNotEmpty) {
      double avgMood = _moodEntries.map((e) => e.rating).reduce((a, b) => a + b) / _moodEntries.length;
      String moodAssessment = HealthStandards.getMoodAssessment(avgMood.round(), extendedScale: true);
      Color moodColor = HealthStandards.getAssessmentColor(moodAssessment);
      
      if (avgMood >= 7) {
        insights.add(_buildInsightItem(
          Icons.trending_up,
          'Mood Analysis',
          'Your average mood is ${avgMood.toStringAsFixed(1)}/10 - $moodAssessment! Keep up the great work.',
          moodColor,
        ));
      } else if (avgMood <= 4) {
        insights.add(_buildInsightItem(
          Icons.psychology,
          'Mood Support',
          'Your mood has been low recently. Consider trying guided exercises or speaking with someone.',
          moodColor,
        ));
      }
    }

    // Screen time analysis (mock data for now)
    double avgScreenTime = 4.2; // This would come from actual screen time logs
    String screenAssessment = HealthStandards.getScreenTimeAssessment(avgScreenTime);
    Color screenColor = HealthStandards.getAssessmentColor(screenAssessment);
    
    if (avgScreenTime > HealthStandards.screenTime['problematic_threshold']!) {
      insights.add(_buildInsightItem(
        Icons.schedule,
        'Screen Time Alert',
        'Your daily screen time (${avgScreenTime.toStringAsFixed(1)}h) is in the ${screenAssessment.toLowerCase()} range. Try digital detox features.',
        screenColor,
      ));
    }

    // Habit consistency analysis
    if (_habits.isNotEmpty) {
      int completedHabits = _habits.where((h) => h.isCompleted).length;
      double completionRate = (completedHabits / _habits.length) * 100;
      
      if (completionRate >= 80) {
        insights.add(_buildInsightItem(
          Icons.self_improvement,
          'Habit Excellence',
          'Amazing! You\'re maintaining ${completionRate.round()}% habit completion. You\'re building strong wellness routines.',
          Colors.green,
        ));
      } else if (completionRate < 50) {
        insights.add(_buildInsightItem(
          Icons.trending_down,
          'Habit Focus Needed',
          'Your habit completion is ${completionRate.round()}%. Try starting with just 1-2 key habits.',
          Colors.orange,
        ));
      }
    }

    // Sleep recommendations (based on health standards)
    insights.add(_buildInsightItem(
      Icons.bedtime,
      'Sleep Optimization',
      'Aim for ${HealthStandards.sleep['adults_min']!.round()}-${HealthStandards.sleep['adults_max']!.round()} hours nightly. Good sleep improves mood and reduces stress.',
      Colors.purple,
    ));

    // Default insights if no specific patterns found
    if (insights.isEmpty) {
      insights.addAll([
        _buildInsightItem(
          Icons.analytics,
          'Keep Tracking',
          'Continue logging your daily activities to get personalized insights and recommendations.',
          Colors.blue,
        ),
        _buildInsightItem(
          Icons.health_and_safety,
          'Wellness Tips',
          'Regular exercise (30 min/day), proper hydration (2-3L/day), and mindfulness (10+ min/day) boost wellbeing.',
          Colors.teal,
        ),
      ]);
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Insights & Recommendations',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...insights.map((insight) => Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: insight,
            )).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildInsightItem(IconData icon, String title, String description, Color color) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
        ),
      ],
    );
  }
}