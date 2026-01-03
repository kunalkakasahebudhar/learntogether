import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:learntogether/core/utils/responsive_helper.dart';
import 'package:learntogether/providers/settings_provider.dart';
import 'package:learntogether/providers/auth_provider.dart';
import 'package:learntogether/providers/app_provider.dart';
import 'package:learntogether/config/app_routes.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settingsProvider, child) {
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
                  _buildHeader(context),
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
                        physics: const BouncingScrollPhysics(),
                        padding: EdgeInsets.all(
                          ResponsiveHelper.getResponsivePadding(context, 20),
                        ),
                        children: [
                          const SizedBox(height: 20),
                          _buildSection(
                            context,
                            title: 'Notifications',
                            icon: Icons.notifications_outlined,
                            children: [
                              _buildSwitchTile(
                                context,
                                title: 'Push Notifications',
                                subtitle:
                                    'Receive notifications about your activity',
                                value: settingsProvider.notificationsEnabled,
                                onChanged: (value) {
                                  settingsProvider.toggleNotifications(value);
                                },
                              ),
                              _buildSwitchTile(
                                context,
                                title: 'Sound',
                                subtitle: 'Play sound for notifications',
                                value: settingsProvider.soundEnabled,
                                onChanged: (value) {
                                  settingsProvider.toggleSound(value);
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          _buildSection(
                            context,
                            title: 'Appearance',
                            icon: Icons.palette_outlined,
                            children: [
                              _buildSwitchTile(
                                context,
                                title: 'Dark Mode',
                                subtitle: 'Use dark theme',
                                value: settingsProvider.isDarkMode,
                                onChanged: (value) {
                                  settingsProvider.toggleDarkMode(value);
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          _buildSection(
                            context,
                            title: 'Study Goals',
                            icon: Icons.flag_outlined,
                            children: [
                              _buildGoalTile(context, settingsProvider),
                            ],
                          ),
                          const SizedBox(height: 24),
                          _buildSection(
                            context,
                            title: 'Preferences',
                            icon: Icons.tune_outlined,
                            children: [
                              _buildLanguageTile(context, settingsProvider),
                            ],
                          ),
                          const SizedBox(height: 24),
                          _buildSection(
                            context,
                            title: 'Account',
                            icon: Icons.person_outline,
                            children: [
                              _buildActionTile(
                                context,
                                title: 'Privacy Policy',
                                icon: Icons.privacy_tip_outlined,
                                onTap: () {
                                  // Navigate to privacy policy
                                },
                              ),
                              _buildActionTile(
                                context,
                                title: 'Terms of Service',
                                icon: Icons.description_outlined,
                                onTap: () {
                                  // Navigate to terms
                                },
                              ),
                              _buildActionTile(
                                context,
                                title: 'Help & Support',
                                icon: Icons.help_outline,
                                onTap: () {
                                  // Navigate to help
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          _buildSection(
                            context,
                            title: 'About',
                            icon: Icons.info_outline,
                            children: [
                              _buildInfoTile(
                                context,
                                title: 'Version',
                                value: '1.0.0',
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          _buildLogoutButton(context),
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
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(
        ResponsiveHelper.getResponsivePadding(context, 20),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 12),
          Text(
            'Settings',
            style: GoogleFonts.poppins(
              fontSize: ResponsiveHelper.getResponsiveFontSize(context, 24),
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 12),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).textTheme.headlineSmall?.color,
                ),
              ),
            ],
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildSwitchTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      title: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: Theme.of(context).textTheme.bodyLarge?.color,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: GoogleFonts.poppins(
          fontSize: 13,
          color: Theme.of(context).textTheme.bodySmall?.color,
        ),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeTrackColor: Theme.of(context).colorScheme.primary,
      ),
    );
  }

  Widget _buildActionTile(
    BuildContext context, {
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      leading: Icon(
        icon,
        color: Theme.of(context).colorScheme.primary,
        size: 24,
      ),
      title: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: Theme.of(context).textTheme.bodyLarge?.color,
        ),
      ),
      trailing: Icon(
        Icons.chevron_right,
        color: Theme.of(context).textTheme.bodySmall?.color,
      ),
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
    );
  }

  Widget _buildInfoTile(
    BuildContext context, {
    required String title,
    required String value,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      title: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: Theme.of(context).textTheme.bodyLarge?.color,
        ),
      ),
      trailing: Text(
        value,
        style: GoogleFonts.poppins(
          fontSize: 14,
          color: Theme.of(context).textTheme.bodySmall?.color,
        ),
      ),
    );
  }

  Widget _buildGoalTile(BuildContext context, SettingsProvider provider) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      title: Text(
        'Daily Goal',
        style: GoogleFonts.poppins(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: Theme.of(context).textTheme.bodyLarge?.color,
        ),
      ),
      subtitle: Text(
        'Set your daily study goal',
        style: GoogleFonts.poppins(
          fontSize: 13,
          color: Theme.of(context).textTheme.bodySmall?.color,
        ),
      ),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          '${provider.dailyGoalMinutes} min',
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
      onTap: () {
        HapticFeedback.lightImpact();
        _showGoalDialog(context, provider);
      },
    );
  }

  Widget _buildLanguageTile(BuildContext context, SettingsProvider provider) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      title: Text(
        'Language',
        style: GoogleFonts.poppins(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: Theme.of(context).textTheme.bodyLarge?.color,
        ),
      ),
      subtitle: Text(
        'Choose your preferred language',
        style: GoogleFonts.poppins(
          fontSize: 13,
          color: Theme.of(context).textTheme.bodySmall?.color,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            provider.selectedLanguage,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(width: 4),
          Icon(
            Icons.chevron_right,
            color: Theme.of(context).textTheme.bodySmall?.color,
          ),
        ],
      ),
      onTap: () {
        HapticFeedback.lightImpact();
        _showLanguageDialog(context, provider);
      },
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ElevatedButton(
        onPressed: () {
          HapticFeedback.lightImpact();
          _showLogoutDialog(context);
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFEF5350),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.logout, color: Colors.white),
            const SizedBox(width: 8),
            Text(
              'Logout',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showGoalDialog(BuildContext context, SettingsProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Set Daily Goal',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Choose your daily study goal',
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: const Color(0xFF6B7280),
              ),
            ),
            const SizedBox(height: 20),
            ...[30, 60, 90, 120].map((minutes) {
              return RadioListTile<int>(
                title: Text('$minutes minutes', style: GoogleFonts.poppins()),
                value: minutes,
                groupValue: provider.dailyGoalMinutes,
                activeColor: Theme.of(context).colorScheme.primary,
                onChanged: (value) {
                  provider.setDailyGoal(value!);
                  Navigator.pop(context);
                },
              );
            }),
            const Divider(),
            ListTile(
              title: Text('Custom Time', style: GoogleFonts.poppins()),
              leading: Radio<int>(
                value: -1,
                groupValue:
                    [30, 60, 90, 120].contains(provider.dailyGoalMinutes)
                    ? 0
                    : -1,
                onChanged: (value) {
                  _showCustomGoalInputDialog(context, provider);
                },
              ),
              onTap: () => _showCustomGoalInputDialog(context, provider),
            ),
          ],
        ),
      ),
    );
  }

  void _showCustomGoalInputDialog(
    BuildContext context,
    SettingsProvider provider,
  ) {
    final TextEditingController controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Custom Goal',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Minutes',
            hintText: 'Enter minutes',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: GoogleFonts.poppins()),
          ),
          ElevatedButton(
            onPressed: () {
              final minutes = int.tryParse(controller.text);
              if (minutes != null && minutes > 0) {
                provider.setDailyGoal(minutes);
                Navigator.pop(context); // Close input dialog
                Navigator.pop(context); // Close selection dialog
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6B5FFF),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Set Goal',
              style: GoogleFonts.poppins(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _showLanguageDialog(BuildContext context, SettingsProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Select Language',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ...['English', 'Spanish', 'French', 'German', 'Hindi'].map((lang) {
              return RadioListTile<String>(
                title: Text(lang, style: GoogleFonts.poppins()),
                value: lang,
                groupValue: provider.selectedLanguage,
                activeColor: Theme.of(context).colorScheme.primary,
                onChanged: (value) {
                  provider.setLanguage(value!);
                  Navigator.pop(context);
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Logout',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Are you sure you want to logout?',
          style: GoogleFonts.poppins(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(color: const Color(0xFF6B7280)),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              // Show loading if needed, or just perform logout
              final authProvider = Provider.of<AuthProvider>(
                context,
                listen: false,
              );
              final appProvider = Provider.of<AppProvider>(
                context,
                listen: false,
              );

              // End study session
              appProvider.endSession();

              // Perform logout
              await authProvider.logout();

              if (context.mounted) {
                // Navigate to login/auth screen and clear stack
                Navigator.of(
                  context,
                ).pushNamedAndRemoveUntil(AppRoutes.auth, (route) => false);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF5350),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Logout',
              style: GoogleFonts.poppins(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
