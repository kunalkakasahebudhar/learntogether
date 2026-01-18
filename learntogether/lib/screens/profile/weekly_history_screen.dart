import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:learntogether/core/utils/responsive_helper.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class WeeklyHistoryScreen extends StatefulWidget {
  const WeeklyHistoryScreen({super.key});

  @override
  State<WeeklyHistoryScreen> createState() => _WeeklyHistoryScreenState();
}

class _WeeklyHistoryScreenState extends State<WeeklyHistoryScreen> {
  DateTime _selectedMonth = DateTime.now();
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Map of week start dates to total minutes
  final Map<DateTime, int> _weeklyData = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchWeeklyData();
  }

  Future<void> _fetchWeeklyData() async {
    setState(() {
      _isLoading = true;
    });

    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      setState(() {
        _isLoading = false;
      });
      return;
    }

    try {
      // Fetch last 60 days of data to cover ~8 weeks
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final sixtyDaysAgo = now.subtract(const Duration(days: 60));

      final snapshot = await _db
          .collection('users')
          .doc(uid)
          .collection('daily_stats')
          .where(
            'date',
            isGreaterThanOrEqualTo: Timestamp.fromDate(sixtyDaysAgo),
          )
          .get();

      debugPrint(
        "📊 Fetched ${snapshot.docs.length} days of data for weekly history",
      );

      // Clear existing data
      _weeklyData.clear();

      // Group data by week
      for (var doc in snapshot.docs) {
        final data = doc.data();
        final minutes = (data['minutes'] as num?)?.toInt() ?? 0;
        final timestamp = data['date'] as Timestamp?;

        if (timestamp == null) continue;

        final date = timestamp.toDate();
        final normalizedDate = DateTime(date.year, date.month, date.day);
        final weekStart = _getWeekStart(normalizedDate);

        // Add to weekly total
        _weeklyData[weekStart] = (_weeklyData[weekStart] ?? 0) + minutes;
      }

      // Add current session minutes to today's week if there's an active session
      try {
        final userDoc = await _db.collection('users').doc(uid).get();
        if (userDoc.exists) {
          final userData = userDoc.data();
          final sessionStartStr = userData?['sessionStart'] as String?;

          if (sessionStartStr != null && sessionStartStr.isNotEmpty) {
            // There's an active session
            final sessionStart = DateTime.parse(sessionStartStr);
            final currentSessionMinutes = DateTime.now()
                .difference(sessionStart)
                .inMinutes;

            if (currentSessionMinutes > 0) {
              final todayWeekStart = _getWeekStart(today);
              _weeklyData[todayWeekStart] =
                  (_weeklyData[todayWeekStart] ?? 0) + currentSessionMinutes;
              debugPrint(
                "⏱️ Added $currentSessionMinutes minutes from current session",
              );
            }
          }
        }
      } catch (e) {
        debugPrint("⚠️ Could not fetch current session: $e");
      }

      debugPrint("📈 Grouped into ${_weeklyData.length} weeks");
      _weeklyData.forEach((week, minutes) {
        debugPrint(
          "  Week ${_formatWeekRange(week, _getWeekEnd(week))}: $minutes min",
        );
      });
    } catch (e) {
      debugPrint("❌ Error fetching weekly data: $e");
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  DateTime _getWeekStart(DateTime date) {
    // Get Monday of the week
    final weekday = date.weekday; // 1 = Monday, 7 = Sunday
    final daysToSubtract = weekday - 1;
    final monday = date.subtract(Duration(days: daysToSubtract));
    return DateTime(monday.year, monday.month, monday.day);
  }

  DateTime _getWeekEnd(DateTime weekStart) {
    return weekStart.add(const Duration(days: 6));
  }

  List<DateTime> _getWeeksInMonth(DateTime month) {
    final firstDay = DateTime(month.year, month.month, 1);
    final lastDay = DateTime(month.year, month.month + 1, 0);

    final weeks = <DateTime>[];
    DateTime current = _getWeekStart(firstDay);

    while (current.isBefore(lastDay) || current.isAtSameMomentAs(lastDay)) {
      weeks.add(current);
      current = current.add(const Duration(days: 7));
    }

    return weeks;
  }

  bool _isCurrentWeek(DateTime weekStart) {
    final now = DateTime.now();
    final currentWeekStart = _getWeekStart(now);
    return weekStart.isAtSameMomentAs(currentWeekStart);
  }

  bool _isFutureWeek(DateTime weekStart) {
    final now = DateTime.now();
    final currentWeekStart = _getWeekStart(now);
    return weekStart.isAfter(currentWeekStart);
  }

  int _getWeekTotal(DateTime weekStart) {
    return _weeklyData[weekStart] ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final weeksInMonth = _getWeeksInMonth(_selectedMonth);
    final monthlyTotal = weeksInMonth
        .where((week) => !_isFutureWeek(week))
        .fold<int>(0, (sum, week) => sum + _getWeekTotal(week));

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
              _buildHeader(context, monthlyTotal),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: _isLoading
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFF6B5FFF),
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _fetchWeeklyData,
                          color: const Color(0xFF6B5FFF),
                          child: Column(
                            children: [
                              const SizedBox(height: 20),
                              _buildMonthSelector(context),
                              const SizedBox(height: 20),
                              Expanded(
                                child: _buildWeeksList(context, weeksInMonth),
                              ),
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

  Widget _buildHeader(BuildContext context, int monthlyTotal) {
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
                'Weekly History',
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
                const Icon(Icons.calendar_month, color: Colors.white, size: 40),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$monthlyTotal min',
                      style: GoogleFonts.poppins(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'This Month Total',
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

  Widget _buildMonthSelector(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: ResponsiveHelper.getResponsivePadding(context, 20),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left, color: Color(0xFF6B5FFF)),
              onPressed: () {
                setState(() {
                  _selectedMonth = DateTime(
                    _selectedMonth.year,
                    _selectedMonth.month - 1,
                  );
                });
              },
            ),
            Text(
              _formatMonth(_selectedMonth),
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right, color: Color(0xFF6B5FFF)),
              onPressed: () {
                final now = DateTime.now();
                final nextMonth = DateTime(
                  _selectedMonth.year,
                  _selectedMonth.month + 1,
                );
                // Don't allow going to future months
                if (nextMonth.isBefore(DateTime(now.year, now.month + 1))) {
                  setState(() {
                    _selectedMonth = nextMonth;
                  });
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeksList(BuildContext context, List<DateTime> weeks) {
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.symmetric(
        horizontal: ResponsiveHelper.getResponsivePadding(context, 20),
        vertical: 10,
      ),
      itemCount: weeks.length,
      itemBuilder: (context, index) {
        return _buildWeekCard(context, weeks[index]);
      },
    );
  }

  Widget _buildWeekCard(BuildContext context, DateTime weekStart) {
    final weekEnd = _getWeekEnd(weekStart);
    final total = _getWeekTotal(weekStart);
    final isCurrentWeek = _isCurrentWeek(weekStart);
    final isFuture = _isFutureWeek(weekStart);

    return GestureDetector(
      onTap: () {
        if (!isFuture) {
          HapticFeedback.lightImpact();
          _showWeekDetails(context, weekStart, total);
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(20),
          border: isCurrentWeek
              ? Border.all(color: const Color(0xFF6B5FFF), width: 2)
              : null,
          boxShadow: [
            BoxShadow(
              color: isCurrentWeek
                  ? const Color(0xFF6B5FFF).withValues(alpha: 0.2)
                  : Colors.black.withValues(
                      alpha: Theme.of(context).brightness == Brightness.dark
                          ? 0.3
                          : 0.05,
                    ),
              blurRadius: isCurrentWeek ? 15 : 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          _formatWeekRange(weekStart, weekEnd),
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                        ),
                        if (isCurrentWeek) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(
                                0xFF6B5FFF,
                              ).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Current',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF6B5FFF),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Week ${_getWeekNumber(weekStart)}',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: const Color(0xFF9CA3AF),
                      ),
                    ),
                  ],
                ),
                if (isFuture)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF9CA3AF).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.lock_outline,
                          size: 16,
                          color: Color(0xFF9CA3AF),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Upcoming',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF9CA3AF),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '$total',
                        style: GoogleFonts.poppins(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF6B5FFF),
                        ),
                      ),
                      Text(
                        'minutes',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: const Color(0xFF9CA3AF),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            if (!isFuture) ...[
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: (total / 420).clamp(
                    0.0,
                    1.0,
                  ), // Goal: 420 min/week (60 min/day)
                  backgroundColor: Theme.of(
                    context,
                  ).dividerColor.withValues(alpha: 0.1),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    total >= 420
                        ? const Color(0xFF4CAF50)
                        : const Color(0xFF6B5FFF),
                  ),
                  minHeight: 8,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${((total / 420) * 100).toStringAsFixed(0)}% of weekly goal',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: Theme.of(context).textTheme.bodySmall?.color,
                    ),
                  ),
                  Text(
                    '420 min goal',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: const Color(0xFF9CA3AF),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showWeekDetails(BuildContext context, DateTime weekStart, int total) {
    final weekEnd = _getWeekEnd(weekStart);

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Theme.of(context).cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.calendar_today,
                size: 60,
                color: const Color(0xFF6B5FFF).withValues(alpha: 0.8),
              ),
              const SizedBox(height: 20),
              Text(
                _formatWeekRange(weekStart, weekEnd),
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Week ${_getWeekNumber(weekStart)}',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: const Color(0xFF9CA3AF),
                ),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF6B5FFF).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Text(
                      '$total',
                      style: GoogleFonts.poppins(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF6B5FFF),
                      ),
                    ),
                    Text(
                      'Total Minutes',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Theme.of(context).textTheme.bodySmall?.color,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _buildDetailBox(
                      icon: Icons.access_time,
                      value: '${(total / 60).toStringAsFixed(1)} hrs',
                      label: 'Hours',
                      color: const Color(0xFF6B5FFF),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildDetailBox(
                      icon: Icons.calendar_today,
                      value: '${(total / 7).toStringAsFixed(0)} min',
                      label: 'Daily Avg',
                      color: const Color(0xFF4CAF50),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6B5FFF),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Close',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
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

  Widget _buildDetailBox({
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
              fontSize: 16,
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

  String _formatMonth(DateTime date) {
    final months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[date.month - 1]} ${date.year}';
  }

  String _formatWeekRange(DateTime start, DateTime end) {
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

    if (start.month == end.month) {
      return '${months[start.month - 1]} ${start.day} - ${end.day}';
    } else {
      return '${months[start.month - 1]} ${start.day} - ${months[end.month - 1]} ${end.day}';
    }
  }

  int _getWeekNumber(DateTime date) {
    final firstDayOfYear = DateTime(date.year, 1, 1);
    final daysSinceFirstDay = date.difference(firstDayOfYear).inDays;
    return (daysSinceFirstDay / 7).ceil() + 1;
  }
}
