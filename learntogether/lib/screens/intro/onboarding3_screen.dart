import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:learntogether/constants/colors.dart';

class Onboarding3Screen extends StatelessWidget {
  const Onboarding3Screen({super.key});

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
              'assets/images/onboarding3.png',
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 40),
          Text(
            "You're all set to learn\ntogether!",
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.textBlack,
              height: 1.2,
            ),
          ),
          // No description for the last page as per previous config
        ],
      ),
    );
  }
}
