import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:learntogether/core/utils/responsive_helper.dart';
import 'package:learntogether/providers/app_provider.dart';

class StreakCalendarScreen extends StatefulWidget {
  const StreakCalendarScreen({super.key});

  @override
  State<StreakCalendarScreen> createState() => _StreakCalendarScreenState();
}

class _StreakCalendarScreenState extends State<StreakCalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  // Daily goal in minutes (1 hour = 60 minutes)
  static const int dailyGoalMinutes = 60;

  @override
  void initState() {
    super.initState();
  }

  // Get minutes studied on a specific day from AppProvider
  int _getMinutes(BuildContext context, DateTime day) {
    final appProvider = context.read<AppProvider>();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final targetDay = DateTime(day.year, day.month, day.day);

    // Calculate days difference
    final daysDiff = today.difference(targetDay).inDays;

    // Only get data for current week (0-6 days ago)
    if (daysDiff < 0 || daysDiff >= 7) {
      return 0; // Future or too old
    }

    // Get weekly minutes from provider
    final weeklyMinutes = appProvider.weeklyMinutes;

    // Map to correct index in weeklyMinutes array
    // weeklyMinutes is Mon-Sun (0-6)
    final targetWeekday = day.weekday; // 1=Mon, 7=Sun
    final index = targetWeekday - 1; // Convert to 0-based index

    if (index >= 0 && index < weeklyMinutes.length) {
      return weeklyMinutes[index];
    }

    return 0;
  }

  // Check if user studied for at least 60 minutes on a given day
  bool _hasMetGoal(BuildContext context, DateTime day) {
    return _getMinutes(context, day) >= dailyGoalMinutes;
  }

  // Check if user has any data for a given day
  bool _hasData(BuildContext context, DateTime day) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final targetDay = DateTime(day.year, day.month, day.day);
    final daysDiff = today.difference(targetDay).inDays;

    // Only show data for current week (0-6 days ago)
    return daysDiff >= 0 && daysDiff < 7;
  }

  // Calculate current streak
  int _calculateStreak(BuildContext context) {
    final now = DateTime.now();
    int streak = 0;

    for (int i = 0; i < 7; i++) {
      final date = DateTime(now.year, now.month, now.day - i);
      if (_hasMetGoal(context, date)) {
        streak++;
      } else if (_hasData(context, date)) {
        // If we have data but didn't meet goal, streak is broken
        break;
      }
    }

    return streak;
  }

  @override
  Widget build(BuildContext context) {
    final currentStreak = _calculateStreak(context);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF6B5FFF), Color(0xFF4CAF50)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(context, currentStreak),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.all(
                      ResponsiveHelper.getResponsivePadding(context, 20),
                    ),
                    child: Column(
                      children: [
                        const SizedBox(height: 20),
                        _buildLegend(context),
                        const SizedBox(height: 20),
                        _buildCalendar(context),
                        const SizedBox(height: 20),
                        if (_selectedDay != null) _buildDayDetails(context),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, int streak) {
    return Padding(
      padding: EdgeInsets.all(
        ResponsiveHelper.getResponsivePadding(context, 20),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
              const SizedBox(width: 12),
              Text(
                'Study Streak',
                style: GoogleFonts.poppins(
                  fontSize: ResponsiveHelper.getResponsiveFontSize(context, 24),
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.3),
                width: 2,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.local_fire_department,
                  color: Colors.orange,
                  size: 40,
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$streak Days',
                      style: GoogleFonts.poppins(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Current Streak',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegend(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: Theme.of(context).brightness == Brightness.dark
                  ? 0.3
                  : 0.05,
            ),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Legend',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).textTheme.titleLarge?.color,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildLegendItem(
                context,
                color: const Color(0xFF4CAF50),
                label: 'Goal Met (60+ min)',
              ),
              const SizedBox(width: 20),
              _buildLegendItem(
                context,
                color: const Color(0xFFEF5350),
                label: 'Goal Missed',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(
    BuildContext context, {
    required Color color,
    required String label,
  }) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: Theme.of(context).textTheme.bodySmall?.color,
          ),
        ),
      ],
    );
  }

  Widget _buildCalendar(BuildContext context) {
    return Container(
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
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TableCalendar(
        firstDay: DateTime.utc(2020, 1, 1),
        lastDay: DateTime.utc(2030, 12, 31),
        focusedDay: _focusedDay,
        selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
        calendarFormat: CalendarFormat.month,
        startingDayOfWeek: StartingDayOfWeek.monday,
        headerStyle: HeaderStyle(
          formatButtonVisible: false,
          titleCentered: true,
          titleTextStyle: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).textTheme.titleLarge?.color,
          ),
          leftChevronIcon: const Icon(
            Icons.chevron_left,
            color: Color(0xFF6B5FFF),
          ),
          rightChevronIcon: const Icon(
            Icons.chevron_right,
            color: Color(0xFF6B5FFF),
          ),
        ),
        daysOfWeekStyle: DaysOfWeekStyle(
          weekdayStyle: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).textTheme.bodySmall?.color,
          ),
          weekendStyle: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).textTheme.bodySmall?.color,
          ),
        ),
        calendarStyle: CalendarStyle(
          todayDecoration: BoxDecoration(
            color: const Color(0xFF6B5FFF).withValues(alpha: 0.3),
            shape: BoxShape.circle,
          ),
          selectedDecoration: const BoxDecoration(
            color: Color(0xFF6B5FFF),
            shape: BoxShape.circle,
          ),
          defaultTextStyle: GoogleFonts.poppins(
            fontSize: 14,
            color: Theme.of(context).textTheme.bodyLarge?.color,
          ),
          weekendTextStyle: GoogleFonts.poppins(
            fontSize: 14,
            color: Theme.of(context).textTheme.bodyLarge?.color,
          ),
          outsideTextStyle: GoogleFonts.poppins(
            fontSize: 14,
            color: Theme.of(
              context,
            ).textTheme.bodySmall?.color?.withValues(alpha: 0.5),
          ),
        ),
        calendarBuilders: CalendarBuilders(
          defaultBuilder: (context, day, focusedDay) {
            return _buildDayCell(context, day, false);
          },
          todayBuilder: (context, day, focusedDay) {
            return _buildDayCell(context, day, true);
          },
          selectedBuilder: (context, day, focusedDay) {
            return _buildDayCell(context, day, false, isSelected: true);
          },
        ),
        onDaySelected: (selectedDay, focusedDay) {
          HapticFeedback.lightImpact();
          setState(() {
            _selectedDay = selectedDay;
            _focusedDay = focusedDay;
          });
        },
        onPageChanged: (focusedDay) {
          _focusedDay = focusedDay;
        },
      ),
    );
  }

  Widget _buildDayCell(
    BuildContext context,
    DateTime day,
    bool isToday, {
    bool isSelected = false,
  }) {
    final hasData = _hasData(context, day);
    final hasMetGoal = _hasMetGoal(context, day);
    final isFuture = day.isAfter(DateTime.now());

    return Container(
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isSelected
            ? const Color(0xFF6B5FFF)
            : isToday
            ? const Color(0xFF6B5FFF).withValues(alpha: 0.1)
            : null,
        shape: BoxShape.circle,
      ),
      child: Stack(
        children: [
          Center(
            child: Text(
              '${day.day}',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                color: isSelected
                    ? Colors.white
                    : Theme.of(context).textTheme.bodyLarge?.color?.withValues(
                        alpha: isFuture ? 0.3 : 1.0,
                      ),
              ),
            ),
          ),
          if (hasData && !isFuture)
            Positioned(
              bottom: 4,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: hasMetGoal
                        ? const Color(0xFF4CAF50)
                        : const Color(0xFFEF5350),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDayDetails(BuildContext context) {
    final minutes = _getMinutes(context, _selectedDay!);
    final hasMetGoal = _hasMetGoal(context, _selectedDay!);
    final isFuture = _selectedDay!.isAfter(DateTime.now());

    if (isFuture) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            const Icon(Icons.event_busy, size: 48, color: Color(0xFF9CA3AF)),
            const SizedBox(height: 12),
            Text(
              'Future Date',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).textTheme.bodySmall?.color,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: Theme.of(context).brightness == Brightness.dark
                  ? 0.3
                  : 0.05,
            ),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatDate(_selectedDay!),
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).textTheme.titleLarge?.color,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: hasMetGoal
                      ? const Color(0xFF4CAF50).withValues(alpha: 0.1)
                      : const Color(0xFFEF5350).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      hasMetGoal ? Icons.check_circle : Icons.cancel,
                      size: 16,
                      color: hasMetGoal
                          ? const Color(0xFF4CAF50)
                          : const Color(0xFFEF5350),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      hasMetGoal ? 'Goal Met' : 'Goal Missed',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: hasMetGoal
                            ? const Color(0xFF4CAF50)
                            : const Color(0xFFEF5350),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildStatBox(
                  context,
                  icon: Icons.access_time,
                  value: '$minutes min',
                  label: 'Time Studied',
                  color: const Color(0xFF6B5FFF),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatBox(
                  context,
                  icon: Icons.flag,
                  value: '60 min',
                  label: 'Daily Goal',
                  color: const Color(0xFF4CAF50),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatBox(
    BuildContext context, {
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: Theme.of(context).textTheme.bodySmall?.color,
            ),
          ),
        ],
      ),
    );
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
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}
