import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class StudyRoom {
  final String id;
  final String title;
  final String description;
  final int friendsCount;
  final Color color;
  final String initial;
  final bool isLive;
  final DateTime? lastActive;

  StudyRoom({
    required this.id,
    required this.title,
    required this.description,
    required this.friendsCount,
    required this.color,
    required this.initial,
    this.isLive = false,
    this.lastActive,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'friendsCount': friendsCount,
      'colorValue': color.value,
      'initial': initial,
      'isLive': isLive,
      'lastActive': lastActive != null ? Timestamp.fromDate(lastActive!) : null,
    };
  }

  factory StudyRoom.fromJson(Map<String, dynamic> json, String id) {
    return StudyRoom(
      id: id,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      friendsCount: json['friendsCount'] ?? 0,
      color: Color(json['colorValue'] ?? Colors.blue.value),
      initial: json['initial'] ?? '',
      isLive: json['isLive'] ?? false,
      lastActive: (json['lastActive'] as Timestamp?)?.toDate(),
    );
  }
}

class StudyRoomProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<StudyRoom> _studyRooms = [];
  final List<StudyRoom> _savedRooms = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';

  List<StudyRoom> get studyRooms => _studyRooms;
  List<StudyRoom> get savedRooms => _savedRooms;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;

  List<StudyRoom> get filteredStudyRooms {
    if (_searchQuery.isEmpty) return _studyRooms;
    return _studyRooms.where((room) {
      return room.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          room.description.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  StudyRoomProvider() {
    _listenToStudyRooms();
  }

  Future<void> fetchStudyRooms() async {
    // Rooms are fetched via stream, so this is just a compatibility placeholder
  }

  void _listenToStudyRooms() {
    _db.collection('study_rooms').snapshots().listen((snapshot) {
      _studyRooms = snapshot.docs
          .map((doc) => StudyRoom.fromJson(doc.data(), doc.id))
          .toList();
      notifyListeners();
    });
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<bool> createStudyRoom({
    required String title,
    required String description,
    required Color color,
    required String initial,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final room = StudyRoom(
        id: '',
        title: title,
        description: description,
        friendsCount: 1,
        color: color,
        initial: initial,
        isLive: true,
        lastActive: DateTime.now(),
      );

      await _db.collection('study_rooms').add(room.toJson());
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to create room: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> joinStudyRoom(String roomId) async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) return false;

      await _db.collection('study_rooms').doc(roomId).update({
        'friendsCount': FieldValue.increment(1),
      });
      return true;
    } catch (e) {
      _errorMessage = 'Failed to join room: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  void toggleSaveRoom(StudyRoom room) {
    if (_savedRooms.any((r) => r.id == room.id)) {
      _savedRooms.removeWhere((r) => r.id == room.id);
    } else {
      _savedRooms.add(room);
    }
    notifyListeners();
  }

  bool isRoomSaved(String roomId) {
    return _savedRooms.any((r) => r.id == roomId);
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
