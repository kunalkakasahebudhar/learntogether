import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:learntogether/shared/widgets/animated_widgets.dart';
import 'package:learntogether/core/utils/responsive_helper.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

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
                decoration: const BoxDecoration(
                  color: Color(0xFFF8F9FE),
                  borderRadius: BorderRadius.only(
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
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Edit profile', style: GoogleFonts.poppins()),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              );
            },
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: ResponsiveHelper.getResponsivePadding(context, 16),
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
                    width: ResponsiveHelper.getResponsivePadding(context, 6),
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
        ],
      ),
    );
  }

  Widget _buildProfileCard(BuildContext context) {
    return AnimatedCard(
      onTap: () {
        HapticFeedback.lightImpact();
      },
      padding: EdgeInsets.all(
        ResponsiveHelper.getResponsivePadding(context, 24),
      ),
      borderRadius: BorderRadius.circular(24),
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                width: ResponsiveHelper.getIconSize(context, 100),
                height: ResponsiveHelper.getIconSize(context, 100),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3E0),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Center(
                  child: Text(
                    '👩',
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
          SizedBox(height: ResponsiveHelper.getResponsivePadding(context, 16)),
          Text(
            'Alex Johnson',
            style: GoogleFonts.poppins(
              fontSize: ResponsiveHelper.getResponsiveFontSize(context, 22),
              fontWeight: FontWeight.bold,
              color: const Color(0xFF2D3748),
            ),
          ),
          SizedBox(height: ResponsiveHelper.getResponsivePadding(context, 4)),
          Text(
            'student@university.edu',
            style: GoogleFonts.poppins(
              fontSize: ResponsiveHelper.getResponsiveFontSize(context, 14),
              color: const Color(0xFF6B7280),
            ),
          ),
          SizedBox(height: ResponsiveHelper.getResponsivePadding(context, 16)),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: ResponsiveHelper.getResponsivePadding(context, 12),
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
          SizedBox(height: ResponsiveHelper.getResponsivePadding(context, 20)),
          _buildStudyLevel(context),
          SizedBox(height: ResponsiveHelper.getResponsivePadding(context, 16)),
          _buildInterestedSubjects(context),
        ],
      ),
    );
  }

  Widget _buildStudyLevel(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Study Level',
          style: GoogleFonts.poppins(
            fontSize: ResponsiveHelper.getResponsiveFontSize(context, 13),
            color: const Color(0xFF6B7280),
          ),
        ),
        SizedBox(height: ResponsiveHelper.getResponsivePadding(context, 8)),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: ResponsiveHelper.getResponsivePadding(context, 16),
            vertical: ResponsiveHelper.getResponsivePadding(context, 10),
          ),
          decoration: BoxDecoration(
            color: const Color(0xFF6B5FFF).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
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
                size: ResponsiveHelper.getIconSize(context, 18),
              ),
              SizedBox(
                width: ResponsiveHelper.getResponsivePadding(context, 8),
              ),
              Text(
                'College',
                style: GoogleFonts.poppins(
                  fontSize: ResponsiveHelper.getResponsiveFontSize(context, 14),
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF6B5FFF),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInterestedSubjects(BuildContext context) {
    final subjects = ['Mathematics', 'Physics', 'Computer Science'];
    final colors = [
      const Color(0xFFE1BEE7),
      const Color(0xFFBBDEFB),
      const Color(0xFFC8E6C9),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Interested Subjects',
          style: GoogleFonts.poppins(
            fontSize: ResponsiveHelper.getResponsiveFontSize(context, 13),
            color: const Color(0xFF6B7280),
          ),
        ),
        SizedBox(height: ResponsiveHelper.getResponsivePadding(context, 8)),
        Wrap(
          spacing: ResponsiveHelper.getResponsivePadding(context, 8),
          runSpacing: ResponsiveHelper.getResponsivePadding(context, 8),
          children: List.generate(subjects.length, (index) {
            return GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      subjects[index],
                      style: GoogleFonts.poppins(),
                    ),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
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
                  color: colors[index],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  subjects[index],
                  style: GoogleFonts.poppins(
                    fontSize: ResponsiveHelper.getResponsiveFontSize(
                      context,
                      13,
                    ),
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF2D3748),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildStatsGrid(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                context,
                icon: Icons.access_time,
                value: '180',
                label: 'Minutes/Week',
                color: const Color(0xFF6B5FFF),
                bgColor: const Color(0xFFE8E5FF),
              ),
            ),
            SizedBox(width: ResponsiveHelper.getResponsivePadding(context, 12)),
            Expanded(
              child: _buildStatCard(
                context,
                icon: Icons.trending_up,
                value: '+25%',
                label: 'Growth',
                color: const Color(0xFF4CAF50),
                bgColor: const Color(0xFFE8F5E9),
              ),
            ),
          ],
        ),
        SizedBox(height: ResponsiveHelper.getResponsivePadding(context, 12)),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                context,
                icon: Icons.calendar_today,
                value: '12',
                label: 'Day Streak',
                color: const Color(0xFFFF9800),
                bgColor: const Color(0xFFFFF3E0),
              ),
            ),
            SizedBox(width: ResponsiveHelper.getResponsivePadding(context, 12)),
            Expanded(
              child: _buildStatCard(
                context,
                icon: Icons.emoji_events,
                value: '8',
                label: 'Achievements',
                color: const Color(0xFFFFA726),
                bgColor: const Color(0xFFFFF3E0),
              ),
            ),
          ],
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
  }) {
    return AnimatedCard(
      onTap: () {
        HapticFeedback.lightImpact();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$label: $value', style: GoogleFonts.poppins()),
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
              color: const Color(0xFF2D3748),
            ),
          ),
          SizedBox(height: ResponsiveHelper.getResponsivePadding(context, 4)),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: ResponsiveHelper.getResponsiveFontSize(context, 11),
              color: const Color(0xFF6B7280),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyProgress(BuildContext context) {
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
          Text(
            'Weekly Progress',
            style: GoogleFonts.poppins(
              fontSize: ResponsiveHelper.getResponsiveFontSize(context, 16),
              fontWeight: FontWeight.bold,
              color: const Color(0xFF2D3748),
            ),
          ),
          SizedBox(height: ResponsiveHelper.getResponsivePadding(context, 20)),
          SizedBox(
            height: ResponsiveHelper.getCardHeight(context, 200),
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: 150,
                barTouchData: BarTouchData(enabled: false),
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
                              fontSize: ResponsiveHelper.getResponsiveFontSize(
                                context,
                                10,
                              ),
                              color: const Color(0xFF6B7280),
                            ),
                          ),
                        );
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
                barGroups: [
                  _buildBarGroup(0, 90),
                  _buildBarGroup(1, 120),
                  _buildBarGroup(2, 60),
                  _buildBarGroup(3, 100),
                  _buildBarGroup(4, 150),
                  _buildBarGroup(5, 130),
                  _buildBarGroup(6, 80),
                ],
              ),
            ),
          ),
          SizedBox(height: ResponsiveHelper.getResponsivePadding(context, 16)),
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
                    width: ResponsiveHelper.getResponsivePadding(context, 8),
                  ),
                  Text(
                    'Study Time',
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
              Text(
                'Total: 640 minutes',
                style: GoogleFonts.poppins(
                  fontSize: ResponsiveHelper.getResponsiveFontSize(context, 13),
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF2D3748),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  BarChartGroupData _buildBarGroup(int x, double y) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          gradient: const LinearGradient(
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
