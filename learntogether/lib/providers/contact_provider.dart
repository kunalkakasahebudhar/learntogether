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
    _listenToContacts();
  }

  void _listenToContacts() {
    _isLoading = true;
    notifyListeners();

    _db.collection('users').snapshots().listen((snapshot) {
      final currentUid = _auth.currentUser?.uid;
      _contacts = snapshot.docs.where((doc) => doc.id != currentUid).map((doc) {
        final data = doc.data();
        return Contact(
          id: doc.id,
          name: data['name'] ?? 'Student',
          avatar: data['avatar'] ?? '👨‍🎓',
          phoneNumber:
              data['email'] ??
              '', // Using email as identifier if phone is missing
          email: data['email'] ?? '',
          isOnline: data['isOnline'] ?? false,
          about: data['studyLevel'] ?? 'Student',
        );
      }).toList();

      _isLoading = false;
      notifyListeners();
    });
  }

  void searchContacts(String query) {
    _searchQuery = query;
    if (query.isEmpty) {
      _filteredContacts = [];
    } else {
      _filteredContacts = _contacts
          .where(
            (contact) =>
                contact.name.toLowerCase().contains(query.toLowerCase()) ||
                contact.email.toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
    }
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
