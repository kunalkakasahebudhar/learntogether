import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:learntogether/providers/contact_provider.dart';
import 'package:learntogether/providers/message_provider.dart';
import 'package:learntogether/models/group_chat_model.dart';
import 'package:learntogether/screens/messages/select_contact_screen.dart';
import 'package:learntogether/screens/messages/chat_detail_screen.dart';

class CreateGroupScreen extends StatefulWidget {
  final List<String> selectedContactIds;

  const CreateGroupScreen({super.key, required this.selectedContactIds});

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  final TextEditingController _groupNameController = TextEditingController();
  String _selectedIcon = '👥';

  final List<String> _groupIcons = [
    '👥',
    '📚',
    '🎓',
    '💼',
    '🏫',
    '🔬',
    '🎨',
    '⚽',
    '🎮',
    '🎵',
    '📱',
    '💻',
    '🌟',
    '🚀',
    '🎯',
    '💡',
  ];

  @override
  void dispose() {
    _groupNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildGroupHeader(),
          const SizedBox(height: 20),
          _buildGroupMembers(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _createGroup,
        backgroundColor: const Color(0xFF6B5FFF),
        child: const Icon(Icons.check, color: Colors.white),
      ),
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
      title: Text(
        'New Group',
        style: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).cardColor,
        ),
      ),
    );
  }

  Widget _buildGroupHeader() {
    return Container(
      color: Theme.of(context).cardColor,
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          GestureDetector(
            onTap: _showIconPicker,
            child: Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: Theme.of(context).dividerColor.withOpacity(0.1),
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFF6B5FFF).withOpacity(0.3),
                  width: 2,
                ),
              ),
              child: Center(
                child: Text(
                  _selectedIcon,
                  style: const TextStyle(fontSize: 36),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: TextField(
              controller: _groupNameController,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
              decoration: InputDecoration(
                hintText: 'Group name',
                hintStyle: GoogleFonts.poppins(color: const Color(0xFF9CA3AF)),
                border: UnderlineInputBorder(
                  borderSide: BorderSide(
                    color: const Color(0xFF6B5FFF).withOpacity(0.3),
                  ),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(
                    color: Theme.of(context).cardColor,
                    width: 2,
                  ),
                ),
              ),
              maxLength: 25,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupMembers() {
    return Expanded(
      child: Container(
        color: Theme.of(context).cardColor,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Members: ${widget.selectedContactIds.length}',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF6B5FFF),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _addMoreMembers,
                    icon: const Icon(
                      Icons.person_add,
                      size: 18,
                      color: Color(0xFF6B5FFF),
                    ),
                    label: Text(
                      'Add',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: const Color(0xFF6B5FFF),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: Consumer<ContactProvider>(
                builder: (context, contactProvider, child) {
                  return ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    itemCount: widget.selectedContactIds.length,
                    itemBuilder: (context, index) {
                      final contactId = widget.selectedContactIds[index];
                      final contact = contactProvider.getContactById(contactId);

                      if (contact == null) return const SizedBox();

                      return ListTile(
                        leading: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: Theme.of(
                              context,
                            ).dividerColor.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              contact.avatar,
                              style: const TextStyle(fontSize: 24),
                            ),
                          ),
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
                            color: const Color(0xFF9CA3AF),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.close,
                            color: Color(0xFF9CA3AF),
                          ),
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            setState(() {
                              widget.selectedContactIds.removeAt(index);
                            });
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showIconPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(context).dividerColor.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Choose Group Icon',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).textTheme.titleLarge?.color,
              ),
            ),
            const SizedBox(height: 20),
            GridView.builder(
              shrinkWrap: true,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
              ),
              itemCount: _groupIcons.length,
              itemBuilder: (context, index) {
                final icon = _groupIcons[index];
                final isSelected = icon == _selectedIcon;

                return GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    setState(() {
                      _selectedIcon = icon;
                    });
                    Navigator.pop(context);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF6B5FFF).withValues(alpha: 0.1)
                          : Theme.of(
                              context,
                            ).dividerColor.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF6B5FFF)
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: Text(icon, style: const TextStyle(fontSize: 32)),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _addMoreMembers() async {
    HapticFeedback.lightImpact();
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SelectContactScreen(
          isForGroup: true,
          selectedContactIds: widget.selectedContactIds,
        ),
      ),
    );

    if (result != null && result is List<String>) {
      setState(() {
        widget.selectedContactIds.clear();
        widget.selectedContactIds.addAll(result);
      });
    }
  }

  void _createGroup() {
    if (_groupNameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please enter a group name',
            style: GoogleFonts.poppins(),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (widget.selectedContactIds.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please add at least 2 members',
            style: GoogleFonts.poppins(),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    HapticFeedback.mediumImpact();

    // Create the group
    final newGroup = GroupChat(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: _groupNameController.text.trim(),
      icon: Icons.group, // This will be replaced with proper icon handling
      iconColor: const Color(0xFF6B5FFF),
      lastMessage: 'Group created',
      lastMessageSender: 'You',
      timestamp: DateTime.now(),
      memberCount: widget.selectedContactIds.length + 1, // +1 for current user
      unreadCount: 0,
    );

    // Add group to provider
    context.read<MessageProvider>().addGroupChat(newGroup);

    // Ensure Groups tab is selected
    context.read<MessageProvider>().setDirectChatsSelected(false);

    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Group "${newGroup.name}" created successfully! 🎉',
          style: GoogleFonts.poppins(),
        ),
        backgroundColor: const Color(0xFF4CAF50),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );

    // Store navigator reference before popping
    final navigator = Navigator.of(context);

    // Pop back to Messages screen
    navigator.pop(); // Pop CreateGroupScreen
    navigator.pop(); // Pop SelectContactScreen

    // Navigate to chat screen using the stored navigator
    navigator.push(
      MaterialPageRoute(
        builder: (context) => ChatDetailScreen(
          chatId: newGroup.id,
          chatName: newGroup.name,
          chatAvatar: _selectedIcon,
          isOnline: false,
          isGroup: true,
        ),
      ),
    );
  }
}
