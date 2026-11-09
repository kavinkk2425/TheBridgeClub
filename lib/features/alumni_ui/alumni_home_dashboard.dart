import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/alumni_ui_kit.dart';

class AlumniHomeDashboardScreen extends StatefulWidget {
  final VoidCallback onOpenSessions;
  final VoidCallback onOpenAnalytics;
  final VoidCallback onOpenProfile;
  final VoidCallback onOpenFeatured;

  const AlumniHomeDashboardScreen({
    super.key,
    required this.onOpenSessions,
    required this.onOpenAnalytics,
    required this.onOpenProfile,
    required this.onOpenFeatured,
  });

  @override
  State<AlumniHomeDashboardScreen> createState() => _AlumniHomeDashboardScreenState();
}

class _AlumniHomeDashboardScreenState extends State<AlumniHomeDashboardScreen> {
  int _selectedDay = 0; // 0 = Sun 17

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
                  // Top App Bar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CircleIconButton(
                        icon: Icons.grid_view_rounded,
                        onTap: () {},
                      ),
                      const Text(
                        '9:30',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      // User Avatar with circular ring
                      GestureDetector(
                        onTap: widget.onOpenProfile,
                        child: Container(
                          width: 44,
                          height: 44,
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.primaryMagenta, width: 1.5),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Image.network(
                              'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150',
                              fit: BoxFit.cover,
                              errorBuilder: (ctx, err, stack) => const Icon(Icons.person, color: AppColors.primaryMagenta),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 22),

                  // Section Title: "Today Class"
                  const Text(
                    'Today Class',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.4,
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Featured Live Session Card
                  FeaturedLiveCard(
                    statusText: '• Live on after 2 hours',
                    title: 'Creative Sketching',
                    batch: 'Batch: GDM (2/2)',
                    stepText: 'Step 06/10',
                    progress: 0.6,
                    onPlay: widget.onOpenFeatured,
                  ),

                  const SizedBox(height: 24),

                  // Class Schedule Header + Month Dropdown
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Class Schedule',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceWhite,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.borderLight),
                        ),
                        child: Row(
                          children: const [
                            Text(
                              'Aug 2025',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            SizedBox(width: 4),
                            Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: AppColors.textSecondary),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // 7-Day Calendar Strip
                  CalendarWeekStrip(
                    selectedDayIndex: _selectedDay,
                    onDaySelected: (idx) {
                      setState(() => _selectedDay = idx);
                    },
                  ),

                  const SizedBox(height: 24),

                  // Timeline Section Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Timeline',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const CircleIconButton(
                        icon: Icons.more_horiz_rounded,
                        size: 34,
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Timeline Slots
                  _buildTimelineSlot(
                    time: '8:00',
                    items: [
                      TimelineSessionItem(
                        title: 'Writing',
                        time: '8:00 - 8:30',
                        icon: Icons.edit_note_rounded,
                        iconBackground: AppColors.pastelPeach,
                        iconColor: AppColors.peachIcon,
                        onTap: widget.onOpenFeatured,
                      ),
                      const SizedBox(width: 10),
                      TimelineSessionItem(
                        title: 'Math',
                        time: '8:30 - 9:00',
                        icon: Icons.calculate_outlined,
                        iconBackground: AppColors.pastelYellow,
                        iconColor: AppColors.yellowIcon,
                        onTap: widget.onOpenFeatured,
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  _buildTimelineSlot(
                    time: '10:00',
                    items: [
                      TimelineSessionItem(
                        title: 'Chemistry',
                        time: '10:00 - 10:30',
                        icon: Icons.science_outlined,
                        iconBackground: AppColors.pastelLavender,
                        iconColor: AppColors.lavenderIcon,
                        onTap: widget.onOpenFeatured,
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  _buildTimelineSlot(
                    time: '12:00',
                    items: [
                      TimelineSessionItem(
                        title: 'Physics Lab',
                        time: '12:00 - 1:00',
                        icon: Icons.biotech_outlined,
                        iconBackground: AppColors.pastelMint,
                        iconColor: AppColors.mintIcon,
                        onTap: widget.onOpenFeatured,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Floating Pill Bottom Navigation Bar
            Positioned(
              bottom: 20,
              left: 0,
              right: 0,
              child: Center(
                child: FloatingPillBottomBar(
                  currentIndex: 0,
                  onTabSelected: (index) {
                    if (index == 1) widget.onOpenAnalytics();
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

  Widget _buildTimelineSlot({required String time, required List<Widget> items}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 50,
          child: Text(
            time,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: items),
          ),
        ),
      ],
    );
  }
}

