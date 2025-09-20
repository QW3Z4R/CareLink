import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:carelink_app/models/models.dart';
import 'package:carelink_app/services/database_service.dart';
import 'package:carelink_app/services/auth_service.dart';
import 'package:carelink_app/screens/login_screen.dart';
import 'package:carelink_app/screens/home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  final String? userName;
  final String? userEmail;
  
  const OnboardingScreen({
    super.key,
    this.userName,
    this.userEmail,
  });

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  
  int _currentPage = 0;
  List<String> _selectedGoals = [];
  bool _hasUserInfo = false;

  @override
  void initState() {
    super.initState();
    
    // Pre-populate fields if user info is provided
    if (widget.userName != null) {
      _nameController.text = widget.userName!;
    }
    if (widget.userEmail != null) {
      _emailController.text = widget.userEmail!;
    }
    
    // If we have both name and email, skip personal info page
    if (widget.userName != null && widget.userEmail != null) {
      _hasUserInfo = true;
      _currentPage = 1;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _pageController.animateToPage(
          1,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      });
    }
  }

  final List<String> _wellbeingGoals = [
    'Reduce Screen Time',
    'Improve Sleep Quality',
    'Practice Mindfulness',
    'Manage Stress',
    'Exercise Regularly',
    'Stay Hydrated',
    'Build Healthy Habits',
    'Track Mood',
    'Digital Detox',
    'Mental Health Awareness',
  ];

  void _nextPage() {
    int maxPage = _hasUserInfo ? 2 : 2; // Same max page, but different validation
    if (_currentPage < maxPage) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  void _previousPage() {
    int minPage = _hasUserInfo ? 1 : 0; // Don't go back to personal info if we have it
    if (_currentPage > minPage) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _completeOnboarding() async {
    // Validate required fields only if not pre-populated from registration
    if ((widget.userName?.isEmpty ?? true) && _nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your name')),
      );
      return;
    }

    // Email validation: only required if this is not from registration and no email provided
    if (widget.userEmail == null && widget.userName == null && _emailController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your email')),
      );
      return;
    }

    if (_selectedGoals.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one goal')),
      );
      return;
    }

    // Get current authenticated user for better data handling
    final authService = Provider.of<AuthService>(context, listen: false);
    final currentUser = authService.currentUser;
    
    // Use pre-populated data from registration if available, otherwise use form data
    String userName = widget.userName?.isNotEmpty == true ? widget.userName! : _nameController.text.trim();
    String userEmail = widget.userEmail?.isNotEmpty == true ? widget.userEmail! : _emailController.text.trim();
    
    // For mobile users who don't have email, create a placeholder or use auth user email
    if (userEmail.isEmpty && currentUser?.email?.isNotEmpty == true) {
      userEmail = currentUser!.email!;
    } else if (userEmail.isEmpty) {
      userEmail = 'mobile_user_${currentUser?.id ?? DateTime.now().millisecondsSinceEpoch}@carelink.app';
    }

    final user = User(
      authUserId: currentUser?.id,  // Link to authenticated user
      name: userName,
      email: userEmail,
      wellbeingGoals: _selectedGoals,
      createdAt: DateTime.now(),
    );

    await DatabaseService.instance.createUser(user);

    // Mark onboarding as completed for authenticated users
    if (authService.isAuthenticated) {
      await authService.markOnboardingCompleted();
    }

    if (mounted) {
      // Navigate to modern home screen interface instead of old dashboard
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() {
                  _currentPage = index;
                });
              },
              children: [
                _buildWelcomePage(),
                _buildProfilePage(),
                _buildGoalsPage(),
              ],
            ),
          ),
          _buildBottomNavigation(),
        ],
      ),
    );
  }

  Widget _buildWelcomePage() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.psychology,
            size: 120,
            color: Theme.of(context).primaryColor,
          ),
          const SizedBox(height: 32),
          const Text(
            'Welcome to CareLink',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Your comprehensive digital wellbeing companion. Track your mental health, build healthy habits, and maintain digital balance - all in one place.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 48),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: const [
                  ListTile(
                    leading: Icon(Icons.offline_bolt, color: Colors.green),
                    title: Text('Offline First'),
                    subtitle: Text('Works without internet connection'),
                  ),
                  ListTile(
                    leading: Icon(Icons.privacy_tip, color: Colors.blue),
                    title: Text('Privacy Focused'),
                    subtitle: Text('Your data stays on your device'),
                  ),
                  ListTile(
                    leading: Icon(Icons.psychology, color: Colors.purple),
                    title: Text('Mental Health'),
                    subtitle: Text('Track mood, habits, and wellbeing'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfilePage() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.person_add,
            size: 80,
            color: Colors.teal,
          ),
          const SizedBox(height: 32),
          const Text(
            'Create Your Profile',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Let\'s get to know you better to personalize your experience.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 48),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Full Name',
              prefixIcon: Icon(Icons.person),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _emailController,
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.email),
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.emailAddress,
          ),
        ],
      ),
    );
  }

  Widget _buildGoalsPage() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          const SizedBox(height: 60),
          const Icon(
            Icons.flag,
            size: 80,
            color: Colors.teal,
          ),
          const SizedBox(height: 24),
          const Text(
            'Your Wellbeing Goals',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Select the areas you\'d like to focus on for your mental health and digital wellbeing.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 32),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: _wellbeingGoals.length,
              itemBuilder: (context, index) {
                final goal = _wellbeingGoals[index];
                final isSelected = _selectedGoals.contains(goal);
                
                return FilterChip(
                  label: Text(
                    goal,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.black87,
                      fontSize: 12,
                    ),
                  ),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedGoals.add(goal);
                      } else {
                        _selectedGoals.remove(goal);
                      }
                    });
                  },
                  selectedColor: Theme.of(context).primaryColor,
                  checkmarkColor: Colors.white,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return Container(
      padding: const EdgeInsets.all(24.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (_currentPage > 0)
            TextButton(
              onPressed: _previousPage,
              child: const Text('Back'),
            )
          else
            const SizedBox.shrink(),
          
          Row(
            children: List.generate(3, (index) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _currentPage == index
                      ? Theme.of(context).primaryColor
                      : Colors.grey.shade300,
                ),
              );
            }),
          ),
          
          ElevatedButton(
            onPressed: _nextPage,
            child: Text(_currentPage == 2 ? 'Get Started' : 'Next'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _pageController.dispose();
    super.dispose();
  }
}