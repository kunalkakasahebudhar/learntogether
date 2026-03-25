import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF6B5FFF), Color(0xFF4CAF50)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Privacy Policy',
                      style: GoogleFonts.poppins(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: ListView(
                    padding: const EdgeInsets.all(24),
                    children: [
                      const SizedBox(height: 8),
                      Text(
                        'Last updated: March 2025',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: Theme.of(context).textTheme.bodySmall?.color,
                        ),
                      ),
                      const SizedBox(height: 24),
                      _buildSection(
                        context,
                        title: '1. Information We Collect',
                        content:
                            'We collect information you provide directly to us, such as your name, email address, and profile information when you create an account. We also collect data about your study sessions, including duration and frequency, to provide you with progress tracking features.',
                      ),
                      _buildSection(
                        context,
                        title: '2. How We Use Your Information',
                        content:
                            'We use the information we collect to provide, maintain, and improve our services. This includes personalizing your experience, tracking your study progress, enabling communication features such as chat and calls, and sending you notifications related to your activity.',
                      ),
                      _buildSection(
                        context,
                        title: '3. Information Sharing',
                        content:
                            'We do not sell, trade, or rent your personal information to third parties. Your profile information such as name and avatar may be visible to other users within the app for collaboration purposes. We may share anonymized, aggregated data for analytics.',
                      ),
                      _buildSection(
                        context,
                        title: '4. Data Storage',
                        content:
                            'Your data is stored securely using Google Firebase services. We implement industry-standard security measures to protect your information from unauthorized access, alteration, or disclosure.',
                      ),
                      _buildSection(
                        context,
                        title: '5. Messages and Media',
                        content:
                            'Messages and media shared within the app are stored on our servers to enable real-time communication. Voice and video calls are facilitated through Agora services and are not recorded or stored by us.',
                      ),
                      _buildSection(
                        context,
                        title: '6. Your Rights',
                        content:
                            'You have the right to access, update, or delete your personal information at any time through your profile settings. You may also request account deletion by contacting our support team.',
                      ),
                      _buildSection(
                        context,
                        title: '7. Children\'s Privacy',
                        content:
                            'LearnTogether is intended for users aged 13 and above. We do not knowingly collect personal information from children under 13. If you believe a child has provided us with personal information, please contact us immediately.',
                      ),
                      _buildSection(
                        context,
                        title: '8. Changes to This Policy',
                        content:
                            'We may update this Privacy Policy from time to time. We will notify you of any significant changes by posting the new policy within the app. Your continued use of the app after changes constitutes acceptance of the updated policy.',
                      ),
                      _buildSection(
                        context,
                        title: '9. Contact Us',
                        content:
                            'If you have any questions or concerns about this Privacy Policy, please contact us at support@learntogether.app. We are committed to resolving any privacy-related issues promptly.',
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(BuildContext context, {required String title, required String content}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF6B5FFF),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: GoogleFonts.poppins(
              fontSize: 14,
              height: 1.6,
              color: Theme.of(context).textTheme.bodyMedium?.color,
            ),
          ),
        ],
      ),
    );
  }
}
