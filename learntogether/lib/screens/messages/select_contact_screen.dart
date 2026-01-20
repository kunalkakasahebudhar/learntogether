import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:learntogether/providers/contact_provider.dart';
import 'package:learntogether/providers/message_provider.dart';
import 'package:learntogether/models/contact_model.dart';
import 'package:learntogether/models/message_model.dart';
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

                if (contactProvider.isLoading) {
                  return const Center(
                    child: CircularProgressIndicator(color: Color(0xFF6B5FFF)),
                  );
                }

                return Consumer<MessageProvider>(
                  builder: (context, messageProvider, child) {
                    final chatMessages = messageProvider.messages;
                    final query = _searchController.text.toLowerCase();

                    // If we are selecting for group, we ONLY show existing contacts
                    if (widget.isForGroup) {
                      final filteredChats = chatMessages.where((chat) {
                        return chat.senderName.toLowerCase().contains(query);
                      }).toList();

                      if (filteredChats.isEmpty) {
                        return _buildEmptyState(
                          'No contacts found',
                          'Try a different name or add them to chat first',
                          Icons.person_off,
                        );
                      }

                      return _buildContactListSection(
                        'Select from your contacts',
                        filteredChats,
                      );
                    }

                    // If not for group, and search is empty, show existing contacts as suggestions
                    if (query.isEmpty) {
                      if (chatMessages.isEmpty) {
                        return _buildEmptyState(
                          'Invite someone to chat!',
                          'Search by email(s) to connect with students\nSeparate with commas to add multiple',
                          Icons.person_search,
                        );
                      }

                      return _buildContactListSection(
                        'Your Contacts',
                        chatMessages,
                      );
                    }

                    // If global search results exist (for new chats)
                    if (contacts.isNotEmpty) {
                      return _buildContactListSection(
                        'Search Results',
                        contacts
                            .map(
                              (c) => Message(
                                id: c.id,
                                senderId: c.id,
                                senderName: c.name,
                                senderAvatar: c.avatar,
                                lastMessage: '',
                                timestamp: DateTime.now(),
                                isOnline: c.isOnline,
                              ),
                            )
                            .toList(),
                      );
                    }

                    // No results in global search
                    return _buildEmptyState(
                      'Student Not Found',
                      'Make sure the email is correct',
                      Icons.search_off,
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

  Widget _buildEmptyState(String title, String subtitle, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 80, color: Colors.grey.withValues(alpha: 0.3)),
          const SizedBox(height: 16),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              subtitle,
              style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactListSection(String title, List<Message> list) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF6B5FFF),
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            physics: const BouncingScrollPhysics(),
            itemCount: list.length,
            itemBuilder: (context, index) {
              final chat = list[index];
              final contact = Contact(
                id: chat.senderId,
                name: chat.senderName,
                avatar: chat.senderAvatar,
                phoneNumber: '',
                email: '',
                isOnline: chat.isOnline,
              );

              // Seed the cache so chips can find the info
              context.read<ContactProvider>().addContactToCache(contact);

              return StaggeredListAnimation(
                index: index,
                child: _buildContactTile(contact),
              );
            },
          ),
        ),
      ],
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
                textInputAction: TextInputAction.search,
                onSubmitted: (value) {
                  if (value.isNotEmpty && !widget.isForGroup) {
                    context.read<ContactProvider>().searchUsersByEmails(value);
                  }
                },
                onChanged: (value) {
                  setState(() {}); // Trigger local filtering
                },
                style: GoogleFonts.poppins(color: Colors.white, fontSize: 15),
                decoration: InputDecoration(
                  hintText: widget.isForGroup
                      ? 'Search in contacts...'
                      : 'Enter emails (comma separated)...',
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
            if (_searchController.text.isNotEmpty)
              GestureDetector(
                onTap: () {
                  _searchController.clear();
                  context.read<ContactProvider>().clearSearch();
                  setState(() {});
                },
                child: const Icon(Icons.close, color: Colors.white, size: 20),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectedContactsChips() {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border(
          bottom: BorderSide(color: Theme.of(context).dividerColor, width: 0.5),
        ),
      ),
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
          contact.about ?? 'Student',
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

              context.read<MessageProvider>().createOrUpdateDirectChat(
                chatId: contact.id,
                senderName: contact.name,
                senderAvatar: contact.avatar,
                lastMessage: 'Tap to start chatting',
                isOnline: contact.isOnline,
                unreadCount: 0,
              );

              context.read<MessageProvider>().setDirectChatsSelected(true);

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
}
