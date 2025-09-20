import 'package:flutter/material.dart';
import 'package:carelink_app/models/models.dart';
import 'package:carelink_app/services/database_service.dart';
import 'package:carelink_app/config/health_standards.dart';

class AssessmentScreen extends StatefulWidget {
  const AssessmentScreen({super.key});

  @override
  State<AssessmentScreen> createState() => _AssessmentScreenState();
}

class _AssessmentScreenState extends State<AssessmentScreen> {
  List<Assessment> _assessments = [];

  final List<Map<String, dynamic>> _assessmentTypes = [
    {
      'type': 'stress',
      'title': 'Stress Assessment',
      'description': 'Evaluate your current stress levels',
      'icon': Icons.warning,
      'color': Colors.red,
    },
    {
      'type': 'mood',
      'title': 'Mood Assessment',
      'description': 'Check your overall mood patterns',
      'icon': Icons.mood,
      'color': Colors.orange,
    },
    {
      'type': 'sleep',
      'title': 'Sleep Quality',
      'description': 'Assess your sleep patterns and quality',
      'icon': Icons.bedtime,
      'color': Colors.indigo,
    },
    {
      'type': 'anxiety',
      'title': 'Anxiety Check',
      'description': 'Monitor your anxiety levels',
      'icon': Icons.psychology,
      'color': Colors.purple,
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadAssessments();
  }

  Future<void> _loadAssessments() async {
    final assessments = await DatabaseService.instance.getAssessments();
    setState(() {
      _assessments = assessments;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Self-Assessment'),
        backgroundColor: Theme.of(context).primaryColor,
      ),
      body: Column(
        children: [
          _buildAssessmentTypes(),
          if (_assessments.isNotEmpty) ...[
            const Divider(),
            Expanded(child: _buildAssessmentHistory()),
          ],
        ],
      ),
    );
  }

  Widget _buildAssessmentTypes() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Take an Assessment',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: _assessmentTypes.length,
            itemBuilder: (context, index) {
              final assessment = _assessmentTypes[index];
              return GestureDetector(
                onTap: () => _startAssessment(assessment),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          assessment['icon'],
                          size: 40,
                          color: assessment['color'],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          assessment['title'],
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          assessment['description'],
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAssessmentHistory() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Assessment History',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: _assessments.length,
              itemBuilder: (context, index) {
                final assessment = _assessments[index];
                final assessmentType = _assessmentTypes.firstWhere(
                  (type) => type['type'] == assessment.type,
                );

                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: assessmentType['color'],
                      child: Icon(
                        assessmentType['icon'],
                        color: Colors.white,
                      ),
                    ),
                    title: Text(assessmentType['title']),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Score: ${assessment.totalScore}/40'),
                        Text(
                          assessment.recommendation,
                          style: const TextStyle(fontStyle: FontStyle.italic),
                        ),
                      ],
                    ),
                    trailing: Text(
                      '${assessment.timestamp.day}/${assessment.timestamp.month}',
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _startAssessment(Map<String, dynamic> assessmentType) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AssessmentQuizScreen(
          assessmentType: assessmentType,
          onComplete: (assessment) {
            DatabaseService.instance.insertAssessment(assessment);
            _loadAssessments();
          },
        ),
      ),
    );
  }
}

class AssessmentQuizScreen extends StatefulWidget {
  final Map<String, dynamic> assessmentType;
  final Function(Assessment) onComplete;

  const AssessmentQuizScreen({
    super.key,
    required this.assessmentType,
    required this.onComplete,
  });

  @override
  State<AssessmentQuizScreen> createState() => _AssessmentQuizScreenState();
}

class _AssessmentQuizScreenState extends State<AssessmentQuizScreen> {
  int _currentQuestion = 0;
  Map<String, int> _answers = {};
  late List<Map<String, dynamic>> _questions;

  @override
  void initState() {
    super.initState();
    _questions = _getQuestionsForType(widget.assessmentType['type']);
  }

  List<Map<String, dynamic>> _getQuestionsForType(String type) {
    switch (type) {
      case 'stress':
        return [
          {
            'question': 'How often have you felt stressed in the past week?',
            'options': ['Never', 'Rarely', 'Sometimes', 'Often', 'Always']
          },
          {
            'question': 'How well are you able to manage your stress?',
            'options': ['Very well', 'Well', 'Okay', 'Poorly', 'Very poorly']
          },
          {
            'question': 'How often do you feel overwhelmed?',
            'options': ['Never', 'Rarely', 'Sometimes', 'Often', 'Always']
          },
          {
            'question': 'How much does stress interfere with your daily activities?',
            'options': ['Not at all', 'A little', 'Moderately', 'Quite a bit', 'Extremely']
          },
        ];
      case 'mood':
        return [
          {
            'question': 'How would you rate your overall mood this week?',
            'options': ['Excellent', 'Good', 'Fair', 'Poor', 'Very poor']
          },
          {
            'question': 'How often do you feel sad or depressed?',
            'options': ['Never', 'Rarely', 'Sometimes', 'Often', 'Always']
          },
          {
            'question': 'How often do you feel happy or content?',
            'options': ['Always', 'Often', 'Sometimes', 'Rarely', 'Never']
          },
          {
            'question': 'How stable have your moods been lately?',
            'options': ['Very stable', 'Stable', 'Somewhat stable', 'Unstable', 'Very unstable']
          },
        ];
      case 'sleep':
        return [
          {
            'question': 'How would you rate your sleep quality?',
            'options': ['Excellent', 'Good', 'Fair', 'Poor', 'Very poor']
          },
          {
            'question': 'How often do you have trouble falling asleep?',
            'options': ['Never', 'Rarely', 'Sometimes', 'Often', 'Always']
          },
          {
            'question': 'How rested do you feel when you wake up?',
            'options': ['Very rested', 'Rested', 'Somewhat rested', 'Tired', 'Very tired']
          },
          {
            'question': 'How often does poor sleep affect your daily activities?',
            'options': ['Never', 'Rarely', 'Sometimes', 'Often', 'Always']
          },
        ];
      case 'anxiety':
        return [
          {
            'question': 'How often do you feel anxious or worried?',
            'options': ['Never', 'Rarely', 'Sometimes', 'Often', 'Always']
          },
          {
            'question': 'How much do you worry about things that might happen?',
            'options': ['Not at all', 'A little', 'Moderately', 'Quite a bit', 'Extremely']
          },
          {
            'question': 'How often do you have physical symptoms of anxiety?',
            'options': ['Never', 'Rarely', 'Sometimes', 'Often', 'Always']
          },
          {
            'question': 'How much does anxiety interfere with your life?',
            'options': ['Not at all', 'A little', 'Moderately', 'Quite a bit', 'Extremely']
          },
        ];
      default:
        return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    final question = _questions[_currentQuestion];
    final progress = (_currentQuestion + 1) / _questions.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.assessmentType['title']),
        backgroundColor: widget.assessmentType['color'],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey.shade300,
              valueColor: AlwaysStoppedAnimation<Color>(widget.assessmentType['color']),
            ),
            const SizedBox(height: 24),
            Text(
              'Question ${_currentQuestion + 1} of ${_questions.length}',
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            Text(
              question['question'],
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            Expanded(
              child: ListView.builder(
                itemCount: question['options'].length,
                itemBuilder: (context, index) {
                  final option = question['options'][index];
                  return Card(
                    child: ListTile(
                      title: Text(option),
                      onTap: () => _selectAnswer(index),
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

  void _selectAnswer(int answerIndex) {
    setState(() {
      _answers['question_$_currentQuestion'] = answerIndex;
    });

    if (_currentQuestion < _questions.length - 1) {
      setState(() {
        _currentQuestion++;
      });
    } else {
      _completeAssessment();
    }
  }

  void _completeAssessment() {
    final totalScore = _answers.values.fold(0, (sum, score) => sum + score);
    final maxScore = _questions.length * 4; // 4 is max score per question
    
    // Get assessment type for proper scoring
    String assessmentType = widget.assessmentType['type'];
    String assessment;
    List<String> recommendations;
    Color resultColor;

    // Use health standards for proper assessment
    switch (assessmentType.toLowerCase()) {
      case 'stress':
        // Convert to 0-21 DASS-21 scale
        int stressScore = ((totalScore / maxScore) * 21).round();
        if (stressScore <= HealthStandards.stressDASS21['normal_max']!) {
          assessment = 'Normal Stress Level';
          recommendations = ['Continue your current stress management strategies', 'Regular exercise and mindfulness can help maintain low stress'];
        } else if (stressScore <= HealthStandards.stressDASS21['mild_max']!) {
          assessment = 'Mild Stress';
          recommendations = ['Try daily breathing exercises', 'Consider time management techniques', 'Ensure adequate sleep and relaxation'];
        } else if (stressScore <= HealthStandards.stressDASS21['moderate_max']!) {
          assessment = 'Moderate Stress';
          recommendations = ['Practice daily stress-reduction exercises', 'Consider talking to someone about your stressors', 'Regular physical activity can help'];
        } else {
          assessment = 'Severe Stress';
          recommendations = ['Consider professional support', 'Practice immediate stress-relief techniques', 'Prioritize self-care and rest'];
        }
        break;

      case 'anxiety':
        // Convert to GAD-7 scale (0-21)
        int anxietyScore = ((totalScore / maxScore) * 21).round();
        if (anxietyScore <= HealthStandards.anxiety['minimal_max']!) {
          assessment = 'Minimal Anxiety';
          recommendations = ['You\'re managing anxiety well', 'Continue healthy lifestyle habits', 'Practice mindfulness to maintain calm'];
        } else if (anxietyScore <= HealthStandards.anxiety['mild_max']!) {
          assessment = 'Mild Anxiety';
          recommendations = ['Try relaxation techniques', 'Regular exercise can reduce anxiety', 'Consider guided meditation exercises'];
        } else {
          assessment = 'Moderate to Severe Anxiety';
          recommendations = ['Consider professional support', 'Practice grounding techniques', 'Avoid caffeine and alcohol', 'Talk to a healthcare provider'];
        }
        break;

      case 'mood':
        // Convert to 0-10 mood scale
        int moodScore = ((totalScore / maxScore) * 10).round();
        assessment = HealthStandards.getMoodAssessment(moodScore, extendedScale: true);
        if (moodScore >= HealthStandards.moodExtended['stable_positive_min']!) {
          recommendations = ['Great job maintaining positive mood!', 'Continue your current wellness practices', 'Share your strategies with others'];
        } else if (moodScore <= HealthStandards.moodExtended['low_mood_max']!) {
          recommendations = ['Consider daily mood tracking', 'Try gentle exercise or walks', 'Connect with friends and family', 'Consider professional support if this persists'];
        } else {
          recommendations = ['Focus on small daily improvements', 'Try guided exercises for mood boost', 'Maintain regular sleep schedule'];
        }
        break;

      case 'sleep':
        // Assess sleep quality
        double percentage = (totalScore / maxScore) * 100;
        if (percentage <= 25) {
          assessment = 'Excellent Sleep Quality';
          recommendations = ['Your sleep habits are optimal', 'Maintain your current sleep schedule', 'You\'re getting the recommended 7-9 hours'];
        } else if (percentage <= 50) {
          assessment = 'Good Sleep Quality';
          recommendations = ['Minor improvements possible', 'Try to maintain consistent bedtime', 'Limit screens before bed'];
        } else if (percentage <= 75) {
          assessment = 'Poor Sleep Quality';
          recommendations = ['Establish a consistent sleep schedule', 'Create a relaxing bedtime routine', 'Limit caffeine after 2 PM'];
        } else {
          assessment = 'Very Poor Sleep Quality';
          recommendations = ['Consider sleep hygiene improvements', 'Try the sleep preparation exercises', 'Consult healthcare provider if issues persist'];
        }
        break;

      default:
        // Generic assessment
        double percentage = (totalScore / maxScore) * 100;
        if (percentage <= 25) {
          assessment = 'Excellent';
          recommendations = ['You\'re doing very well!', 'Continue your current practices'];
        } else if (percentage <= 50) {
          assessment = 'Good';
          recommendations = ['You\'re on the right track', 'Small improvements can help'];
        } else if (percentage <= 75) {
          assessment = 'Needs Improvement';
          recommendations = ['Consider lifestyle changes', 'Try our guided exercises'];
        } else {
          assessment = 'Concerning';
          recommendations = ['Consider professional support', 'Focus on self-care'];
        }
    }

    resultColor = HealthStandards.getAssessmentColor(assessment);

    final assessmentResult = Assessment(
      type: widget.assessmentType['type'],
      scores: _answers,
      totalScore: totalScore,
      recommendation: recommendations.join('\n• '),
      timestamp: DateTime.now(),
    );

    widget.onComplete(assessmentResult);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Assessment Complete'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              widget.assessmentType['icon'],
              size: 48,
              color: resultColor,
            ),
            const SizedBox(height: 16),
            Text(
              assessment,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: resultColor,
              ),
            ),
            const SizedBox(height: 8),
            Text('Score: $totalScore/$maxScore'),
            const SizedBox(height: 16),
            const Text(
              'Recommendations:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ...recommendations.map((rec) => Padding(
              padding: const EdgeInsets.only(bottom: 4.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('• '),
                  Expanded(child: Text(rec)),
                ],
              ),
            )).toList(),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }
}