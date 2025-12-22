import 'package:flutter/material.dart';
import 'package:learntogether/models/study_room_model.dart';

class CreateRoomController {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  List<String> selectedSubjects = [];
  DateTime? scheduledTime;
  int maxParticipants = 5;
  RoomPrivacy selectedPrivacy = RoomPrivacy.private;
  bool isUnlimited = false;

  final List<String> availableSubjects = [
    'Flutter',
    'Python',
    'Math',
    'Web',
    'Physics',
    'Chemistry',
  ];

  final List<int> participantOptions = [5, 10, 20, 50];

  // Toggle subject selection
  void toggleSubject(String subject) {
    if (selectedSubjects.contains(subject)) {
      selectedSubjects.remove(subject);
    } else {
      selectedSubjects.add(subject);
    }
  }

  // Set max participants
  void setMaxParticipants(int count) {
    maxParticipants = count;
    isUnlimited = false;
  }

  // Toggle unlimited participants
  void toggleUnlimited() {
    isUnlimited = !isUnlimited;
    if (isUnlimited) {
      maxParticipants = -1; // -1 represents unlimited
    } else {
      maxParticipants = 5;
    }
  }

  // Set privacy
  void setPrivacy(RoomPrivacy privacy) {
    selectedPrivacy = privacy;
  }

  // Set scheduled time
  void setScheduledTime(DateTime? time) {
    scheduledTime = time;
  }

  // Validate form
  bool validate() {
    if (nameController.text.trim().isEmpty) {
      return false;
    }
    if (descriptionController.text.trim().isEmpty) {
      return false;
    }
    if (selectedSubjects.isEmpty) {
      return false;
    }
    return true;
  }

  // Create room
  Future<StudyRoomModel?> createRoom() async {
    if (!validate()) {
      return null;
    }

    final room = StudyRoomModel(
      name: nameController.text.trim(),
      description: descriptionController.text.trim(),
      subjects: selectedSubjects,
      scheduledTime: scheduledTime,
      maxParticipants: maxParticipants,
      privacy: selectedPrivacy,
      isLive: scheduledTime == null, // If no schedule, start live
      roomCode: selectedPrivacy != RoomPrivacy.public
          ? _generateRoomCode()
          : null,
    );

    // TODO: Call API to create room
    await Future.delayed(const Duration(seconds: 2));

    return room;
  }

  // Generate random room code
  String _generateRoomCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    return List.generate(
      6,
      (index) =>
          chars[(DateTime.now().millisecondsSinceEpoch + index) % chars.length],
    ).join();
  }

  // Reset form
  void reset() {
    nameController.clear();
    descriptionController.clear();
    selectedSubjects.clear();
    scheduledTime = null;
    maxParticipants = 5;
    selectedPrivacy = RoomPrivacy.private;
    isUnlimited = false;
  }

  // Dispose controllers
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
  }
}
