import 'package:flutter/material.dart';
import 'package:learntogether/providers/profile_provider.dart';
import 'package:learntogether/providers/auth_provider.dart';
import 'package:learntogether/providers/app_provider.dart';
import 'package:learntogether/config/app_routes.dart';
import 'package:provider/provider.dart';

/// Controller for ProfileScreen
/// Handles business logic and coordinates between UI and providers
class ProfileController {
  final ProfileProvider profileProvider;
  final AuthProvider authProvider;

  ProfileController({
    required this.profileProvider,
    required this.authProvider,
  });

  // Initialize profile screen
  Future<void> initialize() async {
    // Profile data is already loaded in ProfileProvider
    debugPrint('Profile initialized');
  }

  // Handle edit profile tap
  void onEditProfileTapped(BuildContext context) {
    // TODO: Navigate to edit profile screen
    debugPrint('Edit profile tapped');
  }

  // Handle my study rooms tap
  void onMyStudyRoomsTapped(BuildContext context) {
    // TODO: Navigate to my study rooms screen
    debugPrint('My study rooms tapped');
  }

  // Handle favourites tap
  void onFavouritesTapped(BuildContext context) {
    // TODO: Navigate to favourites screen
    debugPrint('Favourites tapped');
  }

  // Handle completed sessions tap
  void onCompletedSessionsTapped(BuildContext context) {
    // TODO: Navigate to completed sessions screen
    debugPrint('Completed sessions tapped');
  }

  // Handle upload notes tap
  void onUploadNotesTapped(BuildContext context) {
    Navigator.pushNamed(context, AppRoutes.uploadNotes);
  }

  // Handle create room tap
  void onCreateRoomTapped(BuildContext context) {
    Navigator.pushNamed(context, AppRoutes.createRoom);
  }

  // Handle join room tap
  void onJoinRoomTapped(BuildContext context) {
    Navigator.pushNamed(context, AppRoutes.joinRoom);
  }

  // Handle notifications toggle
  void onNotificationsToggled(bool value) {
    // TODO: Implement notifications toggle in ProfileProvider
    debugPrint('Notifications toggled: $value');
  }

  // Handle privacy toggle
  void onPrivacyToggled(bool value) {
    // TODO: Implement privacy toggle in ProfileProvider
    debugPrint('Privacy toggled: $value');
  }

  // Handle theme tap
  void onThemeTapped(BuildContext context) {
    // TODO: Show theme selection dialog
    showThemeDialog(context);
  }

  // Handle feedback tap
  void onFeedbackTapped(BuildContext context) {
    // TODO: Navigate to feedback screen
    debugPrint('Feedback tapped');
  }

  // Handle logout
  Future<void> onLogoutTapped(BuildContext context) async {
    final confirmed = await showLogoutConfirmDialog(context);
    if (confirmed == true) {
      if (context.mounted) {
        final appProvider = Provider.of<AppProvider>(context, listen: false);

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
      }
    }
  }

  // Update profile
  Future<void> updateProfile({
    String? name,
    String? email,
    String? avatar,
    String? studyLevel,
    List<String>? interestedSubjects,
  }) async {
    profileProvider.updateProfile(
      name: name,
      email: email,
      avatar: avatar,
      studyLevel: studyLevel,
      interestedSubjects: interestedSubjects,
    );
  }

  // Update profile image (avatar)
  Future<void> updateProfileImage(String avatar) async {
    profileProvider.updateAvatar(avatar);
  }

  // Show upload notes dialog
  void showUploadNotesDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Upload Notes'),
        content: const Text('Upload notes feature coming soon!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // Show join room dialog
  void showJoinRoomDialog(BuildContext context) {
    final TextEditingController codeController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Join Room'),
        content: TextField(
          controller: codeController,
          decoration: const InputDecoration(
            labelText: 'Enter Room Code',
            hintText: 'e.g., ABC123',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              // TODO: Implement join room logic
              Navigator.pop(context);
            },
            child: const Text('Join'),
          ),
        ],
      ),
    );
  }

  // Show theme dialog
  void showThemeDialog(BuildContext context) {
    String selectedTheme = 'Light'; // Default theme

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Theme'),
        content: StatefulBuilder(
          builder: (context, setState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RadioListTile<String>(
                  title: const Text('Light'),
                  value: 'Light',
                  groupValue: selectedTheme,
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        selectedTheme = value;
                      });
                      // TODO: Implement theme change
                      debugPrint('Theme changed to: $value');
                      Navigator.pop(context);
                    }
                  },
                ),
                RadioListTile<String>(
                  title: const Text('Dark'),
                  value: 'Dark',
                  groupValue: selectedTheme,
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        selectedTheme = value;
                      });
                      // TODO: Implement theme change
                      debugPrint('Theme changed to: $value');
                      Navigator.pop(context);
                    }
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // Show logout confirmation dialog
  Future<bool?> showLogoutConfirmDialog(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}
