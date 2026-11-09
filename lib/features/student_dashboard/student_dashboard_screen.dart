import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/auth_provider.dart';
import '../../core/services/api_service.dart';

class StudentDashboardScreen extends ConsumerStatefulWidget {
  const StudentDashboardScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<StudentDashboardScreen> createState() => _StudentDashboardScreenState();
}

class _StudentDashboardScreenState extends ConsumerState<StudentDashboardScreen> {
  bool _isLoading = true;
  List<dynamic> _alumni = [];
  List<dynamic> _jobs = [];
  List<dynamic> _events = [];
  List<dynamic> _roadmaps = [];
  Map<String, dynamic> _notifications = {'notifications': []};

  @override
  void initState() {
    super.initState();
    _fetchDashboardData();
  }

  Future<void> _fetchDashboardData() async {
    setState(() => _isLoading = true);
    try {
      final futures = await Future.wait([
        ApiService.getAlumni(),
        ApiService.getJobs(),
        ApiService.getEvents(),
        ApiService.getRoadmaps(),
        ApiService.getNotifications(),
      ]);

      setState(() {
        _alumni = futures[0] as List<dynamic>;
        _jobs = futures[1] as List<dynamic>;
        _events = futures[2] as List<dynamic>;
        _roadmaps = futures[3] as List<dynamic>;
        _notifications = futures[4] as Map<String, dynamic>;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final studentName = authState.user?['full_name'] ?? 'Rahul Kannan';

    if (_isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(40),
          child: CircularProgressIndicator(color: AppColors.primaryNavy),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Welcome Section Banner
        _buildWelcomeBanner(context, studentName),

        const SizedBox(height: 24),

        // 2. Statistics Cards with Pastel Backgrounds
        _buildStatCards(),

        const SizedBox(height: 28),

        // 3. Quick Actions
        _buildQuickActions(context),

        const SizedBox(height: 28),

        // 4. Two Column Layout: Upcoming Events & Roadmap Progress
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth > 900) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 6, child: _buildUpcomingEvents(context)),
                  const SizedBox(width: 24),
                  Expanded(flex: 4, child: _buildProgressTracking(context)),
                ],
              );
            }
            return Column(
              children: [
                _buildUpcomingEvents(context),
                const SizedBox(height: 24),
                _buildProgressTracking(context),
              ],
            );
          },
        ),

        const SizedBox(height: 28),

        // 5. Recent Notifications
        _buildNotificationsFeed(),
      ],
    );
  }

  Widget _buildWelcomeBanner(BuildContext context, String studentName) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: AppColors.darkNavy,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(color: Color(0x35000000), blurRadius: 16, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.teal.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'GCE ERODE • STUDENT PORTAL',
                  style: TextStyle(color: AppColors.cyanAccent, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
              const Icon(Icons.school, color: Colors.white70, size: 22),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Welcome back, $studentName!',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Keep building your engineering career. Connect with GCE alumni mentors, prepare your resume, and discover verified opportunities.',
            style: TextStyle(color: Colors.white70, fontSize: 14.5, height: 1.4),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.teal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                ),
                onPressed: () => ref.read(authProvider.notifier).setModule('alumni_network'),
                icon: const Icon(Icons.people_outline, size: 18),
                label: const Text('Explore Alumni Mentors'),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white38),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                ),
                onPressed: () => ref.read(authProvider.notifier).setModule('roadmaps'),
                icon: const Icon(Icons.insights, size: 18),
                label: const Text('View Career Roadmap'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCards() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 900 ? 4 : (constraints.maxWidth > 550 ? 2 : 1);
        final width = (constraints.maxWidth - (crossAxisCount - 1) * 16) / crossAxisCount;

        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            _statTile(
              width: width,
              title: 'Total Alumni',
              value: '${_alumni.length > 0 ? _alumni.length : 5}',
              subtitle: 'Google, AWS, Microsoft...',
              icon: Icons.people_alt,
              cardColor: AppColors.lightBlueCard,
              iconColor: AppColors.primaryBlue,
            ),
            _statTile(
              width: width,
              title: 'Jobs & Internships',
              value: '${_jobs.length > 0 ? _jobs.length : 3}',
              subtitle: 'Actively Hiring',
              icon: Icons.work,
              cardColor: AppColors.lightMintCard,
              iconColor: AppColors.teal,
            ),
            _statTile(
              width: width,
              title: 'Upcoming Events',
              value: '${_events.length > 0 ? _events.length : 2}',
              subtitle: 'Reunions & Placement Drives',
              icon: Icons.event,
              cardColor: AppColors.lightPeachCard,
              iconColor: Colors.deepOrange,
            ),
            _statTile(
              width: width,
              title: 'Profile Completion',
              value: '85%',
              subtitle: 'Resume & Skills Linked',
              icon: Icons.verified_user,
              cardColor: AppColors.lightPurpleCard,
              iconColor: Colors.deepPurple,
            ),
          ],
        );
      },
    );
  }

  Widget _statTile({
    required double width,
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color cardColor,
    required Color iconColor,
  }) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, color: iconColor, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(value, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    final actions = [
      {'title': 'Find Alumni', 'icon': Icons.search, 'module': 'alumni_network', 'color': AppColors.primaryBlue},
      {'title': 'Request Mentorship', 'icon': Icons.handshake, 'module': 'mentorship', 'color': AppColors.teal},
      {'title': 'Apply for Internship', 'icon': Icons.work, 'module': 'internships_jobs', 'color': Colors.indigo},
      {'title': 'Resume Feedback', 'icon': Icons.description, 'module': 'resume_prep', 'color': Colors.deepOrange},
      {'title': 'Join Webinars', 'icon': Icons.video_call, 'module': 'webinars', 'color': Colors.purple},
      {'title': 'Career Roadmaps', 'icon': Icons.alt_route, 'module': 'roadmaps', 'color': AppColors.primaryNavy},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Actions',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: actions.map((act) {
            return InkWell(
              onTap: () => ref.read(authProvider.notifier).setModule(act['module'] as String),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(act['icon'] as IconData, size: 18, color: act['color'] as Color),
                    const SizedBox(width: 8),
                    Text(
                      act['title'] as String,
                      style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildUpcomingEvents(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Upcoming Campus & Alumni Events',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
              ),
              TextButton(
                onPressed: () => ref.read(authProvider.notifier).setModule('events'),
                child: const Text('View All', style: TextStyle(color: AppColors.primaryBlue)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_events.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('No upcoming events scheduled right now.'),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _events.length > 3 ? 3 : _events.length,
              separatorBuilder: (ctx, i) => const Divider(height: 24, color: AppColors.border),
              itemBuilder: (ctx, idx) {
                final ev = _events[idx];
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.lightBlueCard,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Column(
                        children: [
                          Text('NOV', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaryBlue)),
                          Text('20', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primaryNavy)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ev['title'] ?? 'Alumni Event',
                            style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            ev['description'] ?? '',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.location_on_outlined, size: 14, color: AppColors.textSecondary),
                                  const SizedBox(width: 4),
                                  ConstrainedBox(
                                    constraints: const BoxConstraints(maxWidth: 120),
                                    child: Text(
                                      ev['location'] ?? 'Auditorium',
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.lightMintCard,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  ev['is_online'] == true ? 'Online' : 'Offline',
                                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.teal),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildProgressTracking(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Your Career Readiness Progress',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 16),
          _progressRow('Profile Completion', 0.85, '85%', AppColors.primaryBlue),
          _progressRow('Resume Uploaded & ATS Checked', 1.0, 'Done', AppColors.teal),
          _progressRow('Core Software Engineering Roadmap', 0.40, '2/5 Steps', Colors.orange),
          _progressRow('Mentorship Interaction Active', 1.0, 'Active', AppColors.green),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => ref.read(authProvider.notifier).setModule('roadmaps'),
              child: const Text('Continue Roadmap'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _progressRow(String label, double value, String status, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
                ),
              ),
              const SizedBox(width: 8),
              Text(status, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color)),
            ],
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: value,
            backgroundColor: AppColors.background,
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 6,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationsFeed() {
    final list = _notifications['notifications'] as List<dynamic>? ?? [];

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Recent Notifications & Updates',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 14),
          if (list.isEmpty)
            const Text('No recent notifications.')
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: list.length > 4 ? 4 : list.length,
              separatorBuilder: (ctx, i) => const Divider(height: 16, color: AppColors.border),
              itemBuilder: (ctx, i) {
                final n = list[i];
                return Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: n['is_read'] == true ? AppColors.background : AppColors.lightBlueCard,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.notifications_active_outlined,
                        size: 16,
                        color: n['is_read'] == true ? AppColors.textSecondary : AppColors.primaryBlue,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(n['title'] ?? '', style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                          Text(n['message'] ?? '', style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}
