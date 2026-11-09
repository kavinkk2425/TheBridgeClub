import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/alumni_ui_kit.dart';

class MentorSessionDetailScreen extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback onOpenHome;
  final VoidCallback onOpenAnalytics;
  final VoidCallback onOpenProfile;

  const MentorSessionDetailScreen({
    super.key,
    required this.onBack,
    required this.onOpenHome,
    required this.onOpenAnalytics,
    required this.onOpenProfile,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Bar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CircleIconButton(
                        icon: Icons.chevron_left_rounded,
                        onTap: onBack,
                      ),
                      const Text(
                        "Today's Class",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const CircleIconButton(
                        icon: Icons.more_horiz_rounded,
                        size: 40,
                      ),
                    ],
                  ),

                  const SizedBox(height: 22),

                  // Professor / Mentor Heading
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Professor',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Aalvina\nFatehi Islam',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w900,
                              height: 1.15,
                              color: AppColors.textPrimary,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ],
                      ),
                      // Circular Profile Avatar
                      Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.primaryMagenta, width: 2),
                          image: const DecorationImage(
                            image: NetworkImage(
                              'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?w=200',
                            ),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Big Highlight Session Banner
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFE9F3EB), Color(0xFFFBE4E8)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(26),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x0C111827),
                          blurRadius: 16,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Time Pill with Checkmark
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceWhite.withOpacity(0.9),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  Icon(Icons.check_rounded, size: 14, color: AppColors.primaryMagenta),
                                  SizedBox(width: 4),
                                  Text(
                                    '12 PM - 03 AM',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Course Title
                            const Text(
                              'History of Physics',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 14),

                            // Date & Type Pills
                            Row(
                              children: [
                                _buildDetailPill(Icons.calendar_today_outlined, '16 Aug'),
                                const SizedBox(width: 8),
                                _buildDetailPill(Icons.auto_awesome_rounded, 'Intensive'),
                              ],
                            ),
                          ],
                        ),

                        // Right 3D Visual Illustration
                        Positioned(
                          right: -4,
                          bottom: -4,
                          child: Container(
                            width: 85,
                            height: 85,
                            decoration: BoxDecoration(
                              color: AppColors.surfaceWhite.withOpacity(0.5),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Icon(
                              Icons.psychology_rounded,
                              size: 55,
                              color: AppColors.primaryMagenta,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 26),

                  // "Last Lessons" Section Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text(
                        'Last Lessons',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      CircleIconButton(
                        icon: Icons.more_horiz_rounded,
                        size: 34,
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // List of Lessons
                  _buildLessonItem(
                    title: 'History',
                    time: '09:00 PM',
                    date: '16 Aug',
                    duration: '12:00-3:00 PM',
                    icon: Icons.history_rounded,
                    iconBg: AppColors.pastelMint,
                    iconColor: AppColors.mintIcon,
                  ),
                  _buildLessonItem(
                    title: 'Geometry',
                    time: '09:00 PM',
                    date: '16 Aug',
                    duration: '12:00-3:00 PM',
                    icon: Icons.change_history_rounded,
                    iconBg: AppColors.pastelBlue,
                    iconColor: AppColors.blueIcon,
                  ),
                  _buildLessonItem(
                    title: 'Physics',
                    time: '09:00 PM',
                    date: '16 Aug',
                    duration: '12:00-3:00 PM',
                    icon: Icons.blur_on_rounded,
                    iconBg: AppColors.pastelLavender,
                    iconColor: AppColors.lavenderIcon,
                  ),
                  _buildLessonItem(
                    title: 'Math',
                    time: '09:00 PM',
                    date: '16 Aug',
                    duration: '12:00-3:00 PM',
                    icon: Icons.calculate_outlined,
                    iconBg: AppColors.pastelPeach,
                    iconColor: AppColors.peachIcon,
                  ),
                ],
              ),
            ),

            // Bottom Floating Pill Dock
            Positioned(
              bottom: 20,
              left: 0,
              right: 0,
              child: Center(
                child: FloatingPillBottomBar(
                  currentIndex: 2,
                  onTabSelected: (index) {
                    if (index == 0) onOpenHome();
                    if (index == 1) onOpenAnalytics();
                    if (index == 3) onOpenProfile();
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailPill(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite.withOpacity(0.85),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppColors.textPrimary),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLessonItem({
    required String title,
    required String time,
    required String date,
    required String duration,
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          PastelIconBadge(
            icon: icon,
            backgroundColor: iconBg,
            iconColor: iconColor,
            size: 40,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  time,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          // Date pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              date,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 6),
          // Duration pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              duration,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

