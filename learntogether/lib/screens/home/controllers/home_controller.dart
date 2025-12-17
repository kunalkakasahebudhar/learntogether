import 'package:flutter/material.dart';
import 'package:learntogether/providers/home_provider.dart';
import 'package:learntogether/providers/study_room_provider.dart';
import 'package:learntogether/config/app_routes.dart';

/// Controller for HomeScreen
/// Handles business logic and coordinates between UI and providers
class HomeController {
  final HomeProvider homeProvider;
  final StudyRoomProvider studyRoomProvider;

  HomeController({required this.homeProvider, required this.studyRoomProvider});

  // Initialize home screen data
  Future<void> initialize() async {
    await studyRoomProvider.fetchStudyRooms();
  }

  // Handle bottom navigation tap
  void onNavItemTapped(int index) {
    homeProvider.setIndex(index);
  }

  // Handle add button tap
  void onAddButtonTapped(BuildContext context) {
    Navigator.pushNamed(context, AppRoutes.createRoom);
  }

  // Handle search
  void onSearch(String query) {
    studyRoomProvider.setSearchQuery(query);
  }

  // Handle study room tap
  void onStudyRoomTapped(BuildContext context, String roomId) {
    // TODO: Navigate to study room details
    debugPrint('Study room tapped: $roomId');
  }

  // Handle category tap
  void onCategoryTapped(BuildContext context, String category) {
    // TODO: Navigate to category screen
    debugPrint('Category tapped: $category');
  }

  // Handle notification tap
  void onNotificationTapped(BuildContext context) {
    // TODO: Navigate to notifications screen
    debugPrint('Notifications tapped');
  }

  // Handle messages tap
  void onMessagesTapped(BuildContext context) {
    // TODO: Navigate to messages screen
    debugPrint('Messages tapped');
  }

  // Show create room dialog
  void showCreateRoomDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create Study Room'),
        content: const Text('Create room feature coming soon!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // Refresh study rooms
  Future<void> refreshStudyRooms() async {
    await studyRoomProvider.fetchStudyRooms();
  }

  // Join study room
  Future<bool> joinStudyRoom(String roomId) async {
    return await studyRoomProvider.joinStudyRoom(roomId);
  }

  // Toggle save room
  void toggleSaveRoom(String roomId) {
    final room = studyRoomProvider.studyRooms.firstWhere((r) => r.id == roomId);
    studyRoomProvider.toggleSaveRoom(room);
  }

  // Check if room is saved
  bool isRoomSaved(String roomId) {
    return studyRoomProvider.isRoomSaved(roomId);
  }
}
