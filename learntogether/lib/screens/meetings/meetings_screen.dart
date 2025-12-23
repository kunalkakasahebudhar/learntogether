import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:learntogether/providers/meeting_provider.dart';
import 'package:learntogether/models/meeting_model.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:learntogether/shared/widgets/animated_widgets.dart';
import 'package:learntogether/core/utils/responsive_helper.dart';

class MeetingsScreen extends StatelessWidget {
  const MeetingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<MeetingProvider>(
      builder: (context, meetingProvider, child) {
        return Stack(
          children: [
            Container(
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
                    child: _buildHeader(context, meetingProvider),
                  ),
                  Expanded(
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Color(0xFFF8F9FE),
                        borderRadius: BorderRadius.only(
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
                          SlideInAnimation(
                            delay: const Duration(milliseconds: 200),
                            child: _buildTabSelector(context, meetingProvider),
                          ),
                          SizedBox(
                            height: ResponsiveHelper.getResponsivePadding(
                              context,
                              20,
                            ),
                          ),
                          Expanded(
                            child: _buildMeetingsList(context, meetingProvider),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              right: ResponsiveHelper.getResponsivePadding(context, 20),
              bottom: 100,
              child: ScaleInAnimation(
                delay: const Duration(milliseconds: 600),
                child: _buildFloatingActionButton(context),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, MeetingProvider meetingProvider) {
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
              'Study Meetings',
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

  Widget _buildTabSelector(
    BuildContext context,
    MeetingProvider meetingProvider,
  ) {
    final padding = ResponsiveHelper.getScreenPadding(context);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: padding.left),
      child: Row(
        children: [
          Expanded(
            child: _buildTab(
              context,
              'Upcoming',
              meetingProvider.isUpcomingSelected,
              () {
                HapticFeedback.lightImpact();
                meetingProvider.setUpcomingSelected(true);
              },
            ),
          ),
          SizedBox(width: ResponsiveHelper.getResponsivePadding(context, 12)),
          Expanded(
            child: _buildTab(
              context,
              'Calendar',
              !meetingProvider.isUpcomingSelected,
              () {
                HapticFeedback.lightImpact();
                meetingProvider.setUpcomingSelected(false);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(
    BuildContext context,
    String label,
    bool isSelected,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(
          vertical: ResponsiveHelper.getResponsivePadding(context, 14),
        ),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: ResponsiveHelper.getResponsiveFontSize(context, 14),
            fontWeight: FontWeight.w600,
            color: isSelected
                ? const Color(0xFF2D3748)
                : const Color(0xFF9CA3AF),
          ),
        ),
      ),
    );
  }

  Widget _buildMeetingsList(
    BuildContext context,
    MeetingProvider meetingProvider,
  ) {
    if (meetingProvider.isUpcomingSelected) {
      return _buildUpcomingList(context, meetingProvider);
    } else {
      return _buildCalendarView(context, meetingProvider);
    }
  }

  Widget _buildUpcomingList(
    BuildContext context,
    MeetingProvider meetingProvider,
  ) {
    final meetings = meetingProvider.meetings;
    final padding = ResponsiveHelper.getScreenPadding(context);

    if (meetings.isEmpty) {
      return Center(
        child: FadeInAnimation(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.event_outlined,
                size: ResponsiveHelper.getIconSize(context, 80),
                color: Colors.grey.withOpacity(0.3),
              ),
              SizedBox(
                height: ResponsiveHelper.getResponsivePadding(context, 16),
              ),
              Text(
                'No meetings scheduled',
                style: GoogleFonts.poppins(
                  fontSize: ResponsiveHelper.getResponsiveFontSize(context, 16),
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(padding.left, 0, padding.right, 120),
      itemCount: meetings.length,
      itemBuilder: (context, index) {
        return StaggeredListAnimation(
          index: index,
          child: _buildMeetingCard(context, meetings[index], meetingProvider),
        );
      },
    );
  }

  Widget _buildCalendarView(
    BuildContext context,
    MeetingProvider meetingProvider,
  ) {
    final now = DateTime.now();
    final todayMeetings = meetingProvider.meetings
        .where(
          (m) =>
              m.date.year == now.year &&
              m.date.month == now.month &&
              m.date.day == now.day,
        )
        .toList();
    final padding = ResponsiveHelper.getScreenPadding(context);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(padding.left, 0, padding.right, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SlideInAnimation(
            delay: const Duration(milliseconds: 100),
            child: _buildCalendar(context),
          ),
          SizedBox(height: ResponsiveHelper.getResponsivePadding(context, 24)),
          SlideInAnimation(
            delay: const Duration(milliseconds: 200),
            child: Text(
              'Meetings Today',
              style: GoogleFonts.poppins(
                fontSize: ResponsiveHelper.getResponsiveFontSize(context, 16),
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2D3748),
              ),
            ),
          ),
          SizedBox(height: ResponsiveHelper.getResponsivePadding(context, 12)),
          if (todayMeetings.isEmpty)
            Center(
              child: Padding(
                padding: EdgeInsets.all(
                  ResponsiveHelper.getResponsivePadding(context, 20),
                ),
                child: Text(
                  'No meetings today',
                  style: GoogleFonts.poppins(
                    fontSize: ResponsiveHelper.getResponsiveFontSize(
                      context,
                      14,
                    ),
                    color: const Color(0xFF9CA3AF),
                  ),
                ),
              ),
            )
          else
            ...todayMeetings.asMap().entries.map(
              (entry) => StaggeredListAnimation(
                index: entry.key,
                delay: const Duration(milliseconds: 50),
                child: Padding(
                  padding: EdgeInsets.only(
                    bottom: ResponsiveHelper.getResponsivePadding(context, 12),
                  ),
                  child: _buildTodayMeetingCard(context, entry.value),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCalendar(BuildContext context) {
    final now = DateTime.now();

    return Container(
      padding: EdgeInsets.all(
        ResponsiveHelper.getResponsivePadding(context, 16),
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TableCalendar(
        firstDay: DateTime.utc(2020, 1, 1),
        lastDay: DateTime.utc(2030, 12, 31),
        focusedDay: now,
        calendarFormat: CalendarFormat.month,
        selectedDayPredicate: (day) {
          return isSameDay(day, now);
        },
        headerStyle: HeaderStyle(
          formatButtonVisible: false,
          titleCentered: false,
          titleTextStyle: GoogleFonts.poppins(
            fontSize: ResponsiveHelper.getResponsiveFontSize(context, 16),
            fontWeight: FontWeight.w600,
            color: const Color(0xFF2D3748),
          ),
          leftChevronIcon: Icon(
            Icons.chevron_left,
            color: const Color(0xFF6B7280),
            size: ResponsiveHelper.getIconSize(context, 24),
          ),
          rightChevronIcon: Icon(
            Icons.chevron_right,
            color: const Color(0xFF6B7280),
            size: ResponsiveHelper.getIconSize(context, 24),
          ),
        ),
        daysOfWeekStyle: DaysOfWeekStyle(
          weekdayStyle: GoogleFonts.poppins(
            fontSize: ResponsiveHelper.getResponsiveFontSize(context, 12),
            fontWeight: FontWeight.w600,
            color: const Color(0xFF6B7280),
          ),
          weekendStyle: GoogleFonts.poppins(
            fontSize: ResponsiveHelper.getResponsiveFontSize(context, 12),
            fontWeight: FontWeight.w600,
            color: const Color(0xFF6B7280),
          ),
        ),
        calendarStyle: CalendarStyle(
          todayDecoration: const BoxDecoration(
            color: Color(0xFF6B5FFF),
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
            color: const Color(0xFF2D3748),
            fontSize: ResponsiveHelper.getResponsiveFontSize(context, 14),
          ),
          weekendTextStyle: GoogleFonts.poppins(
            color: const Color(0xFF2D3748),
            fontSize: ResponsiveHelper.getResponsiveFontSize(context, 14),
          ),
          outsideTextStyle: GoogleFonts.poppins(
            color: const Color(0xFF9CA3AF),
            fontSize: ResponsiveHelper.getResponsiveFontSize(context, 14),
          ),
        ),
      ),
    );
  }

  Widget _buildTodayMeetingCard(BuildContext context, Meeting meeting) {
    return AnimatedCard(
      onTap: () {
        HapticFeedback.mediumImpact();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Meeting: ${meeting.title}',
              style: GoogleFonts.poppins(),
            ),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      },
      padding: EdgeInsets.all(
        ResponsiveHelper.getResponsivePadding(context, 16),
      ),
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF6B5FFF).withOpacity(0.1),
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
                  meeting.title,
                  style: GoogleFonts.poppins(
                    fontSize: ResponsiveHelper.getResponsiveFontSize(
                      context,
                      14,
                    ),
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF2D3748),
                  ),
                ),
                Text(
                  meeting.time,
                  style: GoogleFonts.poppins(
                    fontSize: ResponsiveHelper.getResponsiveFontSize(
                      context,
                      12,
                    ),
                    color: const Color(0xFF6B5FFF),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMeetingCard(
    BuildContext context,
    Meeting meeting,
    MeetingProvider provider,
  ) {
    Color getIconColor() {
      switch (meeting.iconColor) {
        case 'blue':
          return const Color(0xFF6B9FFF);
        case 'purple':
          return const Color(0xFFB794F6);
        case 'green':
          return const Color(0xFF48BB78);
        default:
          return const Color(0xFF6B5FFF);
      }
    }

    return AnimatedCard(
      onTap: () {
        HapticFeedback.lightImpact();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Meeting details: ${meeting.title}',
              style: GoogleFonts.poppins(),
            ),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      },
      padding: EdgeInsets.all(
        ResponsiveHelper.getResponsivePadding(context, 20),
      ),
      borderRadius: BorderRadius.circular(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: ResponsiveHelper.getIconSize(context, 50),
                height: ResponsiveHelper.getIconSize(context, 50),
                decoration: BoxDecoration(
                  color: getIconColor().withOpacity(0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Text(
                    meeting.iconEmoji,
                    style: TextStyle(
                      fontSize: ResponsiveHelper.getResponsiveFontSize(
                        context,
                        24,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: ResponsiveHelper.getResponsivePadding(context, 14),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meeting.title,
                      style: GoogleFonts.poppins(
                        fontSize: ResponsiveHelper.getResponsiveFontSize(
                          context,
                          16,
                        ),
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF2D3748),
                      ),
                    ),
                    Text(
                      meeting.subtitle,
                      style: GoogleFonts.poppins(
                        fontSize: ResponsiveHelper.getResponsiveFontSize(
                          context,
                          13,
                        ),
                        color: const Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
              if (meeting.dateString == 'Today')
                ElevatedButton(
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    provider.joinMeeting(meeting.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Joining ${meeting.title}...',
                          style: GoogleFonts.poppins(),
                        ),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6B5FFF),
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(
                      horizontal: ResponsiveHelper.getResponsivePadding(
                        context,
                        16,
                      ),
                      vertical: ResponsiveHelper.getResponsivePadding(
                        context,
                        10,
                      ),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Join Now',
                    style: GoogleFonts.poppins(
                      fontSize: ResponsiveHelper.getResponsiveFontSize(
                        context,
                        12,
                      ),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              else
                OutlinedButton(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    provider.setReminder(meeting.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Reminder set for ${meeting.title}',
                          style: GoogleFonts.poppins(),
                        ),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF6B7280),
                    side: const BorderSide(color: Color(0xFFE5E7EB), width: 1),
                    padding: EdgeInsets.symmetric(
                      horizontal: ResponsiveHelper.getResponsivePadding(
                        context,
                        12,
                      ),
                      vertical: ResponsiveHelper.getResponsivePadding(
                        context,
                        10,
                      ),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Remind',
                    style: GoogleFonts.poppins(
                      fontSize: ResponsiveHelper.getResponsiveFontSize(
                        context,
                        12,
                      ),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: ResponsiveHelper.getResponsivePadding(context, 16)),
          _buildInfoRow(context, Icons.calendar_today, meeting.dateString),
          SizedBox(height: ResponsiveHelper.getResponsivePadding(context, 8)),
          _buildInfoRow(
            context,
            Icons.access_time,
            '${meeting.time} • ${meeting.duration}',
          ),
          SizedBox(height: ResponsiveHelper.getResponsivePadding(context, 8)),
          _buildInfoRow(
            context,
            Icons.people,
            '${meeting.participants} participants',
          ),
          SizedBox(height: ResponsiveHelper.getResponsivePadding(context, 8)),
          _buildInfoRow(context, Icons.person, 'Hosted by ${meeting.hostedBy}'),
        ],
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, IconData icon, String text) {
    return Row(
      children: [
        Icon(
          icon,
          size: ResponsiveHelper.getIconSize(context, 16),
          color: const Color(0xFF6B7280),
        ),
        SizedBox(width: ResponsiveHelper.getResponsivePadding(context, 8)),
        Flexible(
          child: Text(
            text,
            style: GoogleFonts.poppins(
              fontSize: ResponsiveHelper.getResponsiveFontSize(context, 13),
              color: const Color(0xFF6B7280),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFloatingActionButton(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.mediumImpact();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Create new meeting', style: GoogleFonts.poppins()),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      },
      child: Container(
        width: ResponsiveHelper.getIconSize(context, 60),
        height: ResponsiveHelper.getIconSize(context, 60),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF6B5FFF), Color(0xFF8B7FFF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF6B5FFF).withOpacity(0.4),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Icon(
          Icons.add,
          color: Colors.white,
          size: ResponsiveHelper.getIconSize(context, 28),
        ),
      ),
    );
  }
}
