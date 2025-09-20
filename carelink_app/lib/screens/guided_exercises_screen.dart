import 'package:flutter/material.dart';
import 'package:carelink_app/models/models.dart';
import 'package:carelink_app/services/database_service.dart';

class GuidedExercisesScreen extends StatefulWidget {
  const GuidedExercisesScreen({super.key});

  @override
  State<GuidedExercisesScreen> createState() => _GuidedExercisesScreenState();
}

class _GuidedExercisesScreenState extends State<GuidedExercisesScreen> {
  String _selectedCategory = 'All';
  List<String> _categories = ['All', 'Meditation', 'Breathing', 'Mindfulness', 'Sleep', 'Stress Relief'];
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Guided Exercises'),
        backgroundColor: Theme.of(context).primaryColor,
      ),
      body: Column(
        children: [
          _buildCategoryFilter(),
          Expanded(child: _buildExercisesList()),
        ],
      ),
    );
  }

  Widget _buildCategoryFilter() {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = category == _selectedCategory;
          
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: FilterChip(
              label: Text(category),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  _selectedCategory = category;
                });
              },
              backgroundColor: Colors.grey[200],
              selectedColor: Theme.of(context).primaryColor.withOpacity(0.2),
              checkmarkColor: Theme.of(context).primaryColor,
            ),
          );
        },
      ),
    );
  }

  Widget _buildExercisesList() {
    final exercises = _getFilteredExercises();
    
    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: exercises.length,
      itemBuilder: (context, index) {
        final exercise = exercises[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 16.0),
          child: InkWell(
            onTap: () => _startExercise(exercise),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: exercise['color'],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      exercise['icon'],
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          exercise['title'],
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          exercise['description'],
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.access_time,
                              size: 16,
                              color: Colors.grey[600],
                            ),
                            const SizedBox(width: 4),
                            Text(
                              exercise['duration'],
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                            const SizedBox(width: 16),
                            Icon(
                              Icons.star,
                              size: 16,
                              color: Colors.amber,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              exercise['rating'],
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.play_circle_fill,
                    color: Theme.of(context).primaryColor,
                    size: 32,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  List<Map<String, dynamic>> _getFilteredExercises() {
    final allExercises = [
      {
        'title': 'Morning Meditation',
        'description': 'Start your day with calm and clarity',
        'duration': '10 min',
        'category': 'Meditation',
        'rating': '4.8',
        'icon': Icons.self_improvement,
        'color': Colors.purple,
        'steps': [
          'Find a comfortable seated position',
          'Close your eyes and take three deep breaths',
          'Focus on your breath flowing in and out',
          'When thoughts arise, gently return to your breath',
          'Continue for 10 minutes',
        ],
      },
      {
        'title': '4-7-8 Breathing',
        'description': 'Quick stress relief through controlled breathing',
        'duration': '5 min',
        'category': 'Breathing',
        'rating': '4.9',
        'icon': Icons.air,
        'color': Colors.blue,
        'steps': [
          'Sit comfortably with your back straight',
          'Exhale completely through your mouth',
          'Inhale through your nose for 4 counts',
          'Hold your breath for 7 counts',
          'Exhale through your mouth for 8 counts',
          'Repeat cycle 4 times',
        ],
      },
      {
        'title': 'Body Scan',
        'description': 'Release tension and increase awareness',
        'duration': '15 min',
        'category': 'Mindfulness',
        'rating': '4.7',
        'icon': Icons.accessibility_new,
        'color': Colors.green,
        'steps': [
          'Lie down in a comfortable position',
          'Close your eyes and take deep breaths',
          'Start by focusing on your toes',
          'Slowly move attention up through your body',
          'Notice any tension and consciously relax',
          'End at the top of your head',
        ],
      },
      {
        'title': 'Sleep Preparation',
        'description': 'Wind down for better sleep quality',
        'duration': '20 min',
        'category': 'Sleep',
        'rating': '4.6',
        'icon': Icons.bedtime,
        'color': Colors.indigo,
        'steps': [
          'Dim the lights in your room',
          'Lie down comfortably in bed',
          'Take slow, deep breaths',
          'Visualize a peaceful scene',
          'Progressive muscle relaxation',
          'Allow yourself to drift off naturally',
        ],
      },
      {
        'title': 'Quick Stress Relief',
        'description': 'Immediate calm in stressful moments',
        'duration': '3 min',
        'category': 'Stress Relief',
        'rating': '4.8',
        'icon': Icons.spa,
        'color': Colors.orange,
        'steps': [
          'Stop what you\'re doing',
          'Take 5 deep breaths',
          'Notice 5 things you can see',
          'Notice 4 things you can touch',
          'Notice 3 things you can hear',
          'Take 2 more deep breaths',
        ],
      },
      {
        'title': 'Loving Kindness',
        'description': 'Cultivate compassion and positive emotions',
        'duration': '12 min',
        'category': 'Meditation',
        'rating': '4.5',
        'icon': Icons.favorite,
        'color': Colors.pink,
        'steps': [
          'Sit quietly and close your eyes',
          'Bring yourself to mind',
          'Send loving wishes: "May I be happy"',
          'Think of a loved one, send them wishes',
          'Think of a neutral person, send wishes',
          'Think of someone difficult, send wishes',
          'Extend wishes to all beings',
        ],
      },
    ];

    if (_selectedCategory == 'All') {
      return allExercises;
    }
    
    return allExercises.where((exercise) => 
      exercise['category'] == _selectedCategory
    ).toList();
  }

  void _startExercise(Map<String, dynamic> exercise) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ExercisePlayerScreen(exercise: exercise),
      ),
    );
  }
}

class ExercisePlayerScreen extends StatefulWidget {
  final Map<String, dynamic> exercise;

  const ExercisePlayerScreen({super.key, required this.exercise});

  @override
  State<ExercisePlayerScreen> createState() => _ExercisePlayerScreenState();
}

class _ExercisePlayerScreenState extends State<ExercisePlayerScreen>
    with TickerProviderStateMixin {
  late AnimationController _progressController;
  late AnimationController _breathingController;
  bool _isPlaying = false;
  int _currentStep = 0;
  int _totalSeconds = 0;
  int _elapsedSeconds = 0;

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      duration: Duration(minutes: int.parse(widget.exercise['duration'].split(' ')[0])),
      vsync: this,
    );
    _breathingController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    );
    _totalSeconds = int.parse(widget.exercise['duration'].split(' ')[0]) * 60;
  }

  @override
  void dispose() {
    _progressController.dispose();
    _breathingController.dispose();
    super.dispose();
  }

  void _togglePlayPause() {
    setState(() {
      _isPlaying = !_isPlaying;
    });

    if (_isPlaying) {
      _progressController.forward();
      if (widget.exercise['category'] == 'Breathing') {
        _breathingController.repeat(reverse: true);
      }
    } else {
      _progressController.stop();
      _breathingController.stop();
    }
  }

  void _nextStep() {
    if (_currentStep < widget.exercise['steps'].length - 1) {
      setState(() {
        _currentStep++;
      });
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.exercise['title']),
        backgroundColor: widget.exercise['color'],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            _buildProgressIndicator(),
            const SizedBox(height: 32),
            _buildVisualization(),
            const SizedBox(height: 32),
            _buildStepContent(),
            const Spacer(),
            _buildControls(),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Column(
      children: [
        Text(
          'Step ${_currentStep + 1} of ${widget.exercise['steps'].length}',
          style: const TextStyle(fontSize: 16, color: Colors.grey),
        ),
        const SizedBox(height: 8),
        AnimatedBuilder(
          animation: _progressController,
          builder: (context, child) {
            return LinearProgressIndicator(
              value: _progressController.value,
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(widget.exercise['color']),
            );
          },
        ),
        const SizedBox(height: 8),
        Text(
          '${(_elapsedSeconds ~/ 60).toString().padLeft(2, '0')}:${(_elapsedSeconds % 60).toString().padLeft(2, '0')} / ${widget.exercise['duration']}',
          style: const TextStyle(fontSize: 14, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildVisualization() {
    if (widget.exercise['category'] == 'Breathing') {
      return AnimatedBuilder(
        animation: _breathingController,
        builder: (context, child) {
          return Container(
            width: 150 + (_breathingController.value * 50),
            height: 150 + (_breathingController.value * 50),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: widget.exercise['color'].withOpacity(0.3),
              border: Border.all(
                color: widget.exercise['color'],
                width: 2,
              ),
            ),
            child: Center(
              child: Text(
                _breathingController.status == AnimationStatus.forward
                    ? 'Inhale'
                    : 'Exhale',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: widget.exercise['color'],
                ),
              ),
            ),
          );
        },
      );
    }

    return Container(
      width: 150,
      height: 150,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: widget.exercise['color'].withOpacity(0.2),
      ),
      child: Icon(
        widget.exercise['icon'],
        size: 60,
        color: widget.exercise['color'],
      ),
    );
  }

  Widget _buildStepContent() {
    final steps = widget.exercise['steps'] as List<String>;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Text(
              steps[_currentStep],
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: _currentStep > 0 ? _previousStep : null,
                  child: const Text('Previous'),
                ),
                TextButton(
                  onPressed: _currentStep < steps.length - 1 ? _nextStep : null,
                  child: const Text('Next'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          onPressed: () {
            setState(() {
              _currentStep = 0;
              _elapsedSeconds = 0;
            });
            _progressController.reset();
          },
          icon: const Icon(Icons.restart_alt),
          iconSize: 32,
        ),
        const SizedBox(width: 24),
        GestureDetector(
          onTap: _togglePlayPause,
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: widget.exercise['color'],
            ),
            child: Icon(
              _isPlaying ? Icons.pause : Icons.play_arrow,
              color: Colors.white,
              size: 40,
            ),
          ),
        ),
        const SizedBox(width: 24),
        IconButton(
          onPressed: () {
            // Mark exercise as completed
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Exercise completed! Great job!'),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.of(context).pop();
          },
          icon: const Icon(Icons.check),
          iconSize: 32,
        ),
      ],
    );
  }
}