import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/alumni_ui_kit.dart';

class AnalyticsGrowthScreen extends StatefulWidget {
  final VoidCallback onBack;
  final VoidCallback onOpenHome;
  final VoidCallback onOpenSessions;
  final VoidCallback onOpenProfile;

  const AnalyticsGrowthScreen({
    super.key,
    required this.onBack,
    required this.onOpenHome,
    required this.onOpenSessions,
    required this.onOpenProfile,
  });

  @override
  State<AnalyticsGrowthScreen> createState() => _AnalyticsGrowthScreenState();
}

class _AnalyticsGrowthScreenState extends State<AnalyticsGrowthScreen> {
  int _selectedFilter = 0; // 0: All, 1: Lessons, 2: Score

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
                  // Top Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CircleIconButton(
                        icon: Icons.chevron_left_rounded,
                        onTap: widget.onBack,
                      ),
                      const Text(
                        'Analytics',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const CircleIconButton(
                        icon: Icons.more_horiz_rounded,
                        size: 40,
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Segmented Filter Pills (All, Lessons, Score)
                  Row(
                    children: [
                      FilterPill(
                        label: 'All',
                        isSelected: _selectedFilter == 0,
                        onTap: () => setState(() => _selectedFilter = 0),
                      ),
                      const SizedBox(width: 10),
                      FilterPill(
                        label: 'Lessons',
                        isSelected: _selectedFilter == 1,
                        onTap: () => setState(() => _selectedFilter = 1),
                      ),
                      const SizedBox(width: 10),
                      FilterPill(
                        label: 'Score',
                        isSelected: _selectedFilter == 2,
                        onTap: () => setState(() => _selectedFilter = 2),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Charging Points Stat Card
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWhite,
                      borderRadius: BorderRadius.circular(22),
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
                        const Icon(
                          Icons.bolt_rounded,
                          color: AppColors.textPrimary,
                          size: 26,
                        ),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'Charging Points',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              '329',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        const CircleIconButton(
                          icon: Icons.tune_rounded,
                          size: 34,
                        ),
                        const SizedBox(width: 8),
                        const CircleIconButton(
                          icon: Icons.grid_view_rounded,
                          size: 34,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 26),

                  // Custom Painted Hatched Vertical Bar Chart
                  HatchedBarChart(
                    selectedIndex: 2, // Geometry / 3rd bar is magenta
                    bars: [
                      BarData(
                        label: 'Basic design',
                        timeSpent: '2h 15m',
                        height: 155,
                        color: const Color(0xFFFFD1B8),
                        icon: Icons.brush_outlined,
                        iconBg: AppColors.pastelPeach,
                        iconColor: AppColors.peachIcon,
                      ),
                      BarData(
                        label: 'Writing',
                        timeSpent: '3h 15m',
                        height: 190,
                        color: const Color(0xFFC7F0EA),
                        icon: Icons.edit_note_rounded,
                        iconBg: AppColors.pastelMint,
                        iconColor: AppColors.mintIcon,
                      ),
                      BarData(
                        label: 'Geometry',
                        timeSpent: '2h 19m',
                        height: 215, // Highest active highlight
                        color: AppColors.primaryMagenta,
                        icon: Icons.interests_outlined,
                        iconBg: AppColors.pastelRose,
                        iconColor: AppColors.primaryMagenta,
                      ),
                      BarData(
                        label: 'Physics',
                        timeSpent: '2h 45m',
                        height: 165,
                        color: const Color(0xFFDED3F7),
                        icon: Icons.science_outlined,
                        iconBg: AppColors.pastelLavender,
                        iconColor: AppColors.lavenderIcon,
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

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

                  // Lesson items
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
                    title: 'Biology',
                    time: '09:00 PM',
                    date: '16 Aug',
                    duration: '12:00-3:00 PM',
                    icon: Icons.spa_outlined,
                    iconBg: AppColors.pastelYellow,
                    iconColor: AppColors.yellowIcon,
                  ),
                ],
              ),
            ),

            // Bottom Floating Pill Navigation Dock (Analytic active)
            Positioned(
              bottom: 20,
              left: 0,
              right: 0,
              child: Center(
                child: FloatingPillBottomBar(
                  currentIndex: 1,
                  onTabSelected: (index) {
                    if (index == 0) widget.onOpenHome();
                    if (index == 2) widget.onOpenSessions();
                    if (index == 3) widget.onOpenProfile();
                  },
                ),
              ),
            ),
          ],
        ),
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

