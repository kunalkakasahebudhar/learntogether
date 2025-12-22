import 'package:flutter/material.dart';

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
}

class StudyRoomProvider extends ChangeNotifier {
  List<StudyRoom> _studyRooms = [];
  List<StudyRoom> _savedRooms = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';

  // Getters
  List<StudyRoom> get studyRooms => _studyRooms;
  List<StudyRoom> get savedRooms => _savedRooms;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;

  // Filtered study rooms based on search
  List<StudyRoom> get filteredStudyRooms {
    if (_searchQuery.isEmpty) return _studyRooms;
    return _studyRooms.where((room) {
      return room.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          room.description.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  StudyRoomProvider() {
    _loadInitialData();
  }

  // Load initial dummy data
  void _loadInitialData() {
    _studyRooms = [
      StudyRoom(
        id: '1',
        title: 'Maths Doubt Solvers Group',
        description: 'Ask doubts, solve together!',
        friendsCount: 18,
        color: Colors.orange.shade100,
        initial: 'M',
        isLive: true,
      ),
      StudyRoom(
        id: '2',
        title: 'Physics Enthusiasts',
        description: 'Discuss physics concepts',
        friendsCount: 24,
        color: Colors.blue.shade100,
        initial: 'P',
        isLive: true,
      ),
      StudyRoom(
        id: '3',
        title: 'Coding Club',
        description: 'Learn to code together',
        friendsCount: 50,
        color: Colors.purple.shade100,
        initial: 'C',
        isLive: false,
      ),
    ];
  }

  // Set search query
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  // Fetch study rooms from API
  Future<void> fetchStudyRooms() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // TODO: Implement actual API call
      await Future.delayed(const Duration(seconds: 1));
      // Data is already loaded in _loadInitialData
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load study rooms: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Create new study room
  Future<bool> createStudyRoom({
    required String title,
    required String description,
    required Color color,
    required String initial,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      // TODO: Implement actual API call
      await Future.delayed(const Duration(seconds: 1));

      final newRoom = StudyRoom(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        description: description,
        friendsCount: 1,
        color: color,
        initial: initial,
        isLive: true,
      );

      _studyRooms.insert(0, newRoom);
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

  // Join study room
  Future<bool> joinStudyRoom(String roomId) async {
    try {
      // TODO: Implement actual API call
      await Future.delayed(const Duration(milliseconds: 500));

      final room = _studyRooms.firstWhere((r) => r.id == roomId);
      // Update friends count (in real app, this would come from API)
      final index = _studyRooms.indexOf(room);
      _studyRooms[index] = StudyRoom(
        id: room.id,
        title: room.title,
        description: room.description,
        friendsCount: room.friendsCount + 1,
        color: room.color,
        initial: room.initial,
        isLive: room.isLive,
      );

      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to join room: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  // Save/Unsave room
  void toggleSaveRoom(StudyRoom room) {
    if (_savedRooms.any((r) => r.id == room.id)) {
      _savedRooms.removeWhere((r) => r.id == room.id);
    } else {
      _savedRooms.add(room);
    }
    notifyListeners();
  }

  // Check if room is saved
  bool isRoomSaved(String roomId) {
    return _savedRooms.any((r) => r.id == roomId);
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
