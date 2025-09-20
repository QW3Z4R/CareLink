import 'package:flutter/material.dart';
import 'dart:html' as html;
import '../config/app_colors.dart';

class TermsOfServiceScreen extends StatefulWidget {
  const TermsOfServiceScreen({Key? key}) : super(key: key);

  @override
  State<TermsOfServiceScreen> createState() => _TermsOfServiceScreenState();
}

class _TermsOfServiceScreenState extends State<TermsOfServiceScreen> {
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

  Future<void> speakTerms() async {
    if (!isInitialized || speechSynthesis == null) return;
    
    String termsText = '''
    Terms of Service for CareLink.
    
    Acceptance of Terms: By accessing and using CareLink, you accept and agree to be bound by the terms and provision of this agreement. These terms apply to all users of the application.
    
    Use License: Permission is granted to temporarily use CareLink for personal, non-commercial transitory viewing only. This is the grant of a license, not a transfer of title.
    
    Privacy and Data Protection: Your privacy is important to us. We collect and process your personal information in accordance with our Privacy Policy.
    
    Health Information Disclaimer: CareLink is designed to support your wellness journey but is not a substitute for professional medical advice, diagnosis, or treatment.
    
    User Responsibilities: You are responsible for providing accurate information, maintaining account security, and using the app appropriately.
    
    For complete terms, please read the full document below.
    ''';
    
    if (isSpeaking) {
      speechSynthesis!.cancel();
      setState(() {
        isSpeaking = false;
      });
    } else {
      final utterance = html.SpeechSynthesisUtterance(termsText);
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
          'Terms of Service',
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
            onPressed: isInitialized ? speakTerms : null,
            icon: Icon(
              isSpeaking ? Icons.stop : Icons.volume_up,
              semanticLabel: isSpeaking ? 'Stop reading' : 'Read aloud',
            ),
            tooltip: isSpeaking ? 'Stop reading' : 'Read terms aloud',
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
                  'Terms of Service',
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
                  'Acceptance of Terms',
                  'By accessing and using CareLink, you accept and agree to be bound by the terms and provision of this agreement. These terms apply to all users of the application.',
                ),
                
                _buildSection(
                  'Use License',
                  'Permission is granted to temporarily use CareLink for personal, non-commercial transitory viewing only. This is the grant of a license, not a transfer of title, and under this license you may not:\n\n• modify or copy the materials\n• use the materials for any commercial purpose or for any public display\n• attempt to reverse engineer any software contained in CareLink\n• remove any copyright or other proprietary notations from the materials',
                ),
                
                _buildSection(
                  'Privacy and Data Protection',
                  'Your privacy is important to us. We collect and process your personal information in accordance with our Privacy Policy. By using our service, you consent to the collection and use of information as outlined in our Privacy Policy.',
                ),
                
                _buildSection(
                  'Health Information Disclaimer',
                  'CareLink is designed to support your wellness journey but is not a substitute for professional medical advice, diagnosis, or treatment. Always seek the advice of your physician or other qualified health provider with any questions you may have regarding a medical condition.',
                ),
                
                _buildSection(
                  'User Responsibilities',
                  'You are responsible for:\n\n• Providing accurate and complete information\n• Maintaining the security of your account credentials\n• Using the app in accordance with these terms\n• Respecting the privacy and rights of other users\n• Not sharing harmful, inappropriate, or illegal content',
                ),
                
                _buildSection(
                  'Data Security',
                  'We implement appropriate security measures to protect your personal information. However, no method of transmission over the internet or electronic storage is 100% secure. While we strive to use commercially acceptable means to protect your information, we cannot guarantee absolute security.',
                ),
                
                _buildSection(
                  'Service Availability',
                  'We strive to ensure CareLink is available 24/7, but we do not guarantee uninterrupted access. The service may be temporarily unavailable due to maintenance, updates, or technical issues.',
                ),
                
                _buildSection(
                  'Modifications to Terms',
                  'We reserve the right to modify these terms at any time. We will notify users of any material changes via the app or email. Continued use of the service after changes constitutes acceptance of the modified terms.',
                ),
                
                _buildSection(
                  'Termination',
                  'We may terminate or suspend your account and access to the service immediately, without prior notice, if you breach these terms or for any other reason we deem necessary.',
                ),
                
                _buildSection(
                  'Contact Information',
                  'If you have any questions about these Terms of Service, please contact us at:\n\nEmail: support@carelink.com\nAddress: Digital Wellness Solutions Inc.\n123 Health Street, Wellness City, WC 12345',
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