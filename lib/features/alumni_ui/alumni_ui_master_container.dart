import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import 'onboarding_welcome_screen.dart';
import 'interests_selection_screen.dart';
import 'alumni_home_dashboard.dart';
import 'mentor_session_detail_screen.dart';
import 'analytics_growth_screen.dart';
import 'certifications_exams_screen.dart';

class AlumniUiMasterContainer extends StatefulWidget {
  final VoidCallback onSwitchToEnterpriseView;

  const AlumniUiMasterContainer({
    super.key,
    required this.onSwitchToEnterpriseView,
  });

  @override
  State<AlumniUiMasterContainer> createState() => _AlumniUiMasterContainerState();
}

class _AlumniUiMasterContainerState extends State<AlumniUiMasterContainer> {
  int _activeScreenIndex = 2; // Default to Dashboard (Today's Class)
  bool _isDeviceFrameMode = true;

  final List<String> _screenTitles = [
    'Welcome',
    'Interests (31%)',
    "Today's Class",
    'Mentor Detail',
    'Analytics & Chart',
    'Past Exams',
  ];

  Widget _buildActiveScreen() {
    switch (_activeScreenIndex) {
      case 0:
        return OnboardingWelcomeScreen(
          onContinue: () => setState(() => _activeScreenIndex = 1),
        );
      case 1:
        return InterestsSelectionScreen(
          onBack: () => setState(() => _activeScreenIndex = 0),
          onContinue: () => setState(() => _activeScreenIndex = 2),
        );
      case 2:
        return AlumniHomeDashboardScreen(
          onOpenSessions: () => setState(() => _activeScreenIndex = 3),
          onOpenAnalytics: () => setState(() => _activeScreenIndex = 4),
          onOpenProfile: () => setState(() => _activeScreenIndex = 5),
          onOpenFeatured: () => setState(() => _activeScreenIndex = 3),
        );
      case 3:
        return MentorSessionDetailScreen(
          onBack: () => setState(() => _activeScreenIndex = 2),
          onOpenHome: () => setState(() => _activeScreenIndex = 2),
          onOpenAnalytics: () => setState(() => _activeScreenIndex = 4),
          onOpenProfile: () => setState(() => _activeScreenIndex = 5),
        );
      case 4:
        return AnalyticsGrowthScreen(
          onBack: () => setState(() => _activeScreenIndex = 2),
          onOpenHome: () => setState(() => _activeScreenIndex = 2),
          onOpenSessions: () => setState(() => _activeScreenIndex = 3),
          onOpenProfile: () => setState(() => _activeScreenIndex = 5),
        );
      case 5:
        return CertificationsExamsScreen(
          onBack: () => setState(() => _activeScreenIndex = 2),
          onOpenHome: () => setState(() => _activeScreenIndex = 2),
          onOpenAnalytics: () => setState(() => _activeScreenIndex = 4),
          onOpenProfile: () => setState(() => _activeScreenIndex = 5),
        );
      default:
        return AlumniHomeDashboardScreen(
          onOpenSessions: () => setState(() => _activeScreenIndex = 3),
          onOpenAnalytics: () => setState(() => _activeScreenIndex = 4),
          onOpenProfile: () => setState(() => _activeScreenIndex = 5),
          onOpenFeatured: () => setState(() => _activeScreenIndex = 3),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth >= 900;

    if (!isDesktop || !_isDeviceFrameMode) {
      // Direct full screen rendering for mobile or when frame is toggled off
      return _buildActiveScreen();
    }

    // Elegant Desktop Presentation Canvas with Mobile Mockup Device
    return Scaffold(
      backgroundColor: const Color(0xFFE8EAF2),
      body: Column(
        children: [
          // Top Control Bar
          Container(
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: const BoxDecoration(
              color: AppColors.surfaceWhite,
              border: Border(bottom: BorderSide(color: AppColors.borderLight)),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: AppColors.primaryMagenta.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.palette_rounded, color: AppColors.primaryMagenta, size: 18),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'GCE Erode • Alumni UI Kit',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 24),

                  // Screen Selector Pills
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      children: List.generate(_screenTitles.length, (idx) {
                        final isSelected = _activeScreenIndex == idx;
                        return GestureDetector(
                          onTap: () => setState(() => _activeScreenIndex = idx),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.primaryMagenta : Colors.transparent,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Text(
                              _screenTitles[idx],
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                color: isSelected ? Colors.white : AppColors.textPrimary,
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),

                  const SizedBox(width: 14),

                  // Switch to Fullscreen / Responsive toggle
                  IconButton(
                    tooltip: _isDeviceFrameMode ? 'Expand to Fullscreen' : 'Show Phone Mockup',
                    icon: Icon(
                      _isDeviceFrameMode ? Icons.fullscreen_rounded : Icons.phone_iphone_rounded,
                      color: AppColors.textPrimary,
                    ),
                    onPressed: () => setState(() => _isDeviceFrameMode = !_isDeviceFrameMode),
                  ),

                  const SizedBox(width: 6),

                  // Switch to Enterprise Sidebar View button
                  OutlinedButton.icon(
                    onPressed: widget.onSwitchToEnterpriseView,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      side: const BorderSide(color: AppColors.borderLight),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                    icon: const Icon(Icons.dashboard_customize_outlined, size: 15, color: AppColors.textPrimary),
                    label: const Text(
                      'Portal View',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Central Mockup Canvas
          Expanded(
            child: Center(
              child: Container(
                width: 410,
                height: 840,
                margin: const EdgeInsets.symmetric(vertical: 20),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(46),
                  border: Border.all(color: const Color(0xFF1E1E24), width: 9),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x350A0E1A),
                      blurRadius: 40,
                      offset: Offset(0, 18),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(36),
                  child: _buildActiveScreen(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
