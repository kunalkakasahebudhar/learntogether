import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:learntogether/providers/contact_provider.dart';
import 'package:learntogether/providers/message_provider.dart';
import 'package:learntogether/models/contact_model.dart';
import 'package:learntogether/screens/messages/chat_detail_screen.dart';
import 'package:learntogether/shared/widgets/animated_widgets.dart';

class SelectContactScreen extends StatefulWidget {
  final bool isForGroup;
  final List<String>? selectedContactIds;

  const SelectContactScreen({
    super.key,
    this.isForGroup = false,
    this.selectedContactIds,
  });

  @override
  State<SelectContactScreen> createState() => _SelectContactScreenState();
}

class _SelectContactScreenState extends State<SelectContactScreen> {
  final Set<String> _selectedContacts = {};
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.selectedContactIds != null) {
      _selectedContacts.addAll(widget.selectedContactIds!);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildSearchBar(),
          if (widget.isForGroup && _selectedContacts.isNotEmpty)
            _buildSelectedContactsChips(),
          Expanded(
            child: Consumer<ContactProvider>(
              builder: (context, contactProvider, child) {
                final contacts = contactProvider.contacts;

                return ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  itemCount: contacts.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return _buildNewContactTile();
                    }

                    final contact = contacts[index - 1];
                    return StaggeredListAnimation(
                      index: index,
                      child: _buildContactTile(contact),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: widget.isForGroup && _selectedContacts.isNotEmpty
          ? FloatingActionButton(
              onPressed: () {
                HapticFeedback.mediumImpact();
                Navigator.pop(context, _selectedContacts.toList());
              },
              backgroundColor: const Color(0xFF6B5FFF),
              child: const Icon(Icons.arrow_forward, color: Colors.white),
            )
          : null,
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      elevation: 0,
      backgroundColor: const Color(0xFF6B5FFF),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.isForGroup ? 'Add Group Members' : 'Select Contact',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          if (widget.isForGroup && _selectedContacts.isNotEmpty)
            Text(
              '${_selectedContacts.length} selected',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: Colors.white.withValues(alpha: 0.8),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      color: const Color(0xFF6B5FFF),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              Icons.search,
              color: Colors.white.withValues(alpha: 0.8),
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _searchController,
                onChanged: (value) {
                  context.read<ContactProvider>().searchContacts(value);
                },
                style: GoogleFonts.poppins(color: Colors.white, fontSize: 15),
                decoration: InputDecoration(
                  hintText: 'Search contacts...',
                  hintStyle: GoogleFonts.poppins(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 15,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  fillColor: Colors.transparent,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectedContactsChips() {
    return Container(
      height: 80,
      color: Theme.of(context).cardColor,
      child: Consumer<ContactProvider>(
        builder: (context, contactProvider, child) {
          return ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            itemCount: _selectedContacts.length,
            itemBuilder: (context, index) {
              final contactId = _selectedContacts.elementAt(index);
              final contact = contactProvider.getContactById(contactId);

              if (contact == null) return const SizedBox();

              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Column(
                  children: [
                    Stack(
                      children: [
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: Theme.of(
                              context,
                            ).dividerColor.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              contact.avatar,
                              style: const TextStyle(fontSize: 24),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 0,
                          top: 0,
                          child: GestureDetector(
                            onTap: () {
                              HapticFeedback.lightImpact();
                              setState(() {
                                _selectedContacts.remove(contactId);
                              });
                            },
                            child: Container(
                              width: 20,
                              height: 20,
                              decoration: const BoxDecoration(
                                color: Color(0xFF6B5FFF),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close,
                                size: 14,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildNewContactTile() {
    return Container(
      color: Theme.of(context).cardColor,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 50,
          height: 50,
          decoration: const BoxDecoration(
            color: Color(0xFF6B5FFF),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.person_add, color: Colors.white, size: 24),
        ),
        title: Text(
          'New Contact',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Theme.of(context).textTheme.bodyLarge?.color,
          ),
        ),
        subtitle: Text(
          'Add a new contact',
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: Theme.of(context).textTheme.bodySmall?.color,
          ),
        ),
        onTap: () {
          HapticFeedback.lightImpact();
          _showAddContactDialog();
        },
      ),
    );
  }

  Widget _buildContactTile(Contact contact) {
    final isSelected = _selectedContacts.contains(contact.id);

    return Container(
      color: Theme.of(context).cardColor,
      margin: const EdgeInsets.only(bottom: 1),
      child: ListTile(
        leading: Stack(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  contact.avatar,
                  style: const TextStyle(fontSize: 24),
                ),
              ),
            ),
            if (contact.isOnline)
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: const Color(0xFF4CAF50),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Theme.of(context).cardColor,
                      width: 2,
                    ),
                  ),
                ),
              ),
          ],
        ),
        title: Text(
          contact.name,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Theme.of(context).textTheme.bodyLarge?.color,
          ),
        ),
        subtitle: Text(
          contact.about ?? contact.phoneNumber,
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: Theme.of(context).textTheme.bodySmall?.color,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: widget.isForGroup
            ? Checkbox(
                value: isSelected,
                onChanged: (value) {
                  HapticFeedback.lightImpact();
                  setState(() {
                    if (value == true) {
                      _selectedContacts.add(contact.id);
                    } else {
                      _selectedContacts.remove(contact.id);
                    }
                  });
                },
                activeColor: const Color(0xFF6B5FFF),
              )
            : null,
        onTap: () {
          HapticFeedback.mediumImpact();
          if (widget.isForGroup) {
            setState(() {
              if (isSelected) {
                _selectedContacts.remove(contact.id);
              } else {
                _selectedContacts.add(contact.id);
              }
            });
          } else {
            final uid = FirebaseAuth.instance.currentUser?.uid;
            if (uid != null) {
              final List<String> ids = [uid, contact.id];
              ids.sort();
              final combinedChatId = ids.join('_');

              // Create or update the direct chat in MessageProvider
              context.read<MessageProvider>().createOrUpdateDirectChat(
                chatId: contact.id,
                senderName: contact.name,
                senderAvatar: contact.avatar,
                lastMessage: 'Tap to start chatting',
                isOnline: contact.isOnline,
                unreadCount: 0,
              );

              // Switch to Direct Chats tab
              context.read<MessageProvider>().setDirectChatsSelected(true);

              // Navigate back and then to chat screen
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ChatDetailScreen(
                    chatId: combinedChatId,
                    chatName: contact.name,
                    chatAvatar: contact.avatar,
                    isOnline: contact.isOnline,
                    isGroup: false,
                  ),
                ),
              );
            }
          }
        },
      ),
    );
  }

  void _showAddContactDialog() {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Add New Contact',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: Theme.of(context).textTheme.titleLarge?.color,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              style: GoogleFonts.poppins(
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
              decoration: InputDecoration(
                labelText: 'Name',
                labelStyle: GoogleFonts.poppins(
                  color: Theme.of(context).textTheme.bodySmall?.color,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: phoneController,
              style: GoogleFonts.poppins(
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
              decoration: InputDecoration(
                labelText: 'Phone Number',
                labelStyle: GoogleFonts.poppins(
                  color: Theme.of(context).textTheme.bodySmall?.color,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              keyboardType: TextInputType.phone,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty &&
                  phoneController.text.isNotEmpty) {
                final avatars = [
                  '👤',
                  '🧑',
                  '👱',
                  '👨',
                  '👩',
                  '🤖',
                  '🐱',
                  '🐶',
                ];
                final newContact = Contact(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  name: nameController.text.trim(),
                  phoneNumber: phoneController.text.trim(),
                  avatar: (avatars..shuffle()).first,
                  email:
                      '${nameController.text.trim().toLowerCase().replaceAll(' ', '.')}@example.com',
                  isOnline: false,
                  about: 'Available',
                );

                context.read<ContactProvider>().addContact(newContact);
                Navigator.pop(context);

                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Contact "${newContact.name}" added successfully! 🎉',
                        style: GoogleFonts.poppins(),
                      ),
                      backgroundColor: const Color(0xFF4CAF50),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6B5FFF),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text('Add', style: GoogleFonts.poppins(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
