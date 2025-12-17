import 'package:flutter/material.dart';
import 'package:learntogether/models/study_room_model.dart';

class JoinRoomController {
  final TextEditingController roomCodeController = TextEditingController();

  List<StudyRoomModel> availableRooms = [];
  bool isLoading = false;
  String? errorMessage;

  // Fetch available public rooms
  Future<void> fetchAvailableRooms() async {
    isLoading = true;
    errorMessage = null;

    try {
      // TODO: Call API to fetch available rooms
      await Future.delayed(const Duration(seconds: 1));

      // Mock data
      availableRooms = [
        StudyRoomModel(
          id: '1',
          name: 'Math Study Group',
          description: 'Flutter, Python, Web',
          subjects: ['Flutter', 'Python', 'Web'],
          maxParticipants: 20,
          privacy: RoomPrivacy.public,
          isLive: true,
          activeMembers: 5,
        ),
        StudyRoomModel(
          id: '2',
          name: 'Flutter Devs',
          description: 'Subject Python, Web',
          subjects: ['Python', 'Web'],
          maxParticipants: 15,
          privacy: RoomPrivacy.public,
          isLive: true,
          activeMembers: 5,
        ),
        StudyRoomModel(
          id: '3',
          name: 'Flutter Dev',
          description: 'Subject Python, Web',
          subjects: ['Python', 'Web'],
          maxParticipants: 10,
          privacy: RoomPrivacy.public,
          isLive: true,
          activeMembers: 5,
        ),
      ];

      isLoading = false;
    } catch (e) {
      errorMessage = 'Failed to load rooms: ${e.toString()}';
      isLoading = false;
    }
  }

  // Join room by code
  Future<bool> joinRoomByCode(String code) async {
    if (code.trim().isEmpty) {
      errorMessage = 'Please enter a room code';
      return false;
    }

    isLoading = true;
    errorMessage = null;

    try {
      // TODO: Call API to join room by code
      await Future.delayed(const Duration(seconds: 1));

      isLoading = false;
      return true;
    } catch (e) {
      errorMessage = 'Failed to join room: ${e.toString()}';
      isLoading = false;
      return false;
    }
  }

  // Join room by ID
  Future<bool> joinRoomById(String roomId) async {
    isLoading = true;
    errorMessage = null;

    try {
      // TODO: Call API to join room
      await Future.delayed(const Duration(seconds: 1));

      isLoading = false;
      return true;
    } catch (e) {
      errorMessage = 'Failed to join room: ${e.toString()}';
      isLoading = false;
      return false;
    }
  }

  // Clear error
  void clearError() {
    errorMessage = null;
  }

  // Dispose
  void dispose() {
    roomCodeController.dispose();
  }
}
