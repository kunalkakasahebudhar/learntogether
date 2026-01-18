import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import 'package:learntogether/providers/app_provider.dart';
import 'package:learntogether/providers/profile_provider.dart';
import 'package:learntogether/providers/achievement_provider.dart';
import 'package:learntogether/screens/profile/edit_profile_screen.dart';
import 'package:learntogether/screens/profile/achievements_screen.dart';
import 'package:learntogether/screens/profile/streak_calendar_screen.dart';
import 'package:learntogether/screens/profile/weekly_history_screen.dart';
import 'package:learntogether/screens/profile/settings_screen.dart';
import 'package:learntogether/shared/widgets/animated_widgets.dart';
import 'package:learntogether/core/utils/responsive_helper.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    return Container(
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
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    ResponsiveHelper.getResponsivePadding(context, 20),
                    ResponsiveHelper.getResponsivePadding(context, 30),
                    ResponsiveHelper.getResponsivePadding(context, 20),
                    120,
                  ),
                  child: Column(
                    children: [
                      SlideInAnimation(
                        delay: const Duration(milliseconds: 100),
                        child: _buildProfileCard(context),
                      ),
                      SizedBox(
                        height: ResponsiveHelper.getResponsivePadding(
                          context,
                          20,
                        ),
                      ),
                      SlideInAnimation(
                        delay: const Duration(milliseconds: 200),
                        child: _buildStatsGrid(context),
                      ),
                      SizedBox(
                        height: ResponsiveHelper.getResponsivePadding(
                          context,
                          20,
                        ),
                      ),
                      SlideInAnimation(
                        delay: const Duration(milliseconds: 300),
                        child: _buildWeeklyProgress(context),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final padding = ResponsiveHelper.getScreenPadding(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        padding.left,
        ResponsiveHelper.getResponsivePadding(context, 10),
        padding.right,
        ResponsiveHelper.getResponsivePadding(context, 20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'My Profile',
            style: GoogleFonts.poppins(
              fontSize: ResponsiveHelper.getResponsiveFontSize(context, 24),
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Row(
            children: [
              GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const EditProfileScreen(),
                    ),
                  );
                },
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: ResponsiveHelper.getResponsivePadding(
                      context,
                      16,
                    ),
                    vertical: ResponsiveHelper.getResponsivePadding(context, 8),
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.edit,
                        color: Colors.white,
                        size: ResponsiveHelper.getIconSize(context, 16),
                      ),
                      SizedBox(
                        width: ResponsiveHelper.getResponsivePadding(
                          context,
                          6,
                        ),
                      ),
                      Text(
                        'Edit',
                        style: GoogleFonts.poppins(
                          fontSize: ResponsiveHelper.getResponsiveFontSize(
                            context,
                            14,
                          ),
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(
                width: ResponsiveHelper.getResponsivePadding(context, 12),
              ),
              GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SettingsScreen(),
                    ),
                  );
                },
                child: Container(
                  padding: EdgeInsets.all(
                    ResponsiveHelper.getResponsivePadding(context, 10),
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                  child: Icon(
                    Icons.settings,
                    color: Colors.white,
                    size: ResponsiveHelper.getIconSize(context, 20),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCard(BuildContext context) {
    return Consumer<ProfileProvider>(
      builder: (context, profileProvider, child) {
        final profile = profileProvider.userProfile;

        return AnimatedCard(
          onTap: () {
            HapticFeedback.lightImpact();
          },
          padding: EdgeInsets.all(
            ResponsiveHelper.getResponsivePadding(context, 24),
          ),
          borderRadius: BorderRadius.circular(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Avatar with Online Status
              Center(
                child: Stack(
                  children: [
                    Container(
                      width: ResponsiveHelper.getIconSize(context, 100),
                      height: ResponsiveHelper.getIconSize(context, 100),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF3E0),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          profile.avatar,
                          style: TextStyle(
                            fontSize: ResponsiveHelper.getResponsiveFontSize(
                              context,
                              60,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 0,
                      top: 0,
                      child: PulseAnimation(
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: const Color(0xFF4CAF50),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: ResponsiveHelper.getResponsivePadding(context, 20),
              ),

              // Name and Email
              Text(
                profile.name,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: ResponsiveHelper.getResponsiveFontSize(context, 24),
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).textTheme.titleLarge?.color,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(
                height: ResponsiveHelper.getResponsivePadding(context, 4),
              ),
              Text(
                profile.email,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: ResponsiveHelper.getResponsiveFontSize(context, 14),
                  color: Theme.of(context).textTheme.bodySmall?.color,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),

              SizedBox(
                height: ResponsiveHelper.getResponsivePadding(context, 16),
              ),

              // Online Badge
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: ResponsiveHelper.getResponsivePadding(
                    context,
                    12,
                  ),
                  vertical: ResponsiveHelper.getResponsivePadding(context, 6),
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF4CAF50).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFF4CAF50),
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(
                      width: ResponsiveHelper.getResponsivePadding(context, 6),
                    ),
                    Text(
                      'Online',
                      style: GoogleFonts.poppins(
                        fontSize: ResponsiveHelper.getResponsiveFontSize(
                          context,
                          13,
                        ),
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF4CAF50),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(
                height: ResponsiveHelper.getResponsivePadding(context, 24),
              ),

              // Study Level Section
              Column(
                children: [
                  Text(
                    'Study Level',
                    style: GoogleFonts.poppins(
                      fontSize: ResponsiveHelper.getResponsiveFontSize(
                        context,
                        13,
                      ),
                      color: Theme.of(context).textTheme.bodySmall?.color,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(
                    height: ResponsiveHelper.getResponsivePadding(context, 10),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: ResponsiveHelper.getResponsivePadding(
                        context,
                        20,
                      ),
                      vertical: ResponsiveHelper.getResponsivePadding(
                        context,
                        12,
                      ),
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6B5FFF).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFF6B5FFF).withValues(alpha: 0.3),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.school,
                          color: const Color(0xFF6B5FFF),
                          size: ResponsiveHelper.getIconSize(context, 20),
                        ),
                        SizedBox(
                          width: ResponsiveHelper.getResponsivePadding(
                            context,
                            10,
                          ),
                        ),
                        Text(
                          profile.studyLevel,
                          style: GoogleFonts.poppins(
                            fontSize: ResponsiveHelper.getResponsiveFontSize(
                              context,
                              15,
                            ),
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF6B5FFF),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatsGrid(BuildContext context) {
    final crossAxisCount = ResponsiveHelper.getCrossAxisCount(
      context,
      mobile: 2,
      tablet: 4,
      desktop: 4,
    );

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: crossAxisCount,
      mainAxisSpacing: ResponsiveHelper.getResponsivePadding(context, 12),
      crossAxisSpacing: ResponsiveHelper.getResponsivePadding(context, 12),
      childAspectRatio: ResponsiveHelper.isSmallMobile(context) ? 0.85 : 1.1,
      children: [
        Consumer<AppProvider>(
          builder: (context, appProvider, child) {
            return _buildStatCard(
              context,
              icon: Icons.access_time,
              value: '${appProvider.weeklyTotal}',
              label: 'Minutes/Week',
              color: const Color(0xFF6B5FFF),
              bgColor: Theme.of(
                context,
              ).colorScheme.primary.withValues(alpha: 0.1),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const WeeklyHistoryScreen(),
                  ),
                );
              },
            );
          },
        ),
        Consumer<AppProvider>(
          builder: (context, appProvider, child) {
            final growth = appProvider.growthPercentage;
            final isPositive = growth >= 0;
            return _buildStatCard(
              context,
              icon: Icons.trending_up,
              value: '${isPositive ? '+' : ''}${growth.toStringAsFixed(0)}%',
              label: 'Growth',
              color: isPositive ? const Color(0xFF4CAF50) : Colors.red,
              bgColor: (isPositive ? const Color(0xFF4CAF50) : Colors.red)
                  .withValues(alpha: 0.1),
            );
          },
        ),
        Consumer<ProfileProvider>(
          builder: (context, profileProvider, child) {
            return _buildStatCard(
              context,
              icon: Icons.calendar_today,
              value: '${profileProvider.userProfile.streakDays}',
              label: 'Day Streak',
              color: const Color(0xFFFF9800),
              bgColor: const Color(0xFFFF9800).withValues(alpha: 0.1),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const StreakCalendarScreen(),
                  ),
                );
              },
            );
          },
        ),
        Consumer<AchievementProvider>(
          builder: (context, achievementProvider, child) {
            return _buildStatCard(
              context,
              icon: Icons.emoji_events,
              value: '${achievementProvider.unlockedCount}',
              label: 'Achievements',
              color: const Color(0xFFFFA726),
              bgColor: const Color(0xFFFFA726).withValues(alpha: 0.1),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AchievementsScreen(),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required IconData icon,
    required String value,
    required String label,
    required Color color,
    required Color bgColor,
    VoidCallback? onTap,
  }) {
    return AnimatedCard(
      onTap: () {
        HapticFeedback.lightImpact();
        if (onTap != null) {
          onTap();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('$label: $value', style: GoogleFonts.poppins()),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          );
        }
      },
      padding: EdgeInsets.all(
        ResponsiveHelper.getResponsivePadding(context, 20),
      ),
      borderRadius: BorderRadius.circular(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(
              ResponsiveHelper.getResponsivePadding(context, 10),
            ),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: color,
              size: ResponsiveHelper.getIconSize(context, 24),
            ),
          ),
          SizedBox(height: ResponsiveHelper.getResponsivePadding(context, 12)),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: ResponsiveHelper.getResponsiveFontSize(context, 24),
              fontWeight: FontWeight.bold,
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
          ),
          SizedBox(height: ResponsiveHelper.getResponsivePadding(context, 4)),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: ResponsiveHelper.getResponsiveFontSize(context, 11),
              color: Theme.of(context).textTheme.bodySmall?.color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyProgress(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, appProvider, child) {
        final weeklyMinutes = appProvider.weeklyMinutes;
        final weeklyTotal = appProvider.weeklyTotal;

        // Safety check for empty data
        if (weeklyMinutes.isEmpty) {
          return const SizedBox.shrink();
        }

        // Find max value for chart scaling with a minimum of 60 minutes
        final maxMinutes = weeklyMinutes.reduce((a, b) => a > b ? a : b);
        final chartMaxY = (maxMinutes > 50 ? maxMinutes * 1.2 : 60.0)
            .toDouble();

        return AnimatedCard(
          onTap: () {
            HapticFeedback.lightImpact();
          },
          padding: EdgeInsets.all(
            ResponsiveHelper.getResponsivePadding(context, 20),
          ),
          borderRadius: BorderRadius.circular(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Weekly Progress',
                    style: GoogleFonts.poppins(
                      fontSize: ResponsiveHelper.getResponsiveFontSize(
                        context,
                        16,
                      ),
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).textTheme.headlineSmall?.color,
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: ResponsiveHelper.getResponsivePadding(
                        context,
                        12,
                      ),
                      vertical: ResponsiveHelper.getResponsivePadding(
                        context,
                        6,
                      ),
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6B5FFF).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.access_time,
                          size: ResponsiveHelper.getIconSize(context, 14),
                          color: const Color(0xFF6B5FFF),
                        ),
                        SizedBox(
                          width: ResponsiveHelper.getResponsivePadding(
                            context,
                            4,
                          ),
                        ),
                        Text(
                          '${appProvider.weeklyTotal} min this week',
                          style: GoogleFonts.poppins(
                            fontSize: ResponsiveHelper.getResponsiveFontSize(
                              context,
                              12,
                            ),
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF6B5FFF),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: ResponsiveHelper.getResponsivePadding(context, 20),
              ),
              SizedBox(
                height: ResponsiveHelper.getCardHeight(context, 200),
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: chartMaxY,
                    barTouchData: BarTouchData(
                      enabled: true,
                      touchTooltipData: BarTouchTooltipData(
                        getTooltipColor: (group) =>
                            Theme.of(context).brightness == Brightness.dark
                            ? Theme.of(context).cardColor
                            : const Color(0xFF2D3748),
                        tooltipRoundedRadius: 8,
                        getTooltipItem: (group, groupIndex, rod, rodIndex) {
                          final days = [
                            'Mon',
                            'Tue',
                            'Wed',
                            'Thu',
                            'Fri',
                            'Sat',
                            'Sun',
                          ];
                          return BarTooltipItem(
                            '${days[group.x.toInt()]}\n${rod.toY.toInt()} min',
                            GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          );
                        },
                      ),
                    ),
                    titlesData: FlTitlesData(
                      show: true,
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            const days = [
                              'Mon',
                              'Tue',
                              'Wed',
                              'Thu',
                              'Fri',
                              'Sat',
                              'Sun',
                            ];
                            if (value.toInt() >= 0 &&
                                value.toInt() < days.length) {
                              final isToday = _isToday(value.toInt());
                              return Padding(
                                padding: EdgeInsets.only(
                                  top: ResponsiveHelper.getResponsivePadding(
                                    context,
                                    8,
                                  ),
                                ),
                                child: Text(
                                  days[value.toInt()],
                                  style: GoogleFonts.poppins(
                                    fontSize:
                                        ResponsiveHelper.getResponsiveFontSize(
                                          context,
                                          10,
                                        ),
                                    fontWeight: isToday
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                    color: isToday
                                        ? const Color(0xFF6B5FFF)
                                        : Theme.of(
                                            context,
                                          ).textTheme.bodySmall?.color,
                                  ),
                                ),
                              );
                            }
                            return const SizedBox();
                          },
                        ),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      topTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                    ),
                    gridData: FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                    barGroups: List.generate(7, (index) {
                      final minutes = (index < weeklyMinutes.length)
                          ? weeklyMinutes[index].toDouble()
                          : 0.0;
                      final isToday = _isToday(index);
                      return _buildBarGroup(index, minutes, isToday);
                    }),
                  ),
                ),
              ),
              SizedBox(
                height: ResponsiveHelper.getResponsivePadding(context, 16),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFF6B5FFF), Color(0xFF8B7FFF)],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(
                        width: ResponsiveHelper.getResponsivePadding(
                          context,
                          8,
                        ),
                      ),
                      Text(
                        'Study Time',
                        style: GoogleFonts.poppins(
                          fontSize: ResponsiveHelper.getResponsiveFontSize(
                            context,
                            13,
                          ),
                          color: Theme.of(context).textTheme.bodySmall?.color,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    'Total: $weeklyTotal minutes',
                    style: GoogleFonts.poppins(
                      fontSize: ResponsiveHelper.getResponsiveFontSize(
                        context,
                        13,
                      ),
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).textTheme.headlineSmall?.color,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  bool _isToday(int dayIndex) {
    final now = DateTime.now();
    final weekday = now.weekday; // 1 = Monday, 7 = Sunday
    final todayIndex = weekday - 1; // Convert to 0-6 index
    return dayIndex == todayIndex;
  }

  BarChartGroupData _buildBarGroup(int x, double y, bool isToday) {
    return BarChartGroupData(
      x: x,
      barRods: [
        if (y > 0)
          BarChartRodData(
            toY: y,
            gradient: isToday
                ? const LinearGradient(
                    colors: [Color(0xFF4CAF50), Color(0xFF66BB6A)],
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                  )
                : const LinearGradient(
                    colors: [Color(0xFF6B5FFF), Color(0xFF8B7FFF)],
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                  ),
            width: 20,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(6),
              topRight: Radius.circular(6),
            ),
          ),
      ],
    );
  }
}
