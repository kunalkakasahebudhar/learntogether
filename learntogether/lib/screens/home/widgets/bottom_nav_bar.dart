import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:learntogether/core/utils/responsive_helper.dart';

class CustomBottomNavBar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemTapped;

  const CustomBottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onItemTapped,
  });

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      height: 70 + bottomPadding,
      margin: const EdgeInsets.only(left: 0, right: 0, bottom: 0),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: Theme.of(context).brightness == Brightness.dark
                  ? 0.3
                  : 0.08,
            ),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(
              context: context,
              icon: Icons.home_outlined,
              selectedIcon: Icons.home,
              label: 'Home',
              index: 0,
            ),
            _buildNavItem(
              context: context,
              icon: Icons.calendar_today_outlined,
              selectedIcon: Icons.calendar_today,
              label: 'Calendar',
              index: 1,
            ),
            _buildFocusNavItem(context),
            _buildNavItem(
              context: context,
              icon: Icons.chat_bubble_outline,
              selectedIcon: Icons.chat_bubble,
              label: 'Chats',
              index: 2,
            ),
            _buildNavItem(
              context: context,
              icon: Icons.person_outline,
              selectedIcon: Icons.person,
              label: 'Profile',
              index: 3,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required BuildContext context,
    required IconData icon,
    required IconData selectedIcon,
    required String label,
    required int index,
  }) {
    bool isSelected = selectedIndex == index;

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onItemTapped(index);
      },
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: EdgeInsets.symmetric(
          vertical: ResponsiveHelper.getResponsivePadding(context, 8),
          horizontal: ResponsiveHelper.getResponsivePadding(context, 12),
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF6B5FFF).withValues(alpha: 0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (Widget child, Animation<double> animation) {
                return ScaleTransition(scale: animation, child: child);
              },
              child: Icon(
                isSelected ? selectedIcon : icon,
                key: ValueKey<bool>(isSelected),
                color: isSelected
                    ? const Color(0xFF6B5FFF)
                    : Theme.of(context).textTheme.bodySmall?.color,
                size: ResponsiveHelper.getIconSize(context, 24),
              ),
            ),
            SizedBox(height: ResponsiveHelper.getResponsivePadding(context, 4)),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: GoogleFonts.poppins(
                fontSize: ResponsiveHelper.getResponsiveFontSize(context, 11),
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected
                    ? const Color(0xFF6B5FFF)
                    : Theme.of(context).textTheme.bodySmall?.color,
              ),
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFocusNavItem(BuildContext context) {
    bool isSelected = selectedIndex == 4;
    final size = ResponsiveHelper.getIconSize(context, 28);

    return GestureDetector(
      onTap: () {
        HapticFeedback.heavyImpact();
        onItemTapped(4);
      },
      child: Transform.translate(
        offset: Offset(0, ResponsiveHelper.isSmallMobile(context) ? -5 : -10),
        child: Container(
          padding: EdgeInsets.all(
            ResponsiveHelper.getResponsivePadding(context, 12),
          ),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF6B5FFF), Color(0xFF4CAF50)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF6B5FFF).withValues(alpha: 0.3),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
            border: Border.all(color: Colors.white, width: 2),
          ),
          child: Icon(
            isSelected ? Icons.timer : Icons.timer_outlined,
            color: Colors.white,
            size: size,
          ),
        ),
      ),
    );
  }
}
