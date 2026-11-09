import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/auth_provider.dart';
import '../../core/services/api_service.dart';

class MentorshipScreen extends ConsumerStatefulWidget {
  const MentorshipScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<MentorshipScreen> createState() => _MentorshipScreenState();
}

class _MentorshipScreenState extends ConsumerState<MentorshipScreen> {
  List<dynamic> _requests = [];
  List<dynamic> _alumni = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchMentorship();
  }

  Future<void> _fetchMentorship() async {
    setState(() => _isLoading = true);
    try {
      final futures = await Future.wait([
        ApiService.getMentorshipRequests(),
        ApiService.getAlumni(),
      ]);

      setState(() {
        _requests = futures[0];
        _alumni = futures[1];
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final isAlumni = authState.role == 'alumni';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isAlumni ? 'Alumni Mentorship Console' : 'One-to-One Alumni Mentorship',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primaryNavy),
                ),
                const SizedBox(height: 4),
                Text(
                  isAlumni
                      ? 'Review student mentorship goals, accept requests, and schedule Google Meet sessions.'
                      : 'Connect with verified alumni leaders for technical guidance, career advice, and interview mock rounds.',
                  style: const TextStyle(fontSize: 13.5, color: AppColors.textSecondary),
                ),
              ],
            ),
            if (!isAlumni)
              ElevatedButton.icon(
                onPressed: () => _openNewRequestDialog(context),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('New Mentorship Request'),
              ),
          ],
        ),

        const SizedBox(height: 24),

        if (_isLoading)
          const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()))
        else if (_requests.isEmpty)
          Container(
            padding: const EdgeInsets.all(40),
            alignment: Alignment.center,
            decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                const Icon(Icons.handshake_outlined, size: 48, color: AppColors.textSecondary),
                const SizedBox(height: 12),
                const Text('No mentorship interactions yet.', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 8),
                if (!isAlumni)
                  ElevatedButton(
                    onPressed: () => _openNewRequestDialog(context),
                    child: const Text('Request Mentorship from Alumni'),
                  ),
              ],
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _requests.length,
            separatorBuilder: (ctx, i) => const SizedBox(height: 16),
            itemBuilder: (ctx, idx) {
              final r = _requests[idx];
              final isAccepted = r['status'] == 'accepted';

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
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: AppColors.primaryNavy,
                          child: Icon(isAlumni ? Icons.school : Icons.person, color: Colors.white, size: 20),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isAlumni ? 'Student: ${r['student_name'] ?? ''}' : 'Mentor: ${r['alumni_name'] ?? ''} (${r['alumni_company'] ?? ''})',
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                              ),
                              Text(
                                'Domain: ${r['domain_name'] ?? 'Software Engineering'}',
                                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: AppColors.primaryBlue),
                              ),
                            ],
                          ),
                        ),
                        _statusChip(r['status']),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text('Goals & Target Focus:', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                    const SizedBox(height: 2),
                    Text(r['goals'] ?? '', style: const TextStyle(fontSize: 13.5, color: AppColors.textPrimary)),
                    if (r['message'] != null && r['message'].isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text('Note: ${r['message']}', style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
                    ],
                    if (isAccepted && r['meeting_details'] != null && r['meeting_details'].isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.lightMintCard,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.teal.withOpacity(0.4)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.video_camera_front, color: AppColors.teal, size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Meeting Schedule: ${r['meeting_details']}',
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.primaryNavy),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (isAlumni && r['status'] == 'pending') ...[
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          OutlinedButton(
                            style: OutlinedButton.styleFrom(foregroundColor: Colors.redAccent),
                            onPressed: () => _updateStatus(r['id'], 'rejected'),
                            child: const Text('Decline'),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(backgroundColor: AppColors.teal),
                            onPressed: () => _openAcceptDialog(context, r['id']),
                            icon: const Icon(Icons.check, size: 18),
                            label: const Text('Accept & Schedule'),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _statusChip(String status) {
    Color bg = AppColors.lightPeachCard;
    Color color = Colors.deepOrange;
    if (status == 'accepted') {
      bg = AppColors.lightMintCard;
      color = AppColors.green;
    } else if (status == 'rejected') {
      bg = Colors.red.shade50;
      color = Colors.red;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Text(status.toUpperCase(), style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color)),
    );
  }

  void _openNewRequestDialog(BuildContext context) {
    String? selectedAlumniId = _alumni.isNotEmpty ? _alumni[0]['profile_id'] : null;
    final goalsCtrl = TextEditingController(text: 'Campus Placement & Mock Technical Interview');
    final msgCtrl = TextEditingController(text: 'Seeking guidance on system design and top product company coding patterns.');

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setM) => AlertDialog(
          title: const Text('Request 1-on-1 Mentorship'),
          content: Container(
            width: double.maxFinite,
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: selectedAlumniId,
                  decoration: const InputDecoration(labelText: 'Select Verified Alumni Mentor'),
                  items: _alumni.map((a) {
                    return DropdownMenuItem<String>(
                      value: a['profile_id'] as String,
                      child: Text('${a['full_name']} (${a['current_company']})'),
                    );
                  }).toList(),
                  onChanged: (val) => setM(() => selectedAlumniId = val),
                ),
                const SizedBox(height: 12),
                TextField(controller: goalsCtrl, decoration: const InputDecoration(labelText: 'Your Goals')),
                const SizedBox(height: 12),
                TextField(controller: msgCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Personal Message / Query')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (selectedAlumniId != null) {
                  Navigator.of(ctx).pop();
                  await ApiService.createMentorshipRequest(
                    selectedAlumniId!,
                    goalsCtrl.text.trim(),
                    msgCtrl.text.trim(),
                  );
                  _fetchMentorship();
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Mentorship request sent to alumni!')));
                }
              },
              child: const Text('Submit Request'),
            ),
          ],
        ),
      ),
    );
  }

  void _openAcceptDialog(BuildContext context, String reqId) {
    final meetCtrl = TextEditingController(text: 'Google Meet: https://meet.google.com/gce-session on Saturday 5:00 PM');
    final notesCtrl = TextEditingController(text: 'Happy to connect. Please prepare your top questions on DSA and system design.');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Accept & Schedule Mentorship Call'),
        content: Container(
          width: double.maxFinite,
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: meetCtrl, decoration: const InputDecoration(labelText: 'Meeting Details / Google Meet Link')),
              const SizedBox(height: 12),
              TextField(controller: notesCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Preparation Notes for Student')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.teal),
            onPressed: () async {
              Navigator.of(ctx).pop();
              await ApiService.updateMentorshipStatus(reqId, 'accepted', meetCtrl.text.trim(), notesCtrl.text.trim());
              _fetchMentorship();
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Mentorship accepted and details sent to student!')));
            },
            child: const Text('Confirm Schedule'),
          ),
        ],
      ),
    );
  }

  Future<void> _updateStatus(String reqId, String status) async {
    await ApiService.updateMentorshipStatus(reqId, status, '', '');
    _fetchMentorship();
  }
}
