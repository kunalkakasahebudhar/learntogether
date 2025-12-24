import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:learntogether/providers/meeting_provider.dart';
import 'package:learntogether/models/meeting_model.dart';
import 'package:learntogether/shared/widgets/animated_widgets.dart';

class TodayGoalsScreen extends StatelessWidget {
  const TodayGoalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF2D3748)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Today's Goals",
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF2D3748),
          ),
        ),
      ),
      body: Consumer<MeetingProvider>(
        builder: (context, meetingProvider, child) {
          final todayGoals = meetingProvider.getTodayGoals();
          final completionPercentage = meetingProvider
              .getTodayCompletionPercentage();
          final completedCount = todayGoals.where((g) => g.isCompleted).length;

          return Column(
            children: [
              // Progress Card
              Padding(
                padding: const EdgeInsets.all(20),
                child: AnimatedCard(
                  padding: const EdgeInsets.all(20),
                  borderRadius: BorderRadius.circular(20),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Progress',
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF2D3748),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$completedCount / ${todayGoals.length} completed',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: const Color(0xFF9CA3AF),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            '${(completionPercentage * 100).toInt()}%',
                            style: GoogleFonts.poppins(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF6B5FFF),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: completionPercentage,
                          minHeight: 10,
                          backgroundColor: const Color(0xFFE8E8E8),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Color(0xFF6B5FFF),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Goals List
              Expanded(
                child: todayGoals.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.task_alt,
                              size: 80,
                              color: Colors.grey.withValues(alpha: 0.3),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No goals for today',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                color: const Color(0xFF9CA3AF),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Add goals in the Calendar tab',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                color: const Color(0xFF9CA3AF),
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                        itemCount: todayGoals.length,
                        itemBuilder: (context, index) {
                          final goal = todayGoals[index];
                          return StaggeredListAnimation(
                            index: index,
                            delay: const Duration(milliseconds: 50),
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _buildGoalCard(
                                context,
                                goal,
                                meetingProvider,
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildGoalCard(
    BuildContext context,
    Meeting goal,
    MeetingProvider provider,
  ) {
    return AnimatedCard(
      padding: const EdgeInsets.all(16),
      borderRadius: BorderRadius.circular(16),
      color: goal.isCompleted ? const Color(0xFFF0F9FF) : Colors.white,
      child: Row(
        children: [
          // Checkbox
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              provider.toggleGoalCompletion(goal.id);
            },
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: goal.isCompleted
                    ? const Color(0xFF6B5FFF)
                    : Colors.transparent,
                border: Border.all(
                  color: goal.isCompleted
                      ? const Color(0xFF6B5FFF)
                      : const Color(0xFFE0E0E0),
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(6),
              ),
              child: goal.isCompleted
                  ? const Icon(Icons.check, size: 16, color: Colors.white)
                  : null,
            ),
          ),
          const SizedBox(width: 12),
          // Goal Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  goal.title,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: goal.isCompleted
                        ? const Color(0xFF9CA3AF)
                        : const Color(0xFF2D3748),
                    decoration: goal.isCompleted
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
                if (goal.time.isNotEmpty)
                  Text(
                    goal.time,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: const Color(0xFF9CA3AF),
                    ),
                  ),
              ],
            ),
          ),
          // Done Button
          ElevatedButton(
            onPressed: () {
              HapticFeedback.mediumImpact();
              provider.toggleGoalCompletion(goal.id);
              if (!goal.isCompleted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Goal completed! 🎉',
                      style: GoogleFonts.poppins(),
                    ),
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: const Color(0xFF4CAF50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    duration: const Duration(seconds: 1),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: goal.isCompleted
                  ? const Color(0xFFE0E0E0)
                  : const Color(0xFF6B5FFF),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: Text(
              goal.isCompleted ? 'Undo' : 'Done',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
