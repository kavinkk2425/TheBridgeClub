import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/alumni_ui_kit.dart';

class CertificationsExamsScreen extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback onOpenHome;
  final VoidCallback onOpenAnalytics;
  final VoidCallback onOpenProfile;

  const CertificationsExamsScreen({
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
                  // Top Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CircleIconButton(
                        icon: Icons.chevron_left_rounded,
                        onTap: onBack,
                      ),
                      const Text(
                        'Past Exams',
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

                  const SizedBox(height: 22),

                  // Cards Matching Top-Right of Image
                  ExamCertificateCard(
                    title: 'Basic Design',
                    subtitle: 'Introduction to Graphic Design',
                    statusText: 'Result Published',
                    isPublished: true,
                    icon: Icons.format_paint_rounded,
                    iconBg: AppColors.pastelPeach,
                    iconColor: AppColors.peachIcon,
                  ),

                  ExamCertificateCard(
                    title: 'Typography',
                    subtitle: 'Introduction to Typography',
                    statusText: 'Result Unpublished',
                    isPublished: false,
                    icon: Icons.title_rounded,
                    iconBg: AppColors.pastelRose,
                    iconColor: AppColors.roseIcon,
                  ),

                  ExamCertificateCard(
                    title: 'Colors',
                    subtitle: 'Principles of Colors & Elements',
                    statusText: 'Enrolled',
                    isPublished: false,
                    icon: Icons.palette_outlined,
                    iconBg: AppColors.pastelMint,
                    iconColor: AppColors.mintIcon,
                  ),

                  ExamCertificateCard(
                    title: 'System Design Mock',
                    subtitle: 'Alumni-led Interview Assessment',
                    statusText: 'Result Published',
                    isPublished: true,
                    icon: Icons.hub_outlined,
                    iconBg: AppColors.pastelBlue,
                    iconColor: AppColors.blueIcon,
                  ),

                  ExamCertificateCard(
                    title: 'GATE CSE Diagnostic',
                    subtitle: 'Algorithms & Data Structures',
                    statusText: 'Result Published',
                    isPublished: true,
                    icon: Icons.analytics_outlined,
                    iconBg: AppColors.pastelYellow,
                    iconColor: AppColors.yellowIcon,
                  ),

                  ExamCertificateCard(
                    title: 'Cloud Architecture',
                    subtitle: 'AWS & Microservices Fundamentals',
                    statusText: 'Result Unpublished',
                    isPublished: false,
                    icon: Icons.cloud_done_outlined,
                    iconBg: AppColors.pastelLavender,
                    iconColor: AppColors.lavenderIcon,
                  ),
                ],
              ),
            ),

            // Bottom Floating Pill Navigation Dock
            Positioned(
              bottom: 20,
              left: 0,
              right: 0,
              child: Center(
                child: FloatingPillBottomBar(
                  currentIndex: 3,
                  onTabSelected: (index) {
                    if (index == 0) onOpenHome();
                    if (index == 1) onOpenAnalytics();
                    if (index == 2) onOpenHome();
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
}

