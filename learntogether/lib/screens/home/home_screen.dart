import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:learntogether/constants/colors.dart';
import 'package:learntogether/providers/home_provider.dart';
import 'package:learntogether/providers/message_provider.dart';
import 'package:learntogether/providers/notification_provider.dart';
import 'package:learntogether/screens/home/widgets/bottom_nav_bar.dart';
import 'package:learntogether/screens/profile/profile_screen.dart';
import 'package:learntogether/screens/messages/messages_screen.dart';
import 'package:learntogether/screens/meetings/meetings_screen.dart';
import 'package:learntogether/screens/notifications/notifications_screen.dart';
import 'package:learntogether/shared/widgets/animated_widgets.dart';
import 'package:learntogether/core/utils/responsive_helper.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<HomeProvider>(
      builder: (context, homeProvider, child) {
        return Scaffold(
          backgroundColor: const Color(
            0xFFF8F9FE,
          ), // Light Blue Grey Background
          body: SafeArea(
            bottom: false,
            child: Stack(
              children: [
                _buildBody(context, homeProvider.selectedIndex),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: CustomBottomNavBar(
                    selectedIndex: homeProvider.selectedIndex,
                    onItemTapped: (index) {
                      HapticFeedback.lightImpact();
                      homeProvider.setIndex(index);
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, int selectedIndex) {
    switch (selectedIndex) {
      case 0:
        return _buildHomeContent(context);
      case 1:
        return const MeetingsScreen();
      case 2:
        return const MessagesScreen();
      case 3:
        return const ProfileScreen();
      default:
        return Center(
          child: Text(
            'Coming Soon',
            style: GoogleFonts.poppins(fontSize: 18, color: AppColors.textGrey),
          ),
        );
    }
  }

  Widget _buildHomeContent(BuildContext context) {
    final padding = ResponsiveHelper.getScreenPadding(context);

    return Column(
      children: [
        FadeInAnimation(
          duration: const Duration(milliseconds: 400),
          child: _buildGradientHeader(context),
        ),
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              padding.left,
              ResponsiveHelper.getResponsivePadding(context, 20),
              padding.right,
              120,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SlideInAnimation(
                  delay: const Duration(milliseconds: 100),
                  child: _buildStudyGoalCard(context),
                ),
                SizedBox(
                  height: ResponsiveHelper.getResponsivePadding(context, 24),
                ),
                SlideInAnimation(
                  delay: const Duration(milliseconds: 200),
                  child: _buildSectionHeader(context, 'Quick Actions'),
                ),
                SizedBox(
                  height: ResponsiveHelper.getResponsivePadding(context, 16),
                ),
                SlideInAnimation(
                  delay: const Duration(milliseconds: 300),
                  child: _buildQuickActions(context),
                ),
                SizedBox(
                  height: ResponsiveHelper.getResponsivePadding(context, 32),
                ),
                SlideInAnimation(
                  delay: const Duration(milliseconds: 400),
                  child: Consumer<HomeProvider>(
                    builder: (context, homeProvider, child) {
                      return Consumer<MessageProvider>(
                        builder: (context, messageProvider, child) {
                          return _buildSectionHeaderWithViewAll(
                            context,
                            'Online Study Partners',
                            onViewAll: () {
                              messageProvider.setDirectChatsSelected(true);
                              homeProvider.setIndex(2);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Opening Messages',
                                    style: GoogleFonts.poppins(),
                                  ),
                                  behavior: SnackBarBehavior.floating,
                                  duration: const Duration(seconds: 1),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
                SizedBox(
                  height: ResponsiveHelper.getResponsivePadding(context, 16),
                ),
                _buildOnlineStudyPartners(context),
                SizedBox(
                  height: ResponsiveHelper.getResponsivePadding(context, 32),
                ),
                SlideInAnimation(
                  delay: const Duration(milliseconds: 600),
                  child: Consumer<HomeProvider>(
                    builder: (context, homeProvider, child) {
                      return _buildSectionHeaderWithViewAll(
                        context,
                        'Upcoming Sessions',
                        onViewAll: () {
                          homeProvider.setIndex(1);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Opening Meetings',
                                style: GoogleFonts.poppins(),
                              ),
                              behavior: SnackBarBehavior.floating,
                              duration: const Duration(seconds: 1),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                SizedBox(
                  height: ResponsiveHelper.getResponsivePadding(context, 16),
                ),
                _buildUpcomingSessions(context),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGradientHeader(BuildContext context) {
    final padding = ResponsiveHelper.getScreenPadding(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        padding.left,
        ResponsiveHelper.getResponsivePadding(context, 20),
        padding.right,
        ResponsiveHelper.getResponsivePadding(context, 30),
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF6B5FFF), Color(0xFF4CAF50)],
          begin: Alignment.topLeft,
          end: Alignment.topRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    'Hello, Alex! 👋',
                    style: GoogleFonts.poppins(
                      fontSize: ResponsiveHelper.getResponsiveFontSize(
                        context,
                        24,
                      ),
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                Consumer<NotificationProvider>(
                  builder: (context, notificationProvider, child) {
                    return GestureDetector(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const NotificationsScreen(),
                          ),
                        );
                      },
                      child: Stack(
                        children: [
                          Container(
                            padding: EdgeInsets.all(
                              ResponsiveHelper.getResponsivePadding(
                                context,
                                10,
                              ),
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.notifications_outlined,
                              color: Colors.white,
                              size: ResponsiveHelper.getIconSize(context, 24),
                            ),
                          ),
                          if (notificationProvider.unreadCount > 0)
                            Positioned(
                              right: 8,
                              top: 8,
                              child: PulseAnimation(
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 1.5,
                                    ),
                                  ),
                                  constraints: const BoxConstraints(
                                    minWidth: 18,
                                    minHeight: 18,
                                  ),
                                  child: Text(
                                    '${notificationProvider.unreadCount}',
                                    style: GoogleFonts.poppins(
                                      fontSize:
                                          ResponsiveHelper.getResponsiveFontSize(
                                            context,
                                            10,
                                          ),
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              "Let's make today productive!",
              style: GoogleFonts.poppins(
                fontSize: ResponsiveHelper.getResponsiveFontSize(context, 14),
                color: Colors.white.withOpacity(0.9),
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStudyGoalCard(BuildContext context) {
    return AnimatedCard(
      onTap: () {
        HapticFeedback.lightImpact();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Study goal details', style: GoogleFonts.poppins()),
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(
                        ResponsiveHelper.getResponsivePadding(context, 10),
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6B5FFF),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.track_changes,
                        color: Colors.white,
                        size: ResponsiveHelper.getIconSize(context, 24),
                      ),
                    ),
                    SizedBox(
                      width: ResponsiveHelper.getResponsivePadding(context, 12),
                    ),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Today's Study Goal",
                            style: GoogleFonts.poppins(
                              fontSize: ResponsiveHelper.getResponsiveFontSize(
                                context,
                                16,
                              ),
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF2D3748),
                            ),
                          ),
                          Text(
                            '45 / 120 minutes',
                            style: GoogleFonts.poppins(
                              fontSize: ResponsiveHelper.getResponsiveFontSize(
                                context,
                                13,
                              ),
                              color: AppColors.textGrey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '38%',
                style: GoogleFonts.poppins(
                  fontSize: ResponsiveHelper.getResponsiveFontSize(context, 24),
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF6B5FFF),
                ),
              ),
            ],
          ),
          SizedBox(height: ResponsiveHelper.getResponsivePadding(context, 16)),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: 0.38,
              minHeight: 8,
              backgroundColor: const Color(0xFFE8E8E8),
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFF6B5FFF),
              ),
            ),
          ),
          SizedBox(height: ResponsiveHelper.getResponsivePadding(context, 20)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: _buildStatItem(
                  context,
                  Icons.access_time,
                  '180',
                  'This Week',
                ),
              ),
              Expanded(
                child: _buildStatItem(
                  context,
                  Icons.trending_up,
                  '+25%',
                  'Growth',
                ),
              ),
              Expanded(
                child: _buildStatItem(
                  context,
                  Icons.local_fire_department,
                  '12',
                  'Streak Days',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context,
    IconData icon,
    String value,
    String label,
  ) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: ResponsiveHelper.getIconSize(context, 18),
              color: AppColors.textGrey,
            ),
            SizedBox(width: ResponsiveHelper.getResponsivePadding(context, 4)),
            Flexible(
              child: Text(
                value,
                style: GoogleFonts.poppins(
                  fontSize: ResponsiveHelper.getResponsiveFontSize(context, 16),
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF2D3748),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: ResponsiveHelper.getResponsivePadding(context, 4)),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: ResponsiveHelper.getResponsiveFontSize(context, 11),
            color: AppColors.textGrey,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: ResponsiveHelper.getResponsiveFontSize(context, 18),
        fontWeight: FontWeight.bold,
        color: const Color(0xFF2D3748),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Consumer<HomeProvider>(
      builder: (context, homeProvider, child) {
        return Consumer<MessageProvider>(
          builder: (context, messageProvider, child2) {
            return LayoutBuilder(
              builder: (context, constraints) {
                // Responsive layout for quick actions
                final isSmallScreen = constraints.maxWidth < 360;

                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              HapticFeedback.mediumImpact();
                              messageProvider.setDirectChatsSelected(true);
                              homeProvider.setIndex(2);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Opening Direct Chats',
                                    style: GoogleFonts.poppins(),
                                  ),
                                  behavior: SnackBarBehavior.floating,
                                  duration: const Duration(seconds: 1),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              );
                            },
                            child: _buildQuickActionCard(
                              context,
                              Icons.chat_bubble_outline,
                              isSmallScreen ? 'Chat' : 'One-to-One\nChat',
                              const Color(0xFF2196F3),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: ResponsiveHelper.getResponsivePadding(
                            context,
                            12,
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              HapticFeedback.mediumImpact();
                              messageProvider.setDirectChatsSelected(false);
                              homeProvider.setIndex(2);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Opening Study Room Groups',
                                    style: GoogleFonts.poppins(),
                                  ),
                                  behavior: SnackBarBehavior.floating,
                                  duration: const Duration(seconds: 1),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              );
                            },
                            child: _buildQuickActionCard(
                              context,
                              Icons.groups_outlined,
                              isSmallScreen ? 'Rooms' : 'Study Rooms',
                              const Color(0xFF9C27B0),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: ResponsiveHelper.getResponsivePadding(
                            context,
                            12,
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              HapticFeedback.mediumImpact();
                              homeProvider.setIndex(1);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Opening Meetings',
                                    style: GoogleFonts.poppins(),
                                  ),
                                  behavior: SnackBarBehavior.floating,
                                  duration: const Duration(seconds: 1),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              );
                            },
                            child: _buildQuickActionCard(
                              context,
                              Icons.calendar_today_outlined,
                              'Meetings',
                              const Color(0xFFFF5722),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildQuickActionCard(
    BuildContext context,
    IconData icon,
    String title,
    Color color,
  ) {
    return Container(
      padding: EdgeInsets.all(
        ResponsiveHelper.getResponsivePadding(context, 16),
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: EdgeInsets.all(
              ResponsiveHelper.getResponsivePadding(context, 10),
            ),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: ResponsiveHelper.getIconSize(context, 24),
            ),
          ),
          SizedBox(height: ResponsiveHelper.getResponsivePadding(context, 10)),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: ResponsiveHelper.getResponsiveFontSize(context, 13),
              fontWeight: FontWeight.w600,
              color: const Color(0xFF2D3748),
              height: 1.3,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeaderWithViewAll(
    BuildContext context,
    String title, {
    VoidCallback? onViewAll,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: ResponsiveHelper.getResponsiveFontSize(context, 18),
              fontWeight: FontWeight.bold,
              color: const Color(0xFF2D3748),
            ),
          ),
        ),
        GestureDetector(
          onTap: () {
            HapticFeedback.lightImpact();
            if (onViewAll != null) {
              onViewAll();
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'View all $title',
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
          child: Text(
            'View All',
            style: GoogleFonts.poppins(
              fontSize: ResponsiveHelper.getResponsiveFontSize(context, 13),
              fontWeight: FontWeight.w600,
              color: const Color(0xFF6B5FFF),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOnlineStudyPartners(BuildContext context) {
    final partners = [
      {
        'name': 'Sarah Lee',
        'subject': 'Mathematics',
        'status': 'Studying',
        'color': const Color(0xFF4CAF50),
        'avatar': '👩',
      },
      {
        'name': 'Mike Chen',
        'subject': 'Physics',
        'status': 'Available',
        'color': const Color(0xFF2196F3),
        'avatar': '👨',
      },
      {
        'name': 'Emma Wilson',
        'subject': 'Chemistry',
        'status': 'In a call',
        'color': const Color(0xFFFF9800),
        'avatar': '👩',
      },
      {
        'name': 'David Kim',
        'subject': 'CS',
        'status': 'Available',
        'color': const Color(0xFF2196F3),
        'avatar': '👨',
      },
    ];

    return Column(
      children: partners.asMap().entries.map((entry) {
        final index = entry.key;
        final partner = entry.value;

        return StaggeredListAnimation(
          index: index,
          delay: const Duration(milliseconds: 50),
          child: Padding(
            padding: EdgeInsets.only(
              bottom: ResponsiveHelper.getResponsivePadding(context, 12),
            ),
            child: AnimatedCard(
              onTap: () {
                HapticFeedback.mediumImpact();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Connect with ${partner['name']}',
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
              child: Row(
                children: [
                  Stack(
                    children: [
                      Container(
                        width: ResponsiveHelper.getIconSize(context, 50),
                        height: ResponsiveHelper.getIconSize(context, 50),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0F0F0),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(
                            partner['avatar'] as String,
                            style: TextStyle(
                              fontSize: ResponsiveHelper.getResponsiveFontSize(
                                context,
                                24,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: partner['color'] as Color,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    width: ResponsiveHelper.getResponsivePadding(context, 12),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          partner['name'] as String,
                          style: GoogleFonts.poppins(
                            fontSize: ResponsiveHelper.getResponsiveFontSize(
                              context,
                              15,
                            ),
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF2D3748),
                          ),
                        ),
                        Text(
                          partner['subject'] as String,
                          style: GoogleFonts.poppins(
                            fontSize: ResponsiveHelper.getResponsiveFontSize(
                              context,
                              13,
                            ),
                            color: AppColors.textGrey,
                          ),
                        ),
                      ],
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
                      color: (partner['color'] as Color).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      partner['status'] as String,
                      style: GoogleFonts.poppins(
                        fontSize: ResponsiveHelper.getResponsiveFontSize(
                          context,
                          11,
                        ),
                        fontWeight: FontWeight.w600,
                        color: partner['color'] as Color,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildUpcomingSessions(BuildContext context) {
    final sessions = [
      {
        'title': 'Physics Study Group',
        'time': 'Today at 4:00 PM',
        'icon': Icons.science_outlined,
        'color': const Color(0xFF2196F3),
        'buttonText': 'Join',
      },
      {
        'title': 'Math Problem Solving',
        'time': 'Tomorrow at 10:00 AM',
        'icon': Icons.calculate_outlined,
        'color': const Color(0xFF9C27B0),
        'buttonText': 'Remind',
      },
    ];

    return Column(
      children: sessions.asMap().entries.map((entry) {
        final index = entry.key;
        final session = entry.value;

        return StaggeredListAnimation(
          index: index,
          delay: const Duration(milliseconds: 50),
          child: Padding(
            padding: EdgeInsets.only(
              bottom: ResponsiveHelper.getResponsivePadding(context, 12),
            ),
            child: AnimatedCard(
              padding: EdgeInsets.all(
                ResponsiveHelper.getResponsivePadding(context, 16),
              ),
              color: (session['color'] as Color).withOpacity(0.05),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: (session['color'] as Color).withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(
                      ResponsiveHelper.getResponsivePadding(context, 12),
                    ),
                    decoration: BoxDecoration(
                      color: session['color'] as Color,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      session['icon'] as IconData,
                      color: Colors.white,
                      size: ResponsiveHelper.getIconSize(context, 24),
                    ),
                  ),
                  SizedBox(
                    width: ResponsiveHelper.getResponsivePadding(context, 12),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          session['title'] as String,
                          style: GoogleFonts.poppins(
                            fontSize: ResponsiveHelper.getResponsiveFontSize(
                              context,
                              15,
                            ),
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF2D3748),
                          ),
                        ),
                        Text(
                          session['time'] as String,
                          style: GoogleFonts.poppins(
                            fontSize: ResponsiveHelper.getResponsiveFontSize(
                              context,
                              12,
                            ),
                            color: AppColors.textGrey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      HapticFeedback.mediumImpact();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '${session['buttonText']} - ${session['title']}',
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
                      backgroundColor: session['color'] as Color,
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
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      session['buttonText'] as String,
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
            ),
          ),
        );
      }).toList(),
    );
  }
}
