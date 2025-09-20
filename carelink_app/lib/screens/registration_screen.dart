import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import '../config/app_colors.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import 'otp_verification_screen.dart';
import 'onboarding_screen.dart';
import 'terms_of_service_screen.dart';
import 'privacy_policy_screen.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({Key? key}) : super(key: key);

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _mobileController = TextEditingController();
  final _mobileNameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _agreedToTerms = false;
  
  // Duplicate checking states
  bool _isCheckingEmail = false;
  bool _isCheckingMobile = false;
  bool _isCheckingName = false;
  bool _emailExists = false;
  bool _mobileExists = false;
  bool _nameExists = false;
  String? _emailErrorMessage;
  String? _mobileErrorMessage;
  String? _nameErrorMessage;
  
  // Debounce timers
  Timer? _emailDebounceTimer;
  Timer? _mobileDebounceTimer;
  Timer? _nameDebounceTimer;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _mobileController.dispose();
    _mobileNameController.dispose();
    _emailDebounceTimer?.cancel();
    _mobileDebounceTimer?.cancel();
    _nameDebounceTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.teal,
              AppColors.sage,
              AppColors.blue,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  _buildHeader(),
                  const SizedBox(height: 30),
                  _buildRegistrationForm(),
                  const SizedBox(height: 20),
                  _buildLoginButton(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Row(
          children: [
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back, color: Colors.white),
            ),
            const Spacer(),
          ],
        ),
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(40),
            border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
          ),
          child: const Icon(
            Icons.person_add,
            size: 40,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Create Account',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Join the CareLink community',
          style: TextStyle(
            fontSize: 16,
            color: Colors.white.withOpacity(0.9),
          ),
        ),
      ],
    );
  }

  Widget _buildRegistrationForm() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            _buildTabBar(),
            const SizedBox(height: 20),
            SizedBox(
              height: 420,
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildEmailTab(),
                  _buildMobileTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          color: AppColors.teal,
          borderRadius: BorderRadius.circular(12),
        ),
        indicatorPadding: const EdgeInsets.symmetric(horizontal: -50, vertical: 4),
        labelColor: Colors.white,
        unselectedLabelColor: Colors.grey[600],
        labelStyle: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 18,
        ),
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 18,
        ),
        tabs: const [
          Tab(text: 'Email'),
          Tab(text: 'Mobile'),
        ],
      ),
    );
  }

  Widget _buildEmailTab() {
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 20),
          _buildTextField(
            controller: _nameController,
            label: 'Full Name',
            hint: 'Enter your full name',
            icon: Icons.person_outline,
            validator: _validateName,
            onChanged: (value) {
              // Cancel previous timer
              _nameDebounceTimer?.cancel();
              
              // Start new timer
              _nameDebounceTimer = Timer(const Duration(milliseconds: 800), () {
                _checkNameExists(value);
              });
            },
            showLoadingIndicator: _isCheckingName,
            showSuccessIndicator: !_isCheckingName && 
                                   !_nameExists && 
                                   _nameController.text.isNotEmpty &&
                                   _nameController.text.length >= 2,
          ),
          const SizedBox(height: 16),
        _buildTextField(
          controller: _emailController,
          label: 'Email',
          hint: 'Enter your email',
          icon: Icons.email_outlined,
          validator: _validateEmail,
          keyboardType: TextInputType.emailAddress,
          onChanged: (value) {
            // Cancel previous timer
            _emailDebounceTimer?.cancel();
            
            // Start new timer
            _emailDebounceTimer = Timer(const Duration(milliseconds: 800), () {
              _checkEmailExists(value);
            });
          },
          showLoadingIndicator: _isCheckingEmail,
          showSuccessIndicator: !_isCheckingEmail && 
                                 !_emailExists && 
                                 _emailController.text.isNotEmpty &&
                                 RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(_emailController.text),
        ),
        const SizedBox(height: 16),
        _buildTextField(
          controller: _passwordController,
          label: 'Password',
          hint: 'Create a password',
          icon: Icons.lock_outline,
          validator: _validatePassword,
          obscureText: _obscurePassword,
          suffixIcon: IconButton(
            icon: Icon(_obscurePassword ? Icons.visibility : Icons.visibility_off),
            onPressed: () {
              setState(() {
                _obscurePassword = !_obscurePassword;
              });
            },
          ),
        ),
        const SizedBox(height: 16),
        _buildTextField(
          controller: _confirmPasswordController,
          label: 'Confirm Password',
          hint: 'Confirm your password',
          icon: Icons.lock_outline,
          validator: _validateConfirmPassword,
          obscureText: _obscureConfirmPassword,
          suffixIcon: IconButton(
            icon: Icon(_obscureConfirmPassword ? Icons.visibility : Icons.visibility_off),
            onPressed: () {
              setState(() {
                _obscureConfirmPassword = !_obscureConfirmPassword;
              });
            },
          ),
        ),
        const SizedBox(height: 16),
        _buildTermsCheckbox(),
        const SizedBox(height: 20),
        _buildRegisterButton(isEmailRegistration: true),
      ],
    ),
    );
  }

  Widget _buildMobileTab() {
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 20),
          _buildTextField(
            controller: _mobileNameController,
            label: 'Full Name',
            hint: 'Enter your full name',
            icon: Icons.person_outline,
            validator: _validateName,
            onChanged: (value) {
              // Cancel previous timer
              _nameDebounceTimer?.cancel();
              
              // Start new timer
              _nameDebounceTimer = Timer(const Duration(milliseconds: 800), () {
                _checkNameExists(value);
              });
            },
            showLoadingIndicator: _isCheckingName,
            showSuccessIndicator: !_isCheckingName && 
                                   !_nameExists && 
                                   _mobileNameController.text.isNotEmpty &&
                                   _mobileNameController.text.length >= 2,
          ),
          const SizedBox(height: 16),
        _buildTextField(
          controller: _mobileController,
          label: 'Mobile Number',
          hint: 'Enter your mobile number',
          icon: Icons.phone_outlined,
          validator: _validateMobile,
          keyboardType: TextInputType.phone,
          onChanged: (value) {
            // Cancel previous timer
            _mobileDebounceTimer?.cancel();
            
            // Start new timer
            _mobileDebounceTimer = Timer(const Duration(milliseconds: 800), () {
              _checkMobileExists(value);
            });
          },
          showLoadingIndicator: _isCheckingMobile,
          showSuccessIndicator: !_isCheckingMobile && 
                                 !_mobileExists && 
                                 _mobileController.text.isNotEmpty &&
                                 RegExp(r'^[+]?[0-9]{10,15}$').hasMatch(_mobileController.text),
        ),
        const SizedBox(height: 16),
        _buildTermsCheckbox(),
        const SizedBox(height: 20),
        _buildRegisterButton(isEmailRegistration: false),
        const SizedBox(height: 16),
        Text(
          'We will send you an OTP to verify your number',
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 14,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffixIcon,
    void Function(String)? onChanged,
    bool showLoadingIndicator = false,
    bool showSuccessIndicator = false,
  }) {
    Widget? actualSuffixIcon = suffixIcon;
    
    if (showLoadingIndicator) {
      actualSuffixIcon = Container(
        width: 20,
        height: 20,
        padding: const EdgeInsets.all(12),
        child: const CircularProgressIndicator(strokeWidth: 2),
      );
    } else if (showSuccessIndicator) {
      actualSuffixIcon = const Icon(
        Icons.check_circle,
        color: Colors.green,
      );
    }
    
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      obscureText: obscureText,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: AppColors.teal),
        suffixIcon: actualSuffixIcon,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.teal, width: 2),
        ),
        filled: true,
        fillColor: Colors.grey[50],
      ),
    );
  }

  Widget _buildTermsCheckbox() {
    return Row(
      children: [
        Semantics(
          label: 'Agree to terms and privacy policy',
          child: Checkbox(
            value: _agreedToTerms,
            onChanged: (value) {
              setState(() {
                _agreedToTerms = value ?? false;
              });
            },
            activeColor: AppColors.teal,
          ),
        ),
        Expanded(
          child: Semantics(
            label: 'Terms of service and privacy policy links',
            child: RichText(
              text: TextSpan(
                style: TextStyle(color: Colors.grey[600], fontSize: 14),
                children: [
                  const TextSpan(text: 'I agree to the '),
                  WidgetSpan(
                    child: Semantics(
                      label: 'Terms of Service link',
                      button: true,
                      child: GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const TermsOfServiceScreen(),
                            ),
                          );
                        },
                        child: Text(
                          'Terms of Service',
                          style: TextStyle(
                            color: AppColors.teal,
                            fontWeight: FontWeight.w500,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const TextSpan(text: ' and '),
                  WidgetSpan(
                    child: Semantics(
                      label: 'Privacy Policy link',
                      button: true,
                      child: GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const PrivacyPolicyScreen(),
                            ),
                          );
                        },
                        child: Text(
                          'Privacy Policy',
                          style: TextStyle(
                            color: AppColors.teal,
                            fontWeight: FontWeight.w500,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRegisterButton({required bool isEmailRegistration}) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: (_isLoading || !_agreedToTerms) ? null : () => _handleRegistration(isEmailRegistration),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.teal,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
        ),
        child: _isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Text(
                isEmailRegistration ? 'Create Account' : 'Send OTP',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }

  Widget _buildLoginButton() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Already have an account? ",
          style: TextStyle(
            color: Colors.white.withOpacity(0.8),
            fontSize: 16,
          ),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            'Sign In',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _handleRegistration(bool isEmailRegistration) async {
    if (!_formKey.currentState!.validate()) return;

    // Check for duplicates before proceeding
    if (isEmailRegistration && _emailExists) {
      _showError('This email is already registered. Please use a different email or try logging in.');
      return;
    }
    
    if (!isEmailRegistration && _mobileExists) {
      _showError('This mobile number is already registered. Please use a different number or try logging in.');
      return;
    }

    if (_nameExists) {
      _showError('This name is already taken. Please choose a different name.');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      
      if (isEmailRegistration) {
        final result = await authService.registerWithEmail(
          email: _emailController.text.trim(),
          password: _passwordController.text,
          name: _nameController.text.trim(),
          username: _nameController.text.trim(),
        );
        
        if (!mounted) return;
        
        if (result.isSuccess) {
          _navigateToOnboarding();
        } else {
          _showError(result.error!);
        }
      } else {
        final result = await authService.registerWithMobile(
          mobileNumber: _mobileController.text.trim(),
          name: _mobileNameController.text.trim(),
          username: _mobileNameController.text.trim(),
        );
        
        if (!mounted) return;
        
        if (result.isSuccess) {
          // Navigate to OTP verification
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => OtpVerificationScreen(
                mobileNumber: _mobileController.text.trim(),
                isLogin: false,
                userName: _mobileNameController.text.trim(),
              ),
            ),
          );
        } else {
          _showError(result.error!);
        }
      }
    } catch (e) {
      _showError('Registration failed: ${e.toString()}');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _navigateToOnboarding() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => OnboardingScreen(
          userName: _nameController.text.trim(),
          userEmail: _emailController.text.trim(),
        ),
      ),
      (route) => false,
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // Check if email already exists
  Future<void> _checkEmailExists(String email) async {
    if (email.isEmpty || !RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      setState(() {
        _emailExists = false;
        _emailErrorMessage = null;
        _isCheckingEmail = false;
      });
      return;
    }

    setState(() {
      _isCheckingEmail = true;
      _emailErrorMessage = null;
    });

    try {
      final existingUser = await DatabaseService.instance.getAuthUserByEmail(email.toLowerCase());
      setState(() {
        _emailExists = existingUser != null;
        _emailErrorMessage = _emailExists ? 'This email is already registered' : null;
        _isCheckingEmail = false;
      });
    } catch (e) {
      setState(() {
        _isCheckingEmail = false;
        _emailErrorMessage = null;
      });
    }
  }

  // Check if mobile number already exists
  Future<void> _checkMobileExists(String mobile) async {
    if (mobile.isEmpty || mobile.length < 10) {
      setState(() {
        _mobileExists = false;
        _mobileErrorMessage = null;
        _isCheckingMobile = false;
      });
      return;
    }

    setState(() {
      _isCheckingMobile = true;
      _mobileErrorMessage = null;
    });

    try {
      final existingUser = await DatabaseService.instance.getAuthUserByMobile(mobile);
      setState(() {
        _mobileExists = existingUser != null;
        _mobileErrorMessage = _mobileExists ? 'This mobile number is already registered' : null;
        _isCheckingMobile = false;
      });
    } catch (e) {
      setState(() {
        _isCheckingMobile = false;
        _mobileErrorMessage = null;
      });
    }
  }

  // Check if name already exists
  Future<void> _checkNameExists(String name) async {
    if (name.isEmpty || name.length < 2) {
      setState(() {
        _nameExists = false;
        _nameErrorMessage = null;
        _isCheckingName = false;
      });
      return;
    }

    setState(() {
      _isCheckingName = true;
      _nameErrorMessage = null;
    });

    try {
      final existingUser = await DatabaseService.instance.getAuthUserByUsername(name.toLowerCase());
      setState(() {
        _nameExists = existingUser != null;
        _nameErrorMessage = _nameExists ? 'This name is already taken' : null;
        _isCheckingName = false;
      });
    } catch (e) {
      setState(() {
        _isCheckingName = false;
        _nameErrorMessage = null;
      });
    }
  }

  String? _validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Name is required';
    }
    if (value.length < 2) {
      return 'Name must be at least 2 characters';
    }
    if (_nameExists) {
      return 'This name is already taken';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
      return 'Enter a valid email';
    }
    if (_emailExists) {
      return 'This email is already registered';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != _passwordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  String? _validateMobile(String? value) {
    if (value == null || value.isEmpty) {
      return 'Mobile number is required';
    }
    if (!RegExp(r'^[+]?[0-9]{10,15}$').hasMatch(value)) {
      return 'Enter a valid mobile number';
    }
    if (_mobileExists) {
      return 'This mobile number is already registered';
    }
    return null;
  }
}
