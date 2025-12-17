import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:learntogether/models/study_room_model.dart';
import 'package:learntogether/screens/study/create_room/controllers/create_room_controller.dart';

class CreateRoomScreen extends StatefulWidget {
  const CreateRoomScreen({super.key});

  @override
  State<CreateRoomScreen> createState() => _CreateRoomScreenState();
}

class _CreateRoomScreenState extends State<CreateRoomScreen> {
  final CreateRoomController _controller = CreateRoomController();
  bool _showSuccess = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF6399FF),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Create Room',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: 20,
          ),
        ),
        backgroundColor: const Color(0xFF6399FF),
        elevation: 0,
      ),
      body: Container(
        margin: const EdgeInsets.only(top: 10),
        decoration: const BoxDecoration(
          color: Color(0xFFF5F7FA),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Room Name Card
              _buildCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLabel('Room Name'),
                    const SizedBox(height: 12),
                    _buildInputField(
                      controller: _controller.nameController,
                      hint: 'Flutter Beginners Study Room',
                      showSearch: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Room Description Card
              _buildCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLabel('Room Description'),
                    const SizedBox(height: 12),
                    _buildInputField(
                      controller: _controller.descriptionController,
                      hint: 'Discuss topics, share notes, and learn together',
                      maxLines: 3,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Subject/Topic Card
              _buildCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLabel('Subject / Topic'),
                    const SizedBox(height: 12),
                    _buildSubjectChips(),
                    const SizedBox(height: 16),
                    _buildDateTimeSelector(),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Maximum Participants Card
              _buildCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLabel('Maximum Participants'),
                    const SizedBox(height: 12),
                    _buildParticipantsSelector(),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Room Privacy Card
              _buildCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLabel('Room Privacy'),
                    const SizedBox(height: 12),
                    _buildPrivacyOptions(),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Success Message
              if (_showSuccess) _buildSuccessMessage(),
              if (_showSuccess) const SizedBox(height: 20),

              // Create Button
              _buildCreateButton(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF2D3748),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    bool showSearch = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF7FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        style: GoogleFonts.poppins(
          fontSize: 14,
          color: const Color(0xFF2D3748),
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.poppins(
            color: const Color(0xFFA0AEC0),
            fontSize: 14,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          suffixIcon: showSearch
              ? const Icon(Icons.search, color: Color(0xFFA0AEC0), size: 20)
              : null,
        ),
      ),
    );
  }

  Widget _buildSubjectChips() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: _controller.availableSubjects.map((subject) {
        final isSelected = _controller.selectedSubjects.contains(subject);
        return GestureDetector(
          onTap: () {
            setState(() {
              _controller.toggleSubject(subject);
            });
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color(0xFFE2E8F0)
                  : const Color(0xFFF7FAFC),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isSelected
                    ? const Color(0xFFCBD5E0)
                    : const Color(0xFFE2E8F0),
              ),
            ),
            child: Text(
              subject,
              style: GoogleFonts.poppins(
                color: const Color(0xFF4A5568),
                fontWeight: FontWeight.w500,
                fontSize: 13,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDateTimeSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Date & Time',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: const Color(0xFF2D3748),
              fontWeight: FontWeight.w500,
            ),
          ),
          Row(
            children: [
              Text(
                _controller.scheduledTime != null
                    ? '${_controller.scheduledTime!.hour}:${_controller.scheduledTime!.minute.toString().padLeft(2, '0')}'
                    : 'Opti0rom',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: const Color(0xFFA0AEC0),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () async {
                  final time = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.now(),
                  );
                  if (time != null) {
                    setState(() {
                      _controller.setScheduledTime(
                        DateTime.now().copyWith(
                          hour: time.hour,
                          minute: time.minute,
                        ),
                      );
                    });
                  }
                },
                child: const Icon(
                  Icons.keyboard_arrow_down,
                  color: Color(0xFFA0AEC0),
                  size: 20,
                ),
              ),
              const SizedBox(width: 4),
              GestureDetector(
                onTap: () {
                  setState(() {
                    _controller.setScheduledTime(null);
                  });
                },
                child: const Icon(
                  Icons.close,
                  color: Color(0xFFA0AEC0),
                  size: 16,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildParticipantsSelector() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          ..._controller.participantOptions.map((count) {
            final isSelected =
                _controller.maxParticipants == count &&
                !_controller.isUnlimited;
            return Padding(
              padding: const EdgeInsets.only(right: 14),
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _controller.setMaxParticipants(count);
                  });
                },
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF6399FF)
                        : const Color(0xFFF7FAFC),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF6399FF)
                          : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      count.toString(),
                      style: GoogleFonts.poppins(
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFF4A5568),
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              '—',
              style: TextStyle(color: Color(0xFFA0AEC0), fontSize: 18),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: () {
              setState(() {
                _controller.toggleUnlimited();
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              decoration: BoxDecoration(
                color: _controller.isUnlimited
                    ? const Color(0xFF6399FF)
                    : const Color(0xFFF7FAFC),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: _controller.isUnlimited
                      ? const Color(0xFF6399FF)
                      : const Color(0xFFE2E8F0),
                ),
              ),
              child: Text(
                'Unlimited',
                style: GoogleFonts.poppins(
                  color: _controller.isUnlimited
                      ? Colors.white
                      : const Color(0xFF4A5568),
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrivacyOptions() {
    return Column(
      children: [
        _buildPrivacyOption(
          icon: Icons.lock_outline,
          title: 'Private',
          subtitle: '(room code required)',
          privacy: RoomPrivacy.private,
        ),
        const SizedBox(height: 12),
        _buildPrivacyOption(
          icon: Icons.group_outlined,
          title: 'Invite Only',
          subtitle: '',
          privacy: RoomPrivacy.inviteOnly,
        ),
      ],
    );
  }

  Widget _buildPrivacyOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required RoomPrivacy privacy,
  }) {
    final isSelected = _controller.selectedPrivacy == privacy;
    return GestureDetector(
      onTap: () {
        setState(() {
          _controller.setPrivacy(privacy);
        });
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFF7FAFC),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF6399FF)
                : const Color(0xFFE2E8F0),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected
                  ? const Color(0xFF6399FF)
                  : const Color(0xFF718096),
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: RichText(
                text: TextSpan(
                  text: title,
                  style: GoogleFonts.poppins(
                    color: const Color(0xFF2D3748),
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                  children: subtitle.isNotEmpty
                      ? [
                          TextSpan(
                            text: ' $subtitle',
                            style: GoogleFonts.poppins(
                              color: const Color(0xFF718096),
                              fontWeight: FontWeight.normal,
                              fontSize: 13,
                            ),
                          ),
                        ]
                      : [],
                ),
              ),
            ),
            Icon(Icons.chevron_right, color: const Color(0xFFA0AEC0), size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccessMessage() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFD4F4DD),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: const BoxDecoration(
              color: Color(0xFF6399FF),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Room created successfully',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF2D3748),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'You can now invite members or start studying',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: const Color(0xFF4A5568),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCreateButton() {
    return Container(
      width: double.infinity,
      height: 52,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          colors: [Color(0xFF6399FF), Color(0xFF5B8DEE)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6399FF).withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: () async {
          final room = await _controller.createRoom();
          if (room != null) {
            setState(() {
              _showSuccess = true;
            });
            await Future.delayed(const Duration(seconds: 2));
            if (mounted) {
              Navigator.pop(context);
            }
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Please fill all required fields'),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
          elevation: 0,
        ),
        child: Text(
          'Create Room',
          style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
