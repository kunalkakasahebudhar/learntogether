import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Add a user profile
  Future<void> createUserProfile(
    String uid,
    Map<String, dynamic> userData,
  ) async {
    try {
      await _db.collection('users').doc(uid).set(userData);
    } catch (e) {
      debugPrint("Firestore Error (Create User): $e");
      rethrow;
    }
  }

  // Get user profile
  Future<DocumentSnapshot> getUserProfile(String uid) async {
    return await _db.collection('users').doc(uid).get();
  }

  // Generic stream for a collection
  Stream<QuerySnapshot> streamCollection(String path) {
    return _db.collection(path).snapshots();
  }

  // Generic add to collection
  Future<DocumentReference> addDocument(
    String path,
    Map<String, dynamic> data,
  ) async {
    return await _db.collection(path).add(data);
  }
}
