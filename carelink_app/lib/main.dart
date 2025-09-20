import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:carelink_app/screens/splash_screen.dart';
import 'package:carelink_app/services/database_service.dart';
import 'package:carelink_app/services/notification_service.dart';
import 'package:carelink_app/services/auth_service.dart';
import 'package:carelink_app/config/app_theme.dart';
import 'package:carelink_app/config/app_colors.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize services
  await DatabaseService.instance.initializeDatabase();
  
  // Initialize authentication service
  await AuthService.instance.initialize();
  
  // Initialize notification service with proper error handling
  try {
    final notificationInitialized = await NotificationService.instance.init();
    if (notificationInitialized) {
      debugPrint('✅ Notification service initialized successfully');
    } else {
      debugPrint('⚠️ Notification service initialization failed - continuing without notifications');
    }
  } catch (e) {
    debugPrint('❌ Notification service error: $e');
  }
  
  runApp(const CareLink());
}

class CareLink extends StatelessWidget {
  const CareLink({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => DatabaseService.instance),
        ChangeNotifierProvider(create: (_) => AuthService.instance),
      ],
      child: MaterialApp(
        title: 'CareLink - Digital Wellbeing',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: Container(
          decoration: const BoxDecoration(
            gradient: AppColors.primaryGradient,
          ),
          child: const SplashScreen(),
        ),
      ),
    );
  }
}