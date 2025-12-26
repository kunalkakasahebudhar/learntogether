import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:learntogether/constants/colors.dart';

class Onboarding1Screen extends StatelessWidget {
  const Onboarding1Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Image Area
          SizedBox(
            height: 250,
            width: 250,
            child: Image.asset(
              'assets/images/onboarding1.png',
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 40),
          Text(
            'Create your own\nstudy rooms!',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).textTheme.headlineSmall?.color,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Study with your friends and\nmake study more motivated',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: AppColors.textGrey,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
