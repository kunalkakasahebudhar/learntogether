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
        centerTitle: true,
        backgroundColor: const Color(0xFF6399FF),
        elevation: 0,
      ),
      body: Container(
        margin: const EdgeInsets.only(top: 10),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle('Room Name'),
              const SizedBox(height: 12),
              _buildFloatingInput(
                controller: _controller.nameController,
                hint: 'Flutter Beginners Study Room',
              ),
              const SizedBox(height: 24),

              _buildSectionTitle('Room Description'),
              const SizedBox(height: 12),
              _buildFloatingInput(
                controller: _controller.descriptionController,
                hint: 'Discuss topics, share notes, and learn together',
                maxLines: 3,
              ),
              const SizedBox(height: 24),

              _buildSectionTitle('Subject / Topic'),
              const SizedBox(height: 12),
              _buildSubjectChips(), // Kept as chips but maybe inside a container? No, chips are fine stand-alone
              const SizedBox(height: 16),
              _buildDateTimeSelector(),
              const SizedBox(height: 24),

              _buildSectionTitle('Maximum Participants'),
              const SizedBox(height: 12),
              _buildParticipantsSelector(),
              const SizedBox(height: 24),

              _buildSectionTitle('Room Privacy'),
              const SizedBox(height: 12),
              _buildPrivacyOptions(),
              const SizedBox(height: 32),

              if (_showSuccess) _buildSuccessMessage(),
              if (_showSuccess) const SizedBox(height: 20),

              _buildCreateButton(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: Theme.of(context).textTheme.titleLarge?.color,
      ),
    );
  }

  // New Floating Input Style
  Widget _buildFloatingInput({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6399FF).withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        style: GoogleFonts.poppins(
          fontSize: 14,
          color: Theme.of(context).textTheme.bodyLarge?.color,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.poppins(
            color: const Color(0xFFA0AEC0),
            fontSize: 14,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(20),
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
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected
                  ? Theme.of(context).cardColor
                  : Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected
                    ? const Color(0xFF6399FF)
                    : Colors.transparent,
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(
                    alpha: Theme.of(context).brightness == Brightness.dark
                        ? 0.2
                        : 0.05,
                  ),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              subject,
              style: GoogleFonts.poppins(
                color: isSelected
                    ? const Color(0xFF6399FF)
                    : const Color(0xFF718096),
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
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6399FF).withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Date & Time',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: Theme.of(context).textTheme.bodyLarge?.color,
              fontWeight: FontWeight.w500,
            ),
          ),
          Row(
            children: [
              Text(
                _controller.scheduledTime != null
                    ? '${_controller.scheduledTime!.hour}:${_controller.scheduledTime!.minute.toString().padLeft(2, '0')}'
                    : 'Set Time',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: const Color(0xFF718096),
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
                  color: Color(0xFF718096),
                ),
              ),
              if (_controller.scheduledTime != null) ...[
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () =>
                      setState(() => _controller.setScheduledTime(null)),
                  child: const Icon(
                    Icons.close,
                    size: 18,
                    color: Color(0xFF718096),
                  ),
                ),
              ],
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
              padding: const EdgeInsets.only(right: 12),
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _controller.setMaxParticipants(count);
                  });
                },
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF6399FF)
                        : Theme.of(context).cardColor,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: Theme.of(context).brightness == Brightness.dark
                              ? 0.3
                              : 0.1,
                        ),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      count.toString(),
                      style: GoogleFonts.poppins(
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFF718096),
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
          const SizedBox(width: 8),
          const Text(
            '—',
            style: TextStyle(color: Color(0xFFCBD5E0), fontSize: 20),
          ),
          const SizedBox(width: 16),
          GestureDetector(
            onTap: () {
              setState(() {
                _controller.toggleUnlimited();
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                color: _controller.isUnlimited
                    ? const Color(0xFF6399FF)
                    : Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(
                      alpha: Theme.of(context).brightness == Brightness.dark
                          ? 0.3
                          : 0.1,
                    ),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Text(
                'Unlimited',
                style: GoogleFonts.poppins(
                  color: _controller.isUnlimited
                      ? Colors.white
                      : const Color(0xFF718096),
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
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
        const SizedBox(height: 16),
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
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? const Color(0xFF6399FF) : Colors.transparent,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: Theme.of(context).brightness == Brightness.dark
                    ? 0.3
                    : 0.06,
              ),
              blurRadius: 20,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected
                  ? const Color(0xFF6399FF)
                  : const Color(0xFF718096),
              size: 24,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: RichText(
                text: TextSpan(
                  text: title,
                  style: GoogleFonts.poppins(
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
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
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: Color(0xFF6399FF),
                size: 20,
              ),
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
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: Color(0xFF6399FF),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Room created successfully',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                    fontSize: 15,
                  ),
                ),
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
    return SizedBox(
      width: double.infinity,
      height: 56, // Taller button
      child: ElevatedButton(
        onPressed: () async {
          final room = await _controller.createRoom();
          if (room != null) {
            if (mounted) {
              setState(() {
                _showSuccess = true;
              });
            }
            await Future.delayed(const Duration(seconds: 2));
            if (mounted) {
              Navigator.pop(context);
            }
          } else {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Please fill all required fields'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF6399FF),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          elevation: 8,
          shadowColor: const Color(0xFF6399FF).withValues(alpha: 0.4),
        ),
        child: Text(
          'Create Room',
          style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
