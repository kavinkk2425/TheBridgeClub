import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/auth_provider.dart';
import '../../core/services/api_service.dart';

class AlumniDashboardScreen extends ConsumerStatefulWidget {
  const AlumniDashboardScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<AlumniDashboardScreen> createState() => _AlumniDashboardScreenState();
}

class _AlumniDashboardScreenState extends ConsumerState<AlumniDashboardScreen> {
  bool _isLoading = true;
  List<dynamic> _mentorshipReqs = [];
  List<dynamic> _resumeReqs = [];
  List<dynamic> _jobs = [];
  List<dynamic> _webinars = [];

  @override
  void initState() {
    super.initState();
    _fetchAlumniData();
  }

  Future<void> _fetchAlumniData() async {
    setState(() => _isLoading = true);
    try {
      final futures = await Future.wait([
        ApiService.getMentorshipRequests(),
        ApiService.getResumeRequests(),
        ApiService.getJobs(),
        ApiService.getWebinars(),
      ]);

      setState(() {
        _mentorshipReqs = futures[0] as List<dynamic>;
        _resumeReqs = futures[1] as List<dynamic>;
        _jobs = futures[2] as List<dynamic>;
        _webinars = futures[3] as List<dynamic>;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final user = authState.user ?? {};
    final alumniDetail = user['alumni_details'] as Map<String, dynamic>? ?? {};

    if (_isLoading) {
      return const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()));
    }

    final pendingMentorship = _mentorshipReqs.where((r) => r['status'] == 'pending').length;
    final pendingResumes = _resumeReqs.where((r) => r['status'] == 'pending').length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Alumni Header Card
        _buildAlumniHeader(user, alumniDetail),

        const SizedBox(height: 24),

        // 2. Action Counters
        _buildCounters(pendingMentorship, pendingResumes),

        const SizedBox(height: 28),

        // 3. Quick Publishing Actions
        _buildPublishingActions(context),

        const SizedBox(height: 28),

        // 4. Pending Requests Dual Queues
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth > 900) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _buildMentorshipQueue()),
                  const SizedBox(width: 24),
                  Expanded(child: _buildResumeQueue()),
                ],
              );
            }
            return Column(
              children: [
                _buildMentorshipQueue(),
                const SizedBox(height: 24),
                _buildResumeQueue(),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildAlumniHeader(Map<String, dynamic> user, Map<String, dynamic> alumniDetail) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: AppColors.darkNavy,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 36,
            backgroundImage: user['avatar_url'] != null && user['avatar_url'].isNotEmpty
                ? NetworkImage(user['avatar_url'])
                : null,
            child: user['avatar_url'] == null || user['avatar_url'].isEmpty
                ? const Icon(Icons.person, size: 36, color: Colors.white)
                : null,
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  runSpacing: 6,
                  children: [
                    Text(
                      user['full_name'] ?? 'Karthik Subburaj',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.teal,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.verified, color: Colors.white, size: 14),
                          SizedBox(width: 4),
                          Text('VERIFIED ALUMNUS', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${alumniDetail['designation'] ?? 'Staff Software Engineer'} at ${alumniDetail['current_company'] ?? 'Google'} • Batch of ${alumniDetail['graduation_year'] ?? 2017} CSE',
                  style: const TextStyle(color: AppColors.cyanAccent, fontSize: 14, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 10),
                Text(
                  user['bio'] ?? 'Staff Software Engineer at Google | Mentoring GCE students in DSA, Systems, and Placements.',
                  style: const TextStyle(color: Colors.white70, fontSize: 13.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCounters(int pendingMentorship, int pendingResumes) {
    return Row(
      children: [
        Expanded(
          child: _countTile('Pending Mentorship Requests', '$pendingMentorship', Icons.handshake, AppColors.lightBlueCard, AppColors.primaryBlue),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _countTile('Pending Resume Reviews', '$pendingResumes', Icons.description, AppColors.lightMintCard, AppColors.teal),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _countTile('Shared Job Posts', '${_jobs.length}', Icons.work, AppColors.lightPeachCard, Colors.deepOrange),
        ),
      ],
    );
  }

  Widget _countTile(String label, String value, IconData icon, Color bg, Color iconColor) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
              Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPublishingActions(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Alumni Contribution Hub', style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.bold)),
          const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryNavy),
                onPressed: () => _openPostJobModal(context),
                icon: const Icon(Icons.add_circle_outline, size: 18),
                label: const Text('Post Job or Internship'),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.teal),
                onPressed: () => _openHostWebinarModal(context),
                icon: const Icon(Icons.video_call_outlined, size: 18),
                label: const Text('Host a Webinar / Workshop'),
              ),
              OutlinedButton.icon(
                onPressed: () => ref.read(authProvider.notifier).setModule('resume_prep'),
                icon: const Icon(Icons.rate_review_outlined, size: 18),
                label: const Text('Review Student Resumes'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMentorshipQueue() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Mentorship Requests', style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.bold)),
              TextButton(
                onPressed: () => ref.read(authProvider.notifier).setModule('mentorship'),
                child: const Text('Manage All'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (_mentorshipReqs.isEmpty)
            const Padding(padding: EdgeInsets.all(16), child: Text('No mentorship requests received yet.'))
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _mentorshipReqs.length > 3 ? 3 : _mentorshipReqs.length,
              separatorBuilder: (ctx, i) => const Divider(height: 16, color: AppColors.border),
              itemBuilder: (ctx, idx) {
                final r = _mentorshipReqs[idx];
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(r['student_name'] ?? 'Student', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        _statusBadge(r['status']),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text('Goals: ${r['goals'] ?? ''}', style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildResumeQueue() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Resume Review Queue', style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.bold)),
              TextButton(
                onPressed: () => ref.read(authProvider.notifier).setModule('resume_prep'),
                child: const Text('Manage All'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (_resumeReqs.isEmpty)
            const Padding(padding: EdgeInsets.all(16), child: Text('No resume review requests pending.'))
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _resumeReqs.length > 3 ? 3 : _resumeReqs.length,
              separatorBuilder: (ctx, i) => const Divider(height: 16, color: AppColors.border),
              itemBuilder: (ctx, idx) {
                final r = _resumeReqs[idx];
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(r['student_name'] ?? 'Student', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        _statusBadge(r['status']),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text('Target Role: ${r['target_role'] ?? 'Software Engineer'}', style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _statusBadge(String status) {
    Color bg = AppColors.lightPeachCard;
    Color text = Colors.deepOrange;
    if (status == 'accepted' || status == 'feedback_provided') {
      bg = AppColors.lightMintCard;
      text = AppColors.green;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Text(status.toUpperCase(), style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: text)),
    );
  }

  void _openPostJobModal(BuildContext context) {
    final titleCtrl = TextEditingController();
    final compCtrl = TextEditingController();
    final salCtrl = TextEditingController(text: '₹12,00,000 LPA');
    final descCtrl = TextEditingController();
    String type = 'full_time';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setMState) => AlertDialog(
          title: const Text('Post Job or Internship Opportunity'),
          content: Container(
            width: double.maxFinite,
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Job Title (e.g. SDE-1)')),
                  const SizedBox(height: 12),
                  TextField(controller: compCtrl, decoration: const InputDecoration(labelText: 'Company / Organization')),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: type,
                    decoration: const InputDecoration(labelText: 'Opportunity Type'),
                    items: const [
                      DropdownMenuItem(value: 'full_time', child: Text('Full-time Position')),
                      DropdownMenuItem(value: 'internship', child: Text('Internship')),
                      DropdownMenuItem(value: 'part_time', child: Text('Part-time')),
                    ],
                    onChanged: (v) => setMState(() => type = v!),
                  ),
                  const SizedBox(height: 12),
                  TextField(controller: salCtrl, decoration: const InputDecoration(labelText: 'Salary / Stipend')),
                  const SizedBox(height: 12),
                  TextField(controller: descCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Job Description & Eligibility')),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(ctx).pop();
                await ApiService.createJob({
                  'title': titleCtrl.text.trim(),
                  'company_name': compCtrl.text.trim(),
                  'job_type': type,
                  'location': 'Bengaluru / Hybrid',
                  'description': descCtrl.text.trim(),
                  'requirements': 'Open for B.E. CSE/ECE/IT students.',
                  'required_skills': 'Data Structures, Python/Java',
                  'salary_or_stipend': salCtrl.text.trim(),
                });
                _fetchAlumniData();
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Job opportunity posted to student portal!')));
              },
              child: const Text('Publish Opportunity'),
            ),
          ],
        ),
      ),
    );
  }

  void _openHostWebinarModal(BuildContext context) {
    final titleCtrl = TextEditingController();
    final dateCtrl = TextEditingController(text: '2026-11-25T18:00:00Z');
    final linkCtrl = TextEditingController(text: 'https://meet.google.com/gce-tech');
    final descCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Host an Alumni Tech Session / Webinar'),
        content: Container(
          width: double.maxFinite,
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Webinar Topic / Title')),
              const SizedBox(height: 12),
              TextField(controller: dateCtrl, decoration: const InputDecoration(labelText: 'Date & Time (ISO format)')),
              const SizedBox(height: 12),
              TextField(controller: linkCtrl, decoration: const InputDecoration(labelText: 'Google Meet / Zoom Link')),
              const SizedBox(height: 12),
              TextField(controller: descCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Session Agenda')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              await ApiService.createWebinar({
                'title': titleCtrl.text.trim(),
                'description': descCtrl.text.trim(),
                'speaker_name': 'Karthik Subburaj',
                'speaker_designation': 'Staff Software Engineer',
                'speaker_company': 'Google',
                'webinar_date': dateCtrl.text.trim(),
                'duration_minutes': 60,
                'meeting_link': linkCtrl.text.trim(),
              });
              _fetchAlumniData();
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Webinar announced and live for student registrations!')));
            },
            child: const Text('Announce Webinar'),
          ),
        ],
      ),
    );
  }
}
