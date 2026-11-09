import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/auth_provider.dart';
import '../../core/services/api_service.dart';

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  bool _isLoading = true;
  Map<String, dynamic> _stats = {};
  List<dynamic> _pendingAlumni = [];

  @override
  void initState() {
    super.initState();
    _fetchAdminData();
  }

  Future<void> _fetchAdminData() async {
    setState(() => _isLoading = true);
    try {
      final futures = await Future.wait([
        ApiService.getAdminStats(),
        ApiService.getPendingVerifications(),
      ]);

      setState(() {
        _stats = futures[0] as Map<String, dynamic>;
        _pendingAlumni = futures[1] as List<dynamic>;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleVerification(String profileId, String action, String name) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${action == 'approve' ? 'Approve' : 'Reject'} Verification?'),
        content: Text('Are you sure you want to ${action} alumni verification for $name?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: action == 'approve' ? AppColors.green : Colors.redAccent,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(action == 'approve' ? 'Approve' : 'Reject'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await ApiService.verifyAlumni(profileId, action);
      _fetchAdminData();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Alumnus $name has been ${action}d.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Admin Banner
        _buildAdminBanner(),

        const SizedBox(height: 24),

        // Statistics Grid
        _buildStatGrid(),

        const SizedBox(height: 28),

        // Pending Alumni Verification Queue
        _buildVerificationQueue(),
      ],
    );
  }

  Widget _buildAdminBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: AppColors.darkNavy,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('INSTITUTIONAL ADMINISTRATION CONSOLE', style: TextStyle(color: AppColors.cyanAccent, fontSize: 11, fontWeight: FontWeight.bold)),
          SizedBox(height: 10),
          Text('Government College of Engineering, Erode', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
          SizedBox(height: 6),
          Text(
            'Monitor alumni verifications, track mentorship requests, approve job postings, and review student support tickets.',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildStatGrid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 900 ? 4 : (constraints.maxWidth > 550 ? 2 : 1);
        final width = (constraints.maxWidth - (crossAxisCount - 1) * 16) / crossAxisCount;

        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            _statTile(width, 'Total Students', '${_stats['total_students'] ?? 2}', Icons.school, AppColors.lightBlueCard, AppColors.primaryBlue),
            _statTile(width, 'Total Alumni', '${_stats['total_alumni'] ?? 5}', Icons.people, AppColors.lightMintCard, AppColors.teal),
            _statTile(width, 'Pending Verification', '${_stats['pending_alumni'] ?? _pendingAlumni.length}', Icons.pending_actions, AppColors.lightPeachCard, Colors.deepOrange),
            _statTile(width, 'Mentorship Requests', '${_stats['total_mentorship_requests'] ?? 1}', Icons.handshake, AppColors.lightPurpleCard, Colors.deepPurple),
            _statTile(width, 'Jobs & Internships', '${_stats['total_jobs_and_internships'] ?? 3}', Icons.work, AppColors.lightBlueCard, AppColors.primaryNavy),
            _statTile(width, 'Total Events', '${_stats['total_events'] ?? 2}', Icons.event, AppColors.lightMintCard, AppColors.green),
            _statTile(width, 'Career Resources', '${_stats['total_resources'] ?? 8}', Icons.folder_shared, AppColors.lightPeachCard, Colors.brown),
            _statTile(width, 'Verified Alumni Rate', '80%', Icons.verified, AppColors.lightPurpleCard, AppColors.teal),
          ],
        );
      },
    );
  }

  Widget _statTile(double width, String title, String value, IconData icon, Color bg, Color iconColor) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
              Icon(icon, color: iconColor, size: 20),
            ],
          ),
          const SizedBox(height: 10),
          Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
        ],
      ),
    );
  }

  Widget _buildVerificationQueue() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Pending Alumni Verification Queue', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: AppColors.lightPeachCard, borderRadius: BorderRadius.circular(12)),
                child: Text('${_pendingAlumni.length} Awaiting Approval', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Colors.deepOrange)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_pendingAlumni.isEmpty)
            const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('All registered alumni have been verified.')))
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _pendingAlumni.length,
              separatorBuilder: (ctx, i) => const Divider(height: 20, color: AppColors.border),
              itemBuilder: (ctx, idx) {
                final al = _pendingAlumni[idx];
                return Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: AppColors.primaryNavy,
                      child: Text(al['full_name'] != null && al['full_name'].isNotEmpty ? al['full_name'][0] : 'A', style: const TextStyle(color: Colors.white)),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(al['full_name'] ?? 'Alumnus', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5)),
                          Text('${al['designation'] ?? ''} at ${al['current_company'] ?? ''} • Batch ${al['graduation_year'] ?? ''} ${al['department_name'] ?? ''}',
                              style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.teal, padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8)),
                      onPressed: () => _handleVerification(al['profile_id'], 'approve', al['full_name']),
                      child: const Text('Approve', style: TextStyle(fontSize: 12)),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(foregroundColor: Colors.redAccent, padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8)),
                      onPressed: () => _handleVerification(al['profile_id'], 'reject', al['full_name']),
                      child: const Text('Reject', style: TextStyle(fontSize: 12)),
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
