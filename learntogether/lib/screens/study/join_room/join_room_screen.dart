import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:learntogether/screens/study/join_room/controllers/join_room_controller.dart';

class JoinRoomScreen extends StatefulWidget {
  const JoinRoomScreen({super.key});

  @override
  State<JoinRoomScreen> createState() => _JoinRoomScreenState();
}

class _JoinRoomScreenState extends State<JoinRoomScreen> {
  final JoinRoomController _controller = JoinRoomController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadRooms();
  }

  Future<void> _loadRooms() async {
    setState(() => _isLoading = true);
    await _controller.fetchAvailableRooms();
    setState(() => _isLoading = false);
  }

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
          'Join Room',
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
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Room Code Input (Floating Card Look)
              Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: Theme.of(context).brightness == Brightness.dark
                            ? 0.3
                            : 0.08,
                      ),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _controller.roomCodeController,
                  textAlign: TextAlign.start,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Enter Room Code',
                    hintStyle: GoogleFonts.poppins(
                      color: const Color(0xFFA0AEC0),
                      fontSize: 15,
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    fillColor: Colors.transparent,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 20,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Ask the admin for the room code',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: const Color(0xFF718096),
                ),
              ),
              const SizedBox(height: 32),

              // Join Button (Pill Style)
              _buildJoinButton(),

              const SizedBox(height: 40),

              // Divider
              Row(
                children: [
                  Expanded(
                    child: Container(height: 1, color: const Color(0xFFE2E8F0)),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'OR',
                      style: GoogleFonts.poppins(
                        color: const Color(0xFFA0AEC0),
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(height: 1, color: const Color(0xFFE2E8F0)),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Available Rooms Header
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Available Rooms',
                  style: GoogleFonts.poppins(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).textTheme.titleLarge?.color,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              if (_isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(40),
                    child: CircularProgressIndicator(color: Color(0xFF6399FF)),
                  ),
                )
              else if (_controller.availableRooms.isEmpty)
                _buildEmptyState()
              else
                ..._controller.availableRooms.map((room) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _buildRoomCard(room),
                  );
                }),

              const SizedBox(height: 40),
              // Bottom Mock State
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.search_off_rounded,
                    size: 20,
                    color: const Color(0xFFA0AEC0),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'No public rooms available right now',
                    style: GoogleFonts.poppins(
                      color: const Color(0xFFA0AEC0),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildJoinButton() {
    return Container(
      width: 200,
      height: 52,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        color: const Color(0xFF6399FF),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6399FF).withValues(alpha: 0.4),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: () async {
          final code = _controller.roomCodeController.text;
          if (code.isNotEmpty) {
            setState(() => _isLoading = true);
            final success = await _controller.joinRoomByCode(code);
            if (mounted) {
              setState(() => _isLoading = false);
            }

            if (success && mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Joined room successfully!'),
                  backgroundColor: Colors.green,
                ),
              );
              Navigator.pop(context);
            }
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
        child: _isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Text(
                'Join Room',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }

  Widget _buildRoomCard(room) {
    // Colors matching the image style
    final subjectsString = room.subjects.join(', ');
    final isMath = subjectsString.toLowerCase().contains('math');
    final isFlutter = subjectsString.toLowerCase().contains('flutter');

    final Color iconBgColor = isMath
        ? const Color(0xFF48BB78).withValues(alpha: 0.12) // Green tint
        : (isFlutter
              ? const Color(0xFF4299E1).withValues(alpha: 0.12)
              : const Color(
                  0xFF48BB78,
                ).withValues(alpha: 0.12)); // Default to green tint like Pi

    final Color iconColor = isMath
        ? const Color(0xFF48BB78) // Green
        : (isFlutter ? const Color(0xFF4299E1) : const Color(0xFF48BB78));

    final IconData iconData = isMath
        ? Icons.calculate
        : (isFlutter ? Icons.code : Icons.gesture); // Mock icons

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: Theme.of(context).brightness == Brightness.dark
                  ? 0.3
                  : 0.06,
            ),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: iconBgColor,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(iconData, color: iconColor, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  room.name,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${room.subjects.join(', ')}, 5 Active',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: const Color(0xFFA0AEC0),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            height: 34,
            width: 70,
            child: ElevatedButton(
              onPressed: () async {
                setState(() => _isLoading = true);
                final success = await _controller.joinRoomById(room.id);
                if (mounted) {
                  setState(() => _isLoading = false);
                }

                if (success && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Joined ${room.name}!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6399FF),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(17),
                ),
                padding: const EdgeInsets.all(0),
                elevation: 0,
              ),
              child: Text(
                'Join',
                style: GoogleFonts.poppins(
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

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          children: [
            // Empty placeholder
          ],
        ),
      ),
    );
  }
}
