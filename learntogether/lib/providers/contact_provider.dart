import 'package:flutter/foundation.dart';
import 'package:learntogether/models/contact_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ContactProvider with ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<Contact> _contacts = [];
  List<Contact> _filteredContacts = [];
  String _searchQuery = '';
  bool _isLoading = false;

  List<Contact> get contacts =>
      _searchQuery.isEmpty ? _contacts : _filteredContacts;

  bool get isLoading => _isLoading;

  ContactProvider() {
    // We no longer listen to ALL users to avoid "dummy" lists
  }

  Future<Contact?> searchUserByEmail(String email) async {
    _isLoading = true;
    _searchQuery = email;
    notifyListeners();

    try {
      final snapshot = await _db
          .collection('users')
          .where('email', isEqualTo: email.trim())
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        final doc = snapshot.docs.first;
        final data = doc.data();

        // Skip searching for self
        if (doc.id == _auth.currentUser?.uid) return null;

        final contact = Contact(
          id: doc.id,
          name: data['name'] ?? 'Student',
          avatar: data['avatar'] ?? '👨‍🎓',
          phoneNumber: data['email'] ?? '',
          email: data['email'] ?? '',
          isOnline: data['isOnline'] ?? false,
          about: data['studyLevel'] ?? 'Student',
        );

        _filteredContacts = [contact];
        _isLoading = false;
        notifyListeners();
        return contact;
      } else {
        _filteredContacts = [];
        _isLoading = false;
        notifyListeners();
        return null;
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  void clearSearch() {
    _searchQuery = '';
    _filteredContacts = [];
    notifyListeners();
  }

  Contact? getContactById(String id) {
    try {
      return _contacts.firstWhere((contact) => contact.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<void> addContact(Contact contact) async {
    // In this app, "adding a contact" might mean starting a chat or following
    // For now, we'll just keep it local or you can implement a 'contacts' sub-collection
    _contacts.add(contact);
    notifyListeners();
  }

  void removeContact(String id) {
    _contacts.removeWhere((contact) => contact.id == id);
    notifyListeners();
  }
}
