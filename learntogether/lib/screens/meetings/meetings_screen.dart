import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:learntogether/providers/meeting_provider.dart';
import 'package:learntogether/models/meeting_model.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:learntogether/shared/widgets/animated_widgets.dart';
import 'package:learntogether/core/utils/responsive_helper.dart';
import 'package:learntogether/screens/meetings/video_call_screen.dart';

class MeetingsScreen extends StatefulWidget {
  const MeetingsScreen({super.key});

  @override
  State<MeetingsScreen> createState() => _MeetingsScreenState();
}

class _MeetingsScreenState extends State<MeetingsScreen> {
  DateTime _selectedDay = DateTime.now();
  DateTime _focusedDay = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return Consumer<MeetingProvider>(
      builder: (context, meetingProvider, child) {
        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF6B5FFF), Color(0xFF4CAF50)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            children: [
              FadeInAnimation(
                duration: const Duration(milliseconds: 400),
                child: _buildHeader(context),
              ),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                        height: ResponsiveHelper.getResponsivePadding(
                          context,
                          20,
                        ),
                      ),
                      Expanded(
                        child: _buildCalendarView(context, meetingProvider),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    final padding = ResponsiveHelper.getScreenPadding(context);

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          padding.left,
          ResponsiveHelper.getResponsivePadding(context, 20),
          padding.right,
          ResponsiveHelper.getResponsivePadding(context, 30),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Calendar',
              style: GoogleFonts.poppins(
                fontSize: ResponsiveHelper.getResponsiveFontSize(context, 28),
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCalendarView(
    BuildContext context,
    MeetingProvider meetingProvider,
  ) {
    final selectedDayGoals = meetingProvider.meetings
        .where(
          (m) =>
              m.date.year == _selectedDay.year &&
              m.date.month == _selectedDay.month &&
              m.date.day == _selectedDay.day,
        )
        .toList();
    final padding = ResponsiveHelper.getScreenPadding(context);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(padding.left, 0, padding.right, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SlideInAnimation(
            delay: const Duration(milliseconds: 100),
            child: _buildCalendar(context, meetingProvider),
          ),
          SizedBox(height: ResponsiveHelper.getResponsivePadding(context, 24)),
          SlideInAnimation(
            delay: const Duration(milliseconds: 200),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _isToday(_selectedDay)
                      ? "Today's Goals"
                      : 'Goals for ${_formatDate(_selectedDay)}',
                  style: GoogleFonts.poppins(
                    fontSize: ResponsiveHelper.getResponsiveFontSize(
                      context,
                      16,
                    ),
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).textTheme.titleMedium?.color,
                  ),
                ),
                IconButton(
                  onPressed: () => _showAddGoalDialog(context, meetingProvider),
                  icon: const Icon(Icons.add_circle, color: Color(0xFF6B5FFF)),
                  tooltip: 'Add Goal',
                ),
              ],
            ),
          ),
          SizedBox(height: ResponsiveHelper.getResponsivePadding(context, 12)),
          if (selectedDayGoals.isEmpty)
            Center(
              child: Padding(
                padding: EdgeInsets.all(
                  ResponsiveHelper.getResponsivePadding(context, 20),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.task_alt,
                      size: ResponsiveHelper.getIconSize(context, 60),
                      color: Colors.grey.withValues(alpha: 0.3),
                    ),
                    SizedBox(
                      height: ResponsiveHelper.getResponsivePadding(
                        context,
                        12,
                      ),
                    ),
                    Text(
                      'No goals for this day',
                      style: GoogleFonts.poppins(
                        fontSize: ResponsiveHelper.getResponsiveFontSize(
                          context,
                          14,
                        ),
                        color: Theme.of(context).textTheme.titleMedium?.color,
                      ),
                    ),
                    SizedBox(
                      height: ResponsiveHelper.getResponsivePadding(context, 8),
                    ),
                    TextButton.icon(
                      onPressed: () =>
                          _showAddGoalDialog(context, meetingProvider),
                      icon: const Icon(Icons.add, size: 18),
                      label: Text(
                        'Add a goal',
                        style: GoogleFonts.poppins(fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ...selectedDayGoals.asMap().entries.map(
              (entry) => StaggeredListAnimation(
                index: entry.key,
                delay: const Duration(milliseconds: 50),
                child: Padding(
                  padding: EdgeInsets.only(
                    bottom: ResponsiveHelper.getResponsivePadding(context, 12),
                  ),
                  child: _buildGoalCard(context, entry.value, meetingProvider),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCalendar(BuildContext context, MeetingProvider meetingProvider) {
    return Container(
      padding: EdgeInsets.all(
        ResponsiveHelper.getResponsivePadding(context, 16),
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: Theme.of(context).brightness == Brightness.dark
                  ? 0.3
                  : 0.05,
            ),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TableCalendar(
        firstDay: DateTime.utc(2020, 1, 1),
        lastDay: DateTime.utc(2030, 12, 31),
        focusedDay: _focusedDay,
        calendarFormat: CalendarFormat.month,
        selectedDayPredicate: (day) {
          return isSameDay(_selectedDay, day);
        },
        onDaySelected: (selectedDay, focusedDay) {
          setState(() {
            _selectedDay = selectedDay;
            _focusedDay = focusedDay;
          });
          HapticFeedback.lightImpact();
        },
        eventLoader: (day) {
          return meetingProvider.meetings
              .where(
                (m) =>
                    m.date.year == day.year &&
                    m.date.month == day.month &&
                    m.date.day == day.day,
              )
              .toList();
        },
        headerStyle: HeaderStyle(
          formatButtonVisible: false,
          titleCentered: false,
          titleTextStyle: GoogleFonts.poppins(
            fontSize: ResponsiveHelper.getResponsiveFontSize(context, 16),
            fontWeight: FontWeight.w600,
            color: Theme.of(context).textTheme.titleLarge?.color,
          ),
          leftChevronIcon: Icon(
            Icons.chevron_left,
            color: Theme.of(context).textTheme.bodySmall?.color,
            size: ResponsiveHelper.getIconSize(context, 24),
          ),
          rightChevronIcon: Icon(
            Icons.chevron_right,
            color: Theme.of(context).textTheme.bodySmall?.color,
            size: ResponsiveHelper.getIconSize(context, 24),
          ),
        ),
        daysOfWeekStyle: DaysOfWeekStyle(
          weekdayStyle: GoogleFonts.poppins(
            fontSize: ResponsiveHelper.getResponsiveFontSize(context, 12),
            fontWeight: FontWeight.w600,
            color: Theme.of(context).textTheme.bodySmall?.color,
          ),
          weekendStyle: GoogleFonts.poppins(
            fontSize: ResponsiveHelper.getResponsiveFontSize(context, 12),
            fontWeight: FontWeight.w600,
            color: Theme.of(context).textTheme.bodySmall?.color,
          ),
        ),
        calendarStyle: CalendarStyle(
          todayDecoration: const BoxDecoration(
            color: Color(0xFF4CAF50),
            shape: BoxShape.circle,
          ),
          selectedDecoration: const BoxDecoration(
            color: Color(0xFF6B5FFF),
            shape: BoxShape.circle,
          ),
          todayTextStyle: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: ResponsiveHelper.getResponsiveFontSize(context, 14),
          ),
          selectedTextStyle: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: ResponsiveHelper.getResponsiveFontSize(context, 14),
          ),
          defaultTextStyle: GoogleFonts.poppins(
            color: Theme.of(context).textTheme.bodyLarge?.color,
            fontSize: ResponsiveHelper.getResponsiveFontSize(context, 14),
          ),
          weekendTextStyle: GoogleFonts.poppins(
            color: Theme.of(context).textTheme.titleLarge?.color,
            fontSize: ResponsiveHelper.getResponsiveFontSize(context, 14),
          ),
          outsideTextStyle: GoogleFonts.poppins(
            color: Theme.of(
              context,
            ).textTheme.bodySmall?.color?.withValues(alpha: 0.5),
            fontSize: ResponsiveHelper.getResponsiveFontSize(context, 14),
          ),
          markerDecoration: const BoxDecoration(
            color: Color(0xFF6B5FFF),
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }

  Widget _buildGoalCard(
    BuildContext context,
    Meeting goal,
    MeetingProvider provider,
  ) {
    return AnimatedCard(
      onTap: () {
        HapticFeedback.mediumImpact();
        _showEditGoalDialog(context, provider, goal);
      },
      padding: EdgeInsets.all(
        ResponsiveHelper.getResponsivePadding(context, 16),
      ),
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Theme.of(context).colorScheme.primary.withValues(
            alpha: Theme.of(context).brightness == Brightness.dark ? 0.3 : 0.1,
          ),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
      child: Row(
        children: [
          Container(
            width: 4,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF6B5FFF),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          SizedBox(width: ResponsiveHelper.getResponsivePadding(context, 12)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  goal.title,
                  style: GoogleFonts.poppins(
                    fontSize: ResponsiveHelper.getResponsiveFontSize(
                      context,
                      14,
                    ),
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).textTheme.titleMedium?.color,
                  ),
                ),
                if (goal.time.isNotEmpty)
                  Text(
                    goal.time,
                    style: GoogleFonts.poppins(
                      fontSize: ResponsiveHelper.getResponsiveFontSize(
                        context,
                        12,
                      ),
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(
              Icons.videocam,
              color: Color(0xFF6B5FFF),
              size: 24,
            ),
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => VideoCallScreen(
                    channelName: goal.title.replaceAll(' ', '_').toLowerCase(),
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
            onPressed: () {
              HapticFeedback.mediumImpact();
              _showDeleteConfirmation(context, provider, goal);
            },
          ),
        ],
      ),
    );
  }

  void _showAddGoalDialog(BuildContext context, MeetingProvider provider) {
    final titleController = TextEditingController();
    final timeController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Add Goal',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: InputDecoration(
                labelText: 'Goal/Task',
                labelStyle: GoogleFonts.poppins(),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Color(0xFF6B5FFF),
                    width: 2,
                  ),
                ),
              ),
              autofocus: true,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: timeController,
              decoration: InputDecoration(
                labelText: 'Time (Optional)',
                labelStyle: GoogleFonts.poppins(),
                hintText: 'e.g., 10:00 AM',
                hintStyle: GoogleFonts.poppins(color: Colors.grey),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Color(0xFF6B5FFF),
                    width: 2,
                  ),
                ),
              ),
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
              if (titleController.text.trim().isNotEmpty) {
                final newGoal = Meeting(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  title: titleController.text.trim(),
                  subtitle: '',
                  date: _selectedDay,
                  time: timeController.text.trim(),
                  duration: '',
                  participants: 0,
                  hostedBy: '',
                  iconEmoji: '🎯',
                  iconColor: 'purple',
                );
                provider.addMeeting(newGoal);
                Navigator.pop(context);
                HapticFeedback.mediumImpact();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Goal added!', style: GoogleFonts.poppins()),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6B5FFF),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text('Add', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
  }

  void _showEditGoalDialog(
    BuildContext context,
    MeetingProvider provider,
    Meeting goal,
  ) {
    final titleController = TextEditingController(text: goal.title);
    final timeController = TextEditingController(text: goal.time);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Edit Goal',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: InputDecoration(
                labelText: 'Goal/Task',
                labelStyle: GoogleFonts.poppins(),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Color(0xFF6B5FFF),
                    width: 2,
                  ),
                ),
              ),
              autofocus: true,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: timeController,
              decoration: InputDecoration(
                labelText: 'Time (Optional)',
                labelStyle: GoogleFonts.poppins(),
                hintText: 'e.g., 10:00 AM',
                hintStyle: GoogleFonts.poppins(color: Colors.grey),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Color(0xFF6B5FFF),
                    width: 2,
                  ),
                ),
              ),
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
              if (titleController.text.trim().isNotEmpty) {
                final updatedGoal = Meeting(
                  id: goal.id,
                  title: titleController.text.trim(),
                  subtitle: goal.subtitle,
                  date: goal.date,
                  time: timeController.text.trim(),
                  duration: goal.duration,
                  participants: goal.participants,
                  hostedBy: goal.hostedBy,
                  iconEmoji: goal.iconEmoji,
                  iconColor: goal.iconColor,
                );
                provider.updateMeeting(updatedGoal);
                Navigator.pop(context);
                HapticFeedback.mediumImpact();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Goal updated!',
                      style: GoogleFonts.poppins(),
                    ),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6B5FFF),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text('Update', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(
    BuildContext context,
    MeetingProvider provider,
    Meeting goal,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Delete Goal',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Are you sure you want to delete this goal?',
          style: GoogleFonts.poppins(),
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
              provider.deleteMeeting(goal.id);
              Navigator.pop(context);
              HapticFeedback.mediumImpact();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Goal deleted!', style: GoogleFonts.poppins()),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text('Delete', style: GoogleFonts.poppins()),
          ),
        ],
      ),
    );
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}';
  }
}
