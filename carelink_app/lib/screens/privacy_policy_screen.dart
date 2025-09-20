import 'package:flutter/material.dart';
import 'dart:html' as html;
import '../config/app_colors.dart';

class PrivacyPolicyScreen extends StatefulWidget {
  const PrivacyPolicyScreen({Key? key}) : super(key: key);

  @override
  State<PrivacyPolicyScreen> createState() => _PrivacyPolicyScreenState();
}

class _PrivacyPolicyScreenState extends State<PrivacyPolicyScreen> {
  html.SpeechSynthesis? speechSynthesis;
  bool isSpeaking = false;
  bool isInitialized = false;

  @override
  void initState() {
    super.initState();
    initTts();
  }

  Future<void> initTts() async {
    speechSynthesis = html.window.speechSynthesis;
    setState(() {
      isInitialized = true;
    });
  }

  Future<void> speakPrivacyPolicy() async {
    if (!isInitialized || speechSynthesis == null) return;
    
    String privacyText = '''
    Privacy Policy for CareLink.
    
    Information We Collect: We collect information you provide directly to us, such as account information, profile data, and health and wellness information you choose to share.
    
    How We Use Your Information: We use the information to provide and improve our services, personalize your experience, and send important updates.
    
    Information Sharing: We do not sell, trade, or transfer your personal information to third parties without your consent, except as required by law.
    
    Data Security: We implement industry-standard security measures including encryption and access controls to protect your information.
    
    Health Data Protection: Your health information receives additional encryption and protection measures.
    
    Your Rights: You have the right to access, update, delete your data, and control communication preferences.
    
    For complete privacy details, please read the full document below.
    ''';
    
    if (isSpeaking) {
      speechSynthesis!.cancel();
      setState(() {
        isSpeaking = false;
      });
    } else {
      final utterance = html.SpeechSynthesisUtterance(privacyText);
      utterance.rate = 0.8;
      utterance.volume = 1.0;
      utterance.pitch = 1.0;
      
      utterance.onStart.listen((_) {
        setState(() {
          isSpeaking = true;
        });
      });
      
      utterance.onEnd.listen((_) {
        setState(() {
          isSpeaking = false;
        });
      });
      
      utterance.onError.listen((_) {
        setState(() {
          isSpeaking = false;
        });
      });
      
      speechSynthesis!.speak(utterance);
    }
  }

  @override
  void dispose() {
    speechSynthesis?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Privacy Policy',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AppColors.teal,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: isInitialized ? speakPrivacyPolicy : null,
            icon: Icon(
              isSpeaking ? Icons.stop : Icons.volume_up,
              semanticLabel: isSpeaking ? 'Stop reading' : 'Read aloud',
            ),
            tooltip: isSpeaking ? 'Stop reading' : 'Read privacy policy aloud',
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.primaryGradient,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Privacy Policy',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppColors.teal,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Last updated: September 20, 2025',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 24),
                
                _buildSection(
                  'Information We Collect',
                  'We collect information you provide directly to us, such as:\n\n• Account information (name, email, phone number)\n• Profile information and wellness goals\n• Health and wellness data you choose to share\n• Mood entries, habit tracking, and assessment responses\n• Communication preferences and settings\n• Device information and usage analytics',
                ),
                
                _buildSection(
                  'How We Use Your Information',
                  'We use the information we collect to:\n\n• Provide, maintain, and improve our services\n• Personalize your experience and recommendations\n• Send you important updates and notifications\n• Analyze usage patterns to enhance app functionality\n• Provide customer support and respond to inquiries\n• Ensure the security and integrity of our platform',
                ),
                
                _buildSection(
                  'Information Sharing',
                  'We do not sell, trade, or otherwise transfer your personal information to third parties without your consent, except:\n\n• With your explicit permission\n• To comply with legal obligations\n• To protect our rights and safety\n• With trusted service providers who assist in operating our platform\n• In case of business transfer or merger',
                ),
                
                _buildSection(
                  'Data Security',
                  'We implement industry-standard security measures to protect your information:\n\n• Encryption of sensitive data in transit and at rest\n• Regular security audits and updates\n• Access controls and authentication measures\n• Secure data storage and backup procedures\n• Employee training on data protection practices',
                ),
                
                _buildSection(
                  'Health Data Protection',
                  'Your health and wellness information is especially sensitive. We:\n\n• Store health data separately with additional encryption\n• Limit access to authorized personnel only\n• Never share health data without explicit consent\n• Comply with healthcare privacy regulations\n• Provide tools for you to control your data sharing',
                ),
                
                _buildSection(
                  'Your Rights and Choices',
                  'You have the right to:\n\n• Access and review your personal information\n• Update or correct your data\n• Delete your account and associated data\n• Control communication preferences\n• Opt out of data collection for analytics\n• Request a copy of your data in portable format',
                ),
                
                _buildSection(
                  'Data Retention',
                  'We retain your information for as long as your account is active or as needed to provide services. You may request deletion of your data at any time. Some information may be retained for legal compliance or legitimate business purposes.',
                ),
                
                _buildSection(
                  'Children\'s Privacy',
                  'CareLink is not intended for use by children under 13. We do not knowingly collect personal information from children under 13. If we become aware of such collection, we will take steps to delete the information promptly.',
                ),
                
                _buildSection(
                  'International Data Transfers',
                  'Your information may be transferred to and processed in countries other than your country of residence. We ensure appropriate safeguards are in place to protect your information during such transfers.',
                ),
                
                _buildSection(
                  'Changes to Privacy Policy',
                  'We may update this Privacy Policy periodically. We will notify you of material changes via email or app notification. Your continued use of the service constitutes acceptance of the updated policy.',
                ),
                
                _buildSection(
                  'Contact Us',
                  'If you have questions about this Privacy Policy or our data practices, please contact us:\n\nEmail: privacy@carelink.com\nAddress: Digital Wellness Solutions Inc.\n123 Health Street, Wellness City, WC 12345\nPhone: +1 (555) 123-CARE',
                ),
                
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.teal,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'I Understand',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: TextStyle(
              fontSize: 14,
              height: 1.6,
              color: AppColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}