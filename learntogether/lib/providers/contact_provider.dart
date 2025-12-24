import 'package:flutter/foundation.dart';
import 'package:learntogether/models/contact_model.dart';

class ContactProvider with ChangeNotifier {
  final List<Contact> _contacts = [];
  List<Contact> _filteredContacts = [];
  String _searchQuery = '';

  List<Contact> get contacts =>
      _searchQuery.isEmpty ? _contacts : _filteredContacts;

  ContactProvider() {
    _loadMockContacts();
  }

  void _loadMockContacts() {
    _contacts.addAll([
      Contact(
        id: '1',
        name: 'Sarah Wilson',
        avatar: '👩',
        phoneNumber: '+1 234 567 8901',
        email: 'sarah.wilson@example.com',
        isOnline: true,
        about: 'Passionate learner | Love to study together 📚',
      ),
      Contact(
        id: '2',
        name: 'John Smith',
        avatar: '👨',
        phoneNumber: '+1 234 567 8902',
        email: 'john.smith@example.com',
        isOnline: false,
        lastSeen: '2 hours ago',
        about: 'Computer Science Student',
      ),
      Contact(
        id: '3',
        name: 'Emma Davis',
        avatar: '👧',
        phoneNumber: '+1 234 567 8903',
        email: 'emma.davis@example.com',
        isOnline: true,
        about: 'Math enthusiast 🔢',
      ),
      Contact(
        id: '4',
        name: 'Michael Brown',
        avatar: '🧑',
        phoneNumber: '+1 234 567 8904',
        email: 'michael.brown@example.com',
        isOnline: false,
        lastSeen: 'yesterday',
        about: 'Engineering student',
      ),
      Contact(
        id: '5',
        name: 'Lisa Anderson',
        avatar: '👩‍🦰',
        phoneNumber: '+1 234 567 8905',
        email: 'lisa.anderson@example.com',
        isOnline: true,
        about: 'Biology major 🧬',
      ),
      Contact(
        id: '6',
        name: 'David Lee',
        avatar: '👨‍💼',
        phoneNumber: '+1 234 567 8906',
        email: 'david.lee@example.com',
        isOnline: false,
        lastSeen: '5 minutes ago',
        about: 'Physics lover ⚛️',
      ),
      Contact(
        id: '7',
        name: 'Sophie Taylor',
        avatar: '👩‍🎓',
        phoneNumber: '+1 234 567 8907',
        email: 'sophie.taylor@example.com',
        isOnline: true,
        about: 'Chemistry student 🧪',
      ),
      Contact(
        id: '8',
        name: 'James Wilson',
        avatar: '👨‍🔬',
        phoneNumber: '+1 234 567 8908',
        email: 'james.wilson@example.com',
        isOnline: false,
        lastSeen: '1 hour ago',
        about: 'Research enthusiast',
      ),
    ]);
    notifyListeners();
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
                contact.phoneNumber.contains(query),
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

  void addContact(Contact contact) {
    _contacts.add(contact);
    notifyListeners();
  }

  void removeContact(String id) {
    _contacts.removeWhere((contact) => contact.id == id);
    notifyListeners();
  }
}
