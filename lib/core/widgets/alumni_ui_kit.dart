import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// 1. Circular Header Button (Back, Menu, More)
class CircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final Color? backgroundColor;
  final Color? iconColor;

  const CircleIconButton({
    super.key,
    required this.icon,
    this.onTap,
    this.size = 44,
    this.backgroundColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(size / 2),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: backgroundColor ?? AppColors.surfaceWhite,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.borderLight, width: 1.2),
          boxShadow: const [
            BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 10,
              offset: Offset(0, 3),
            )
          ],
        ),
        child: Icon(
          icon,
          size: size * 0.46,
          color: iconColor ?? AppColors.textPrimary,
        ),
      ),
    );
  }
}

/// 2. Circular Pastel Icon Badge
class PastelIconBadge extends StatelessWidget {
  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;
  final double size;

  const PastelIconBadge({
    super.key,
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
    this.size = 44,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Icon(icon, color: iconColor, size: size * 0.48),
      ),
    );
  }
}

/// 3. Filter Pill (All, Lessons, Score)
class FilterPill extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const FilterPill({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.darkCharcoal : AppColors.surfaceWhite,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? AppColors.darkCharcoal : AppColors.borderLight,
            width: 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.darkCharcoal.withOpacity(0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  )
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

/// 4. Selectable Tag Pill for Interests
class InterestTagChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const InterestTagChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.darkCharcoal : AppColors.surfaceWhite,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? AppColors.darkCharcoal : AppColors.borderLight,
            width: 1.2,
          ),
          boxShadow: const [
            BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 8,
              offset: Offset(0, 3),
            )
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

/// 5. Featured Live Session Card
class FeaturedLiveCard extends StatelessWidget {
  final String statusText;
  final String title;
  final String batch;
  final String stepText;
  final double progress; // 0.0 to 1.0
  final VoidCallback onPlay;

  const FeaturedLiveCard({
    super.key,
    this.statusText = 'Live on after 2 hours',
    this.title = 'Creative Sketching',
    this.batch = 'Batch: GDM (2/2)',
    this.stepText = 'Step 06/10',
    this.progress = 0.6,
    required this.onPlay,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0E111827),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Live badge
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: AppColors.statusGreen,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    statusText,
                    style: const TextStyle(
                      color: AppColors.statusGreen,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Title
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 200),
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
              const SizedBox(height: 4),

              // Batch info
              Text(
                batch,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 18),

              // Step text & progress bar
              Text(
                stepText,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: 140,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: const Color(0xFFF1E4EC),
                    valueColor: const AlwaysStoppedAnimation(AppColors.primaryMagenta),
                    minHeight: 6,
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Magenta Play Button
              GestureDetector(
                onTap: onPlay,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primaryMagenta,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryMagenta.withOpacity(0.4),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ),
            ],
          ),

          // Right 3D Visual Asset Badge
          Positioned(
            right: 0,
            bottom: 6,
            child: Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                gradient: const RadialGradient(
                  colors: [Color(0xFFEAF4FF), Color(0xFFD6E9FE)],
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.8),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const Icon(
                    Icons.school_rounded,
                    size: 50,
                    color: AppColors.primaryMagenta,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 6. Calendar Week Strip (Sun 17 - Sat 23)
class CalendarWeekStrip extends StatelessWidget {
  final int selectedDayIndex; // 0 to 6
  final ValueChanged<int> onDaySelected;

  const CalendarWeekStrip({
    super.key,
    this.selectedDayIndex = 0,
    required this.onDaySelected,
  });

  static const List<Map<String, String>> days = [
    {'day': 'Sun', 'date': '17'},
    {'day': 'Mon', 'date': '18'},
    {'day': 'Tue', 'date': '19'},
    {'day': 'Wed', 'date': '20'},
    {'day': 'Thu', 'date': '21'},
    {'day': 'Fri', 'date': '22'},
    {'day': 'Sat', 'date': '23'},
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(days.length, (index) {
        final isSelected = index == selectedDayIndex;
        final item = days[index];

        if (isSelected) {
          // Highlighted vertical Magenta Pill
          return GestureDetector(
            onTap: () => onDaySelected(index),
            child: Container(
              width: 44,
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.primaryMagenta,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryMagenta.withOpacity(0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    item['day']!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item['date']!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 5),
                  // 4 mini dots
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      4,
                      (i) => Container(
                        margin: const EdgeInsets.symmetric(horizontal: 1),
                        width: 2.5,
                        height: 2.5,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  )
                ],
              ),
            ),
          );
        }

        // Regular clean day item
        return GestureDetector(
          onTap: () => onDaySelected(index),
          child: Container(
            width: 42,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                Text(
                  item['day']!,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  item['date']!,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        );
      }),
      ),
    );
  }
}

/// 7. Timeline Session Capsule
class TimelineSessionItem extends StatelessWidget {
  final String title;
  final String time;
  final IconData icon;
  final Color iconBackground;
  final Color iconColor;
  final VoidCallback? onTap;

  const TimelineSessionItem({
    super.key,
    required this.title,
    required this.time,
    required this.icon,
    required this.iconBackground,
    required this.iconColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surfaceWhite,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderLight),
          boxShadow: const [
            BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: iconBackground,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 14, color: iconColor),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  time,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.arrow_outward_rounded,
              size: 13,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

/// 8. Custom Painted Hatched Vertical Bar Chart (from Analytics screen)
class HatchedBarChart extends StatelessWidget {
  final List<BarData> bars;
  final int selectedIndex;

  const HatchedBarChart({
    super.key,
    required this.bars,
    this.selectedIndex = 2, // 3rd bar is magenta in the reference
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(bars.length, (index) {
        final bar = bars[index];
        final isSelected = index == selectedIndex;

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Vertical bar
            CustomPaint(
              size: Size(54, bar.height),
              painter: _HatchedBarPainter(
                fillColor: isSelected ? AppColors.primaryMagenta : bar.color,
                stripeColor: isSelected
                    ? Colors.white.withOpacity(0.3)
                    : Colors.white.withOpacity(0.7),
                isStriped: !isSelected,
              ),
            ),
            const SizedBox(height: 12),

            // Subject circle badge
            PastelIconBadge(
              icon: bar.icon,
              backgroundColor: bar.iconBg,
              iconColor: bar.iconColor,
              size: 38,
            ),
            const SizedBox(height: 6),

            // Label
            Text(
              bar.label,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 2),

            // Time text
            Text(
              bar.timeSpent,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        );
      }),
    );
  }
}

class BarData {
  final String label;
  final String timeSpent;
  final double height;
  final Color color;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;

  BarData({
    required this.label,
    required this.timeSpent,
    required this.height,
    required this.color,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
  });
}

class _HatchedBarPainter extends CustomPainter {
  final Color fillColor;
  final Color stripeColor;
  final bool isStriped;

  _HatchedBarPainter({
    required this.fillColor,
    required this.stripeColor,
    required this.isStriped,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      const Radius.circular(26),
    );

    // Fill
    final fillPaint = Paint()..color = fillColor;
    canvas.drawRRect(rrect, fillPaint);

    if (isStriped) {
      canvas.save();
      canvas.clipRRect(rrect);

      final stripePaint = Paint()
        ..color = stripeColor
        ..strokeWidth = 2.0
        ..style = PaintingStyle.stroke;

      const spacing = 7.0;
      for (double x = -size.height; x < size.width + size.height; x += spacing) {
        canvas.drawLine(
          Offset(x, size.height),
          Offset(x + size.height, 0),
          stripePaint,
        );
      }

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 9. Floating Pill Bottom Navigation Bar (Dock)
class FloatingPillBottomBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTabSelected;

  const FloatingPillBottomBar({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(38),
        boxShadow: const [
          BoxShadow(
            color: Color(0x18172038),
            blurRadius: 26,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildItem(0, Icons.home_rounded, 'Home'),
          const SizedBox(width: 8),
          _buildItem(1, Icons.show_chart_rounded, 'Analytic'),
          const SizedBox(width: 8),
          _buildItem(2, Icons.chat_bubble_outline_rounded, 'Sessions'),
          const SizedBox(width: 8),
          _buildItem(3, Icons.person_outline_rounded, 'Profile'),
        ],
      ),
    );
  }

  Widget _buildItem(int index, IconData icon, String label) {
    final isSelected = index == currentIndex;

    if (isSelected) {
      // Magenta capsule with white icon & label
      return GestureDetector(
        onTap: () => onTabSelected(index),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.primaryMagenta,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryMagenta.withOpacity(0.4),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.white, size: 18),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Inactive outline icon
    return IconButton(
      onPressed: () => onTabSelected(index),
      icon: Icon(
        icon,
        color: AppColors.textSecondary,
        size: 22,
      ),
      splashRadius: 22,
    );
  }
}

/// 10. Exam / Certification Card
class ExamCertificateCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String statusText;
  final bool isPublished;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final VoidCallback? onTap;

  const ExamCertificateCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.statusText,
    this.isPublished = true,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          PastelIconBadge(
            icon: icon,
            backgroundColor: iconBg,
            iconColor: iconColor,
            size: 44,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: isPublished ? const Color(0xFFEF4444) : const Color(0xFF10B981),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              statusText,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

