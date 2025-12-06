import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:learntogether/constants/colors.dart';
import 'package:learntogether/main.dart'; // For navigation to Home if used, or just placeholder

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, dynamic>> _pages = [
    {
      'title': 'Create your own\nstudy rooms!',
      'desc': 'Study with your friends and\nmake study more motivated',
      'image': 'assets/images/onboarding1.png',
    },
    {
      'title': 'Share notes during call &\nnever miss important notes!',
      'desc':
          'Collaborate live with your group\nby sharing PDFs, images, or\ntext notes in real-time',
      'image': 'assets/images/onboarding2.png',
    },
    {
      'title': "You're all set to learn\ntogether!",
      'desc': '', // Empty for last page or custom
      'image': 'assets/images/onboarding3.png',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBlue,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar with Back Icon
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 12.0,
              ),
              child: Row(
                children: [
                  // Only show back button if not on first page?
                  // The image shows back chevron on "Onboarding-1" (index 0).
                  // So I will include it. Maybe it goes back to Splash or Exit?
                  // I'll make it do nothing or go back page if > 0.
                  GestureDetector(
                    onTap: () {
                      if (_currentPage > 0) {
                        _pageController.previousPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      }
                    },
                    child: Icon(
                      Icons.arrow_back_ios_new,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),

            // Main Card Content
            Expanded(
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.only(
                  left: 20,
                  right: 20,
                  bottom: 40,
                  top: 10,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: PageView.builder(
                        controller: _pageController,
                        onPageChanged: (int page) {
                          setState(() {
                            _currentPage = page;
                          });
                        },
                        itemCount: _pages.length,
                        itemBuilder: (context, index) {
                          return _buildPageContent(index);
                        },
                      ),
                    ),

                    // Navigation Controls (Bottom area of card)
                    Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: _buildBottomNav(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPageContent(int index) {
    final data = _pages[index];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Image Placeholder Area
          // Image Area
          SizedBox(
            height: 250,
            width: 250,
            child: Image.asset(data['image'], fit: BoxFit.contain),
          ),
          const SizedBox(height: 40),
          Text(
            data['title'],
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.textBlack,
              height: 1.2,
            ),
          ),
          if (data['desc'].isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              data['desc'],
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: AppColors.textGrey,
                height: 1.5,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    if (_currentPage == 2) {
      // Last Page: Start Button
      return SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton(
          onPressed: () {
            // Navigate to Home
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) => const MyHomePage(title: 'Home'),
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryBlue,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
            elevation: 0,
          ),
          child: Text(
            'Start',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      );
    } else {
      // Pages 0 & 1: Skip | Dots | Next
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Skip Button
          TextButton(
            onPressed: () {
              _pageController.jumpToPage(2);
            },
            child: Text(
              'Skip',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textGrey,
              ),
            ),
          ),

          // Dots Indicator
          Row(
            children: List.generate(3, (index) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: _currentPage == index ? 24 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: _currentPage == index
                      ? AppColors.primaryBlue
                      : AppColors.primaryBlue.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
              );
            }),
          ),

          // Next Button
          GestureDetector(
            onTap: () {
              _pageController.nextPage(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              );
            },
            child: Container(
              width: 50,
              height: 50,
              decoration: const BoxDecoration(
                color: AppColors.primaryBlue,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.chevron_right,
                color: Colors.white,
                size: 28,
              ),
            ),
          ),
        ],
      );
    }
  }
}
