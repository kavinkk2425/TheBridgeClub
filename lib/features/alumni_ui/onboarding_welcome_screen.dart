import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class OnboardingWelcomeScreen extends StatelessWidget {
  final VoidCallback onContinue;

  const OnboardingWelcomeScreen({super.key, required this.onContinue});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: size.height - MediaQuery.of(context).padding.top - MediaQuery.of(context).padding.bottom,
            ),
            child: IntrinsicHeight(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 16),
                child: Column(
                  children: [
                    // Status bar time placeholder
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '9:30',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Top Arched Frame with Student / Alumni Portrait
                    Expanded(
                      flex: 6,
                      child: Center(
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Outer Mint Arch Ring
                            Container(
                              width: 290,
                              height: 340,
                              decoration: BoxDecoration(
                                color: const Color(0xFFC7F3E5),
                                borderRadius: BorderRadius.circular(150),
                              ),
                            ),
                            // Middle Coral Arch Ring
                            Container(
                              width: 250,
                              height: 310,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFC5B5),
                                borderRadius: BorderRadius.circular(130),
                              ),
                            ),
                            // Inner Light Cream Arch Ring
                            Container(
                              width: 215,
                              height: 280,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF7F8FC),
                                borderRadius: BorderRadius.circular(110),
                              ),
                            ),
                            // Portrait
                            ClipRRect(
                              borderRadius: BorderRadius.circular(100),
                              child: Image.network(
                                'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=500&auto=format&fit=crop&q=80',
                                width: 220,
                                height: 320,
                                fit: BoxFit.cover,
                                errorBuilder: (ctx, err, stack) => Container(
                                  width: 220,
                                  height: 320,
                                  color: AppColors.pastelMint,
                                  child: const Icon(
                                    Icons.school_rounded,
                                    size: 80,
                                    color: AppColors.primaryMagenta,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Title
                    const Text(
                      'Thrilled to Join\nYour Learning\nJourney!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 32,
                        height: 1.15,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.6,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Subtitle
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'Excited to join your journey, making learning easy and fun as we reach goals together.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.5,
                          height: 1.45,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),

                    const Spacer(),
                    const SizedBox(height: 24),

                    // Bottom Continue Pill Capsule
                    GestureDetector(
                      onTap: onContinue,
                      child: Container(
                        height: 62,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceWhite,
                          borderRadius: BorderRadius.circular(36),
                          border: Border.all(color: AppColors.borderLight, width: 1.2),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x0F111827),
                              blurRadius: 18,
                              offset: Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            // Left Circular Checkmark Badge
                            Container(
                              width: 42,
                              height: 42,
                              decoration: const BoxDecoration(
                                color: Color(0xFFF2F4F7),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.check_rounded,
                                color: AppColors.textPrimary,
                                size: 20,
                              ),
                            ),
                            const Expanded(
                              child: Center(
                                child: Text(
                                  'Continue',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                            // Right Multi-Arrow Indicator
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.textMuted),
                                Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.textSecondary),
                                Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.textPrimary),
                              ],
                            ),
                            const SizedBox(width: 8),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

