import 'package:flutter/material.dart';
import 'package:learntogether/models/user_profile.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:async';

class ProfileProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  UserProfile _userProfile = UserProfile(
    uid: '',
    name: 'Student',
    email: '',
    avatar: '👩‍🎓',
    studyLevel: 'Student',
    interestedSubjects: [],
  );

  bool _isLoading = false;
  StreamSubscription<DocumentSnapshot>? _profileSubscription;

  bool get isLoading => _isLoading;
  UserProfile get userProfile => _userProfile;

  ProfileProvider() {
    _listenToAuthChanges();
  }

  void _listenToAuthChanges() {
    _auth.authStateChanges().listen((user) {
      _profileSubscription?.cancel();
      if (user != null) {
        _listenToProfile(user.uid);
      } else {
        _resetProfile();
      }
    });
  }

  void _listenToProfile(String uid) {
    _isLoading = true;
    notifyListeners();

    _profileSubscription = _db.collection('users').doc(uid).snapshots().listen((
      snapshot,
    ) {
      if (snapshot.exists) {
        final data = snapshot.data()!;
        _userProfile = UserProfile.fromJson(data);
        _isLoading = false;
        notifyListeners();
      }
    });
  }

  void _resetProfile() {
    _userProfile = UserProfile(
      uid: '',
      name: 'Student',
      email: '',
      avatar: '👩‍🎓',
      studyLevel: 'Student',
      interestedSubjects: [],
    );
    _isLoading = false;
    notifyListeners();
  }

  // Available avatars
  static const List<String> girlAvatars = [
    '👩',
    '👧',
    '👱‍♀️',
    '👩‍🦰',
    '👩‍🦱',
    '👩‍🦳',
    '🧕',
    '👸',
    '🤴',
    '👩‍🎓',
    '👩‍💼',
    '👩‍🔬',
  ];

  static const List<String> boyAvatars = [
    '👨',
    '👦',
    '👱‍♂️',
    '👨‍🦰',
    '👨‍🦱',
    '👨‍🦳',
    '🧔',
    '🤴',
    '👨‍🎓',
    '👨‍💼',
    '👨‍🔬',
    '🧑‍💻',
  ];

  Future<void> updateProfileInFirestore(Map<String, dynamic> updates) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    try {
      await _db.collection('users').doc(uid).update(updates);
    } catch (e) {
      debugPrint("Error updating profile: $e");
    }
  }

  void updateAvatar(String avatar) {
    updateProfileInFirestore({'avatar': avatar});
  }

  void updateName(String name) {
    updateProfileInFirestore({'name': name});
  }

  void updateStudyLevel(String studyLevel) {
    updateProfileInFirestore({'studyLevel': studyLevel});
  }

  Stream<List<UserProfile>> get studyPartnersStream {
    return _db
        .collection('users')
        .where('isOnline', isEqualTo: true)
        .limit(10)
        .snapshots()
        .map((snapshot) {
          final currentUid = _auth.currentUser?.uid;
          return snapshot.docs.where((doc) => doc.id != currentUid).map((doc) {
            final data = doc.data();
            // Add the document ID as uid
            data['uid'] = doc.id;
            return UserProfile.fromJson(data);
          }).toList();
        });
  }

  Stream<List<UserProfile>> getOnlineFriendsStream(List<String> friendUids) {
    if (friendUids.isEmpty) return Stream.value([]);

    // Firestore whereIn has a limit of 30 items
    final List<String> limitedUids = friendUids.take(30).toList();

    return _db
        .collection('users')
        .where(FieldPath.documentId, whereIn: limitedUids)
        .where('isOnline', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data();
            data['uid'] = doc.id;
            return UserProfile.fromJson(data);
          }).toList();
        });
  }

  void addSubject(String subject) {
    final subjects = List<String>.from(_userProfile.interestedSubjects);
    if (!subjects.contains(subject)) {
      subjects.add(subject);
      updateProfileInFirestore({'interestedSubjects': subjects});
    }
  }

  Future<void> updateProfile({
    String? name,
    String? email,
    String? avatar,
    String? studyLevel,
    List<String>? interestedSubjects,
  }) async {
    final Map<String, dynamic> updates = {};
    if (name != null) updates['name'] = name;
    if (email != null) updates['email'] = email;
    if (avatar != null) updates['avatar'] = avatar;
    if (studyLevel != null) updates['studyLevel'] = studyLevel;
    if (interestedSubjects != null) {
      updates['interestedSubjects'] = interestedSubjects;
    }

    if (updates.isNotEmpty) {
      await updateProfileInFirestore(updates);
    }
  }

  void removeSubject(String subject) {
    final subjects = List<String>.from(_userProfile.interestedSubjects);
    subjects.remove(subject);
    updateProfileInFirestore({'interestedSubjects': subjects});
  }

  @override
  void dispose() {
    _profileSubscription?.cancel();
    super.dispose();
  }
}
