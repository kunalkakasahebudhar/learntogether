import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:learntogether/constants/colors.dart';

class Onboarding2Screen extends StatelessWidget {
  const Onboarding2Screen({super.key});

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
              'assets/images/onboarding2.png',
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 40),
          Text(
            'Share notes during call &\nnever miss important notes!',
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
            'Collaborate live with your group\nby sharing PDFs, images, or\ntext notes in real-time',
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
