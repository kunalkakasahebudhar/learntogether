import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:learntogether/constants/colors.dart';
import 'package:learntogether/providers/home_provider.dart';
import 'package:learntogether/providers/message_provider.dart';
import 'package:learntogether/providers/meeting_provider.dart';
import 'package:learntogether/providers/app_provider.dart';
import 'package:learntogether/providers/profile_provider.dart';
import 'package:learntogether/models/user_profile.dart';
import 'package:learntogether/screens/home/widgets/bottom_nav_bar.dart';
import 'package:learntogether/screens/profile/profile_screen.dart';
import 'package:learntogether/screens/messages/messages_screen.dart';
import 'package:learntogether/screens/messages/chat_detail_screen.dart';
import 'package:learntogether/screens/meetings/meetings_screen.dart';
import 'package:learntogether/screens/focus/focus_screen.dart';
import 'package:learntogether/screens/home/today_goals_screen.dart';
import 'package:learntogether/shared/widgets/animated_widgets.dart';
import 'package:learntogether/core/utils/responsive_helper.dart';

import 'package:learntogether/providers/settings_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin

    // Check goal completion - use listen: false to prevent rebuilds
    final settingsProvider = Provider.of<SettingsProvider>(
      context,
      listen: false,
    );
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    appProvider.checkGoalCompletion(settingsProvider.dailyGoalMinutes);

    return Consumer<HomeProvider>(
      builder: (context, homeProvider, child) {
        return PopScope(
          canPop: homeProvider.selectedIndex == 0,
          onPopInvoked: (didPop) {
            if (!didPop && homeProvider.selectedIndex != 0) {
              // If we're not on home tab, go to home tab instead of exiting
              homeProvider.setIndex(0);
            }
          },
          child: Scaffold(
            resizeToAvoidBottomInset: false,
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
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
      case 4:
        return const FocusScreen();
      default:
        return Center(
          child: Text(
            'Coming Soon',
            style: GoogleFonts.poppins(
              fontSize: 18,
              color: Theme.of(context).textTheme.bodySmall?.color,
            ),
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
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGradientHeader(BuildContext context) {
    final padding = ResponsiveHelper.getScreenPadding(context);
    final isSmallMobile = ResponsiveHelper.isSmallMobile(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        padding.left,
        ResponsiveHelper.getResponsivePadding(context, isSmallMobile ? 16 : 20),
        padding.right,
        ResponsiveHelper.getResponsivePadding(context, isSmallMobile ? 24 : 30),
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
        child: Consumer<ProfileProvider>(
          builder: (context, profileProvider, child) {
            final firstName = profileProvider.userProfile.name.split(' ').first;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        'Hello, $firstName! 👋',
                        style: GoogleFonts.poppins(
                          fontSize: ResponsiveHelper.getResponsiveFontSize(
                            context,
                            isSmallMobile ? 20 : 24,
                          ),
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: ResponsiveHelper.getResponsivePadding(context, 6),
                ),
                Text(
                  "Let's make today productive!",
                  style: GoogleFonts.poppins(
                    fontSize: ResponsiveHelper.getResponsiveFontSize(
                      context,
                      isSmallMobile ? 12 : 14,
                    ),
                    color: Colors.white.withValues(alpha: 0.9),
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildStudyGoalCard(BuildContext context) {
    return Consumer<MeetingProvider>(
      builder: (context, meetingProvider, child) {
        final todayGoals = meetingProvider.getTodayGoals();
        final completionPercentage = meetingProvider
            .getTodayCompletionPercentage();
        final completedCount = todayGoals.where((g) => g.isCompleted).length;
        final totalGoals = todayGoals.length;

        return AnimatedCard(
          onTap: () {
            HapticFeedback.lightImpact();
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const TodayGoalsScreen()),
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
                          width: ResponsiveHelper.getResponsivePadding(
                            context,
                            12,
                          ),
                        ),
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Today's Study Goals",
                                style: GoogleFonts.poppins(
                                  fontSize:
                                      ResponsiveHelper.getResponsiveFontSize(
                                        context,
                                        16,
                                      ),
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(
                                    context,
                                  ).textTheme.titleLarge?.color,
                                ),
                              ),
                              Text(
                                totalGoals == 0
                                    ? 'No goals set'
                                    : '$completedCount / $totalGoals completed',
                                style: GoogleFonts.poppins(
                                  fontSize:
                                      ResponsiveHelper.getResponsiveFontSize(
                                        context,
                                        13,
                                      ),
                                  color: Theme.of(
                                    context,
                                  ).textTheme.bodySmall?.color,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${(completionPercentage * 100).toInt()}%',
                    style: GoogleFonts.poppins(
                      fontSize: ResponsiveHelper.getResponsiveFontSize(
                        context,
                        24,
                      ),
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF6B5FFF),
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: ResponsiveHelper.getResponsivePadding(context, 16),
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: completionPercentage,
                  minHeight: 8,
                  backgroundColor: Theme.of(
                    context,
                  ).dividerColor.withValues(alpha: 0.1),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
              SizedBox(
                height: ResponsiveHelper.getResponsivePadding(context, 20),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Consumer<AppProvider>(
                    builder: (context, appProvider, child) {
                      return _buildStatItem(
                        context,
                        Icons.access_time,
                        '${appProvider.getCurrentSessionMinutes()}',
                        'Minutes Today',
                      );
                    },
                  ),
                  _buildStatItem(
                    context,
                    Icons.task_alt,
                    '$completedCount',
                    'Completed',
                  ),
                  _buildStatItem(
                    context,
                    Icons.flag_outlined,
                    '$totalGoals',
                    'Total Goals',
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatItem(
    BuildContext context,
    IconData icon,
    String value,
    String label,
  ) {
    final isSmallMobile = ResponsiveHelper.isSmallMobile(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: ResponsiveHelper.getIconSize(
                context,
                isSmallMobile ? 16 : 18,
              ),
              color: Theme.of(context).textTheme.bodySmall?.color,
            ),
            SizedBox(width: ResponsiveHelper.getResponsivePadding(context, 4)),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: ResponsiveHelper.getResponsiveFontSize(
                  context,
                  isSmallMobile ? 14 : 16,
                ),
                fontWeight: FontWeight.bold,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        SizedBox(height: ResponsiveHelper.getResponsivePadding(context, 4)),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: ResponsiveHelper.getResponsiveFontSize(
              context,
              isSmallMobile ? 10 : 11,
            ),
            color: Theme.of(context).textTheme.bodySmall?.color,
          ),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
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
        color: Theme.of(context).textTheme.headlineSmall?.color,
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Consumer<HomeProvider>(
      builder: (context, homeProvider, child) {
        return Consumer<MessageProvider>(
          builder: (context, messageProvider, child2) {
            final isSmallMobile = ResponsiveHelper.isSmallMobile(context);
            final screenWidth = ResponsiveHelper.getScreenWidth(context);

            return LayoutBuilder(
              builder: (context, constraints) {
                // Calculate card width based on available space
                final horizontalPadding = ResponsiveHelper.getResponsivePadding(
                  context,
                  12,
                );
                final availableWidth = constraints.maxWidth;
                // ignore: unused_local_variable
                final cardWidth =
                    (availableWidth - (2 * horizontalPadding)) / 3;

                return GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 3,
                  mainAxisSpacing: ResponsiveHelper.getResponsivePadding(
                    context,
                    12,
                  ),
                  crossAxisSpacing: ResponsiveHelper.getResponsivePadding(
                    context,
                    12,
                  ),
                  childAspectRatio: isSmallMobile
                      ? 0.85
                      : (screenWidth < 380 ? 0.9 : 1.0),
                  children: [
                    GestureDetector(
                      onTap: () {
                        HapticFeedback.mediumImpact();
                        messageProvider.setDirectChatsSelected(true);
                        homeProvider.setIndex(2);
                      },
                      child: _buildQuickActionCard(
                        context,
                        Icons.chat_bubble_outline,
                        'One-to-\nOne',
                        const Color(0xFF2196F3),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        HapticFeedback.mediumImpact();
                        messageProvider.setDirectChatsSelected(false);
                        homeProvider.setIndex(2);
                      },
                      child: _buildQuickActionCard(
                        context,
                        Icons.groups_outlined,
                        'Study',
                        const Color(0xFF9C27B0),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        HapticFeedback.mediumImpact();
                        homeProvider.setIndex(1);
                      },
                      child: _buildQuickActionCard(
                        context,
                        Icons.calendar_today_outlined,
                        'Meetings',
                        const Color(0xFFFF5722),
                      ),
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
    final isSmallMobile = ResponsiveHelper.isSmallMobile(context);
    final screenWidth = ResponsiveHelper.getScreenWidth(context);

    return Container(
      padding: EdgeInsets.all(
        ResponsiveHelper.getResponsivePadding(context, isSmallMobile ? 12 : 14),
      ),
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
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: EdgeInsets.all(
              ResponsiveHelper.getResponsivePadding(
                context,
                isSmallMobile ? 8 : 10,
              ),
            ),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: ResponsiveHelper.getIconSize(
                context,
                isSmallMobile ? 20 : 24,
              ),
            ),
          ),
          SizedBox(
            height: ResponsiveHelper.getResponsivePadding(
              context,
              isSmallMobile ? 6 : 8,
            ),
          ),
          Flexible(
            child: Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: ResponsiveHelper.getResponsiveFontSize(
                  context,
                  isSmallMobile ? 11 : (screenWidth < 380 ? 12 : 13),
                ),
                fontWeight: FontWeight.w600,
                color: Theme.of(context).textTheme.titleSmall?.color,
                height: 1.2,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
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
              color: Theme.of(context).textTheme.headlineSmall?.color,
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
    final profileProvider = Provider.of<ProfileProvider>(
      context,
      listen: false,
    );

    return Consumer<MessageProvider>(
      builder: (context, messageProvider, child) {
        // Get UIDs of people the user has direct chats with
        final friendUids = messageProvider.messages
            .map((m) => m.senderId)
            .toList();

        if (friendUids.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Text(
                'Start a chat to see online partners',
                style: GoogleFonts.poppins(
                  color: AppColors.textGrey,
                  fontSize: 13,
                ),
              ),
            ),
          );
        }

        return StreamBuilder<List<UserProfile>>(
          stream: profileProvider.getOnlineFriendsStream(friendUids),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final partners = snapshot.data ?? [];

            if (partners.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    'No study partners online right now',
                    style: GoogleFonts.poppins(
                      color: AppColors.textGrey,
                      fontSize: 13,
                    ),
                  ),
                ),
              );
            }

            return Column(
              children: partners.asMap().entries.map((entry) {
                final index = entry.key;
                final partner = entry.value;

                return StaggeredListAnimation(
                  index: index,
                  delay: const Duration(milliseconds: 50),
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: ResponsiveHelper.getResponsivePadding(
                        context,
                        12,
                      ),
                    ),
                    child: AnimatedCard(
                      onTap: () {
                        HapticFeedback.mediumImpact();

                        // Generate proper chat ID
                        final currentUid =
                            FirebaseAuth.instance.currentUser?.uid;
                        if (currentUid == null) return;

                        final ids = [currentUid, partner.uid];
                        ids.sort();
                        final chatId = ids.join('_');

                        // Ensure chat document exists (fire and forget)
                        Provider.of<MessageProvider>(
                          context,
                          listen: false,
                        ).createOrUpdateDirectChat(
                          chatId: partner.uid,
                          senderName: partner.name,
                          senderAvatar: partner.avatar,
                          lastMessage: '',
                          isOnline: partner.isOnline,
                        );

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ChatDetailScreen(
                              chatId: chatId,
                              chatName: partner.name,
                              chatAvatar: partner.avatar,
                              isOnline: true,
                              isGroup: false,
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
                                width: ResponsiveHelper.getIconSize(
                                  context,
                                  50,
                                ),
                                height: ResponsiveHelper.getIconSize(
                                  context,
                                  50,
                                ),
                                decoration: BoxDecoration(
                                  color: Theme.of(
                                    context,
                                  ).dividerColor.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Center(
                                  child: Text(
                                    partner.avatar,
                                    style: TextStyle(
                                      fontSize:
                                          ResponsiveHelper.getResponsiveFontSize(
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
                                    color: const Color(0xFF4CAF50),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 2,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(
                            width: ResponsiveHelper.getResponsivePadding(
                              context,
                              12,
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  partner.name,
                                  style: GoogleFonts.poppins(
                                    fontSize:
                                        ResponsiveHelper.getResponsiveFontSize(
                                          context,
                                          15,
                                        ),
                                    fontWeight: FontWeight.w600,
                                    color: Theme.of(
                                      context,
                                    ).textTheme.titleMedium?.color,
                                  ),
                                ),
                                Text(
                                  partner.interestedSubjects.isNotEmpty
                                      ? partner.interestedSubjects.join(', ')
                                      : partner.studyLevel,
                                  style: GoogleFonts.poppins(
                                    fontSize:
                                        ResponsiveHelper.getResponsiveFontSize(
                                          context,
                                          13,
                                        ),
                                    color: AppColors.textGrey,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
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
                              color: const Color(
                                0xFF4CAF50,
                              ).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Available',
                              style: GoogleFonts.poppins(
                                fontSize:
                                    ResponsiveHelper.getResponsiveFontSize(
                                      context,
                                      11,
                                    ),
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF4CAF50),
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
          },
        );
      },
    );
  }
}
