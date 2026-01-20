// ignore_for_file: prefer_final_fields

import 'package:flutter/foundation.dart';
import 'package:learntogether/models/contact_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ContactProvider with ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<Contact> _contacts = [];
  final Map<String, Contact> _contactCache = {};

  List<Contact> _filteredContacts = [];
  String _searchQuery = '';
  bool _isLoading = false;

  List<Contact> get contacts =>
      _searchQuery.isEmpty ? _contacts : _filteredContacts;

  bool get isLoading => _isLoading;

  ContactProvider() {
    // Explicit initialization for safety in JS environments
  }

  Future<void> searchUsersByEmails(String emailsInput) async {
    _isLoading = true;
    _searchQuery = emailsInput;
    notifyListeners();

    try {
      // Split emails by comma and trim whitespace
      final List<String> emailList = emailsInput
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      if (emailList.isEmpty) {
        _filteredContacts = [];
        _isLoading = false;
        notifyListeners();
        return;
      }

      // Firestore whereIn has a limit of 30 items
      final List<String> batchEmails = emailList.take(30).toList();

      final snapshot = await _db
          .collection('users')
          .where('email', whereIn: batchEmails)
          .get();

      final List<Contact> results = [];
      for (var doc in snapshot.docs) {
        final data = doc.data();
        if (doc.id == _auth.currentUser?.uid) continue;

        final contact = Contact(
          id: doc.id,
          name: data['name'] ?? 'Student',
          avatar: data['avatar'] ?? '👨‍🎓',
          phoneNumber: data['email'] ?? '',
          email: data['email'] ?? '',
          isOnline: data['isOnline'] ?? false,
          about: data['studyLevel'] ?? 'Student',
        );

        _contactCache[contact.id] = contact;
        results.add(contact);
      }

      _filteredContacts = results;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      debugPrint("Search error: $e");
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Contact?> searchUserByEmail(String email) async {
    await searchUsersByEmails(email);
    return _filteredContacts.isNotEmpty ? _filteredContacts.first : null;
  }

  void clearSearch() {
    _searchQuery = '';
    _filteredContacts = [];
    notifyListeners();
  }

  void addContactToCache(Contact contact) {
    _contactCache[contact.id] = contact;
  }

  Contact? getContactById(String id) {
    if (_contactCache.containsKey(id)) {
      return _contactCache[id];
    }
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
