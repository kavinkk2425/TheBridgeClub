import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/auth_provider.dart';
import '../../core/services/api_service.dart';

class ResumePreparationScreen extends ConsumerStatefulWidget {
  const ResumePreparationScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ResumePreparationScreen> createState() => _ResumePreparationScreenState();
}

class _ResumePreparationScreenState extends ConsumerState<ResumePreparationScreen> {
  List<dynamic> _requests = [];
  List<dynamic> _alumni = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchResumeData();
  }

  Future<void> _fetchResumeData() async {
    setState(() => _isLoading = true);
    try {
      final futures = await Future.wait([
        ApiService.getResumeRequests(),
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
                  isAlumni ? 'Alumni Resume Review Queue' : 'Resume & Interview Preparation',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primaryNavy),
                ),
                const SizedBox(height: 4),
                Text(
                  isAlumni
                      ? 'Review resumes submitted by students, score ATS readiness, and provide actionable suggestions & interview tips.'
                      : 'Upload your PDF resume to receive line-by-line feedback, rating, and interview prep strategies from alumni.',
                  style: const TextStyle(fontSize: 13.5, color: AppColors.textSecondary),
                ),
              ],
            ),
            if (!isAlumni)
              ElevatedButton.icon(
                onPressed: () => _openSubmitResumeDialog(context),
                icon: const Icon(Icons.upload_file, size: 18),
                label: const Text('Submit Resume for Review'),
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
                const Icon(Icons.description_outlined, size: 48, color: AppColors.textSecondary),
                const SizedBox(height: 12),
                const Text('No resume review requests yet.', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 8),
                if (!isAlumni)
                  ElevatedButton(
                    onPressed: () => _openSubmitResumeDialog(context),
                    child: const Text('Submit Resume for Review'),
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
              final feedback = r['feedback'] as Map<String, dynamic>?;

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
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.lightBlueCard,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.picture_as_pdf, color: Colors.redAccent, size: 24),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${r['file_name'] ?? 'Resume.pdf'} — Target Role: ${r['target_role'] ?? ''}',
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                              ),
                              Text(
                                isAlumni
                                    ? 'Submitted by: ${r['student_name'] ?? ''} (${r['student_email'] ?? ''})'
                                    : 'Reviewer: ${r['alumni_name'] ?? 'Alumnus'}',
                                style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        _statusBadge(r['status']),
                      ],
                    ),
                    const SizedBox(height: 14),
                    if (r['request_notes'] != null && r['request_notes'].isNotEmpty) ...[
                      Text('Student Notes: ${r['request_notes']}', style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                      const SizedBox(height: 10),
                    ],
                    Row(
                      children: [
                        OutlinedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Viewing secure PDF: ${r['resume_file_url']}')),
                            );
                          },
                          icon: const Icon(Icons.visibility_outlined, size: 16),
                          label: const Text('View Resume PDF'),
                        ),
                        const SizedBox(width: 10),
                        if (isAlumni)
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(backgroundColor: AppColors.teal),
                            onPressed: () => _openProvideFeedbackDialog(context, r['id']),
                            icon: const Icon(Icons.rate_review, size: 16),
                            label: const Text('Provide Feedback & Tips'),
                          ),
                      ],
                    ),

                    // Display Alumni Feedback if provided
                    if (feedback != null) ...[
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.lightMintCard,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.teal.withOpacity(0.4)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.verified, color: AppColors.teal, size: 18),
                                const SizedBox(width: 8),
                                Text(
                                  'Feedback by ${feedback['alumni_name'] ?? 'Mentor'}',
                                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primaryNavy),
                                ),
                                const Spacer(),
                                Row(
                                  children: List.generate(
                                    5,
                                    (i) => Icon(
                                      Icons.star,
                                      size: 16,
                                      color: i < (feedback['rating'] ?? 5) ? Colors.amber : Colors.grey.shade300,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            const Text('Suggestions & Improvements:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
                            const SizedBox(height: 3),
                            Text(feedback['suggestions'] ?? '', style: const TextStyle(fontSize: 13, height: 1.4)),
                            if (feedback['recommendations'] != null && feedback['recommendations'].isNotEmpty) ...[
                              const SizedBox(height: 8),
                              const Text('Structure & ATS Recommendations:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
                              const SizedBox(height: 3),
                              Text(feedback['recommendations'] ?? '', style: const TextStyle(fontSize: 13, height: 1.4)),
                            ],
                            if (feedback['interview_tips'] != null && feedback['interview_tips'].isNotEmpty) ...[
                              const SizedBox(height: 8),
                              const Text('Interview Preparation Strategy:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
                              const SizedBox(height: 3),
                              Text(feedback['interview_tips'] ?? '', style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.primaryNavy)),
                            ],
                          ],
                        ),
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

  Widget _statusBadge(String status) {
    Color bg = AppColors.lightPeachCard;
    Color color = Colors.deepOrange;
    String label = status.replaceAll('_', ' ').toUpperCase();

    if (status == 'feedback_provided' || status == 'completed') {
      bg = AppColors.lightMintCard;
      color = AppColors.green;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color)),
    );
  }

  void _openSubmitResumeDialog(BuildContext context) {
    String? selectedAlumniId = _alumni.isNotEmpty ? _alumni[0]['profile_id'] : null;
    final roleCtrl = TextEditingController(text: 'Associate Software Engineer');
    final notesCtrl = TextEditingController(text: 'Please review ATS formatting and project impact bullet points.');
    final urlCtrl = TextEditingController(text: 'https://storage.supabase.co/resumes/rahul_resume_v2.pdf');

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setM) => AlertDialog(
          title: const Text('Submit Resume for Alumni Review'),
          content: SizedBox(
            width: 480,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: selectedAlumniId,
                  decoration: const InputDecoration(labelText: 'Choose Alumni Reviewer'),
                  items: _alumni.map((a) {
                    return DropdownMenuItem<String>(
                      value: a['profile_id'] as String,
                      child: Text('${a['full_name']} (${a['current_company']})'),
                    );
                  }).toList(),
                  onChanged: (v) => setM(() => selectedAlumniId = v),
                ),
                const SizedBox(height: 12),
                TextField(controller: roleCtrl, decoration: const InputDecoration(labelText: 'Target Job Role (e.g. SDE-1)')),
                const SizedBox(height: 12),
                TextField(controller: urlCtrl, decoration: const InputDecoration(labelText: 'Resume PDF Link / Supabase Storage URL')),
                const SizedBox(height: 12),
                TextField(controller: notesCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Questions or Focus Areas for Mentor')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (selectedAlumniId != null) {
                  Navigator.of(ctx).pop();
                  await ApiService.submitResumeReview(
                    selectedAlumniId!,
                    roleCtrl.text.trim(),
                    notesCtrl.text.trim(),
                    urlCtrl.text.trim(),
                    'Rahul_Kannan_Resume.pdf',
                  );
                  _fetchResumeData();
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Resume review request submitted!')));
                }
              },
              child: const Text('Submit for Review'),
            ),
          ],
        ),
      ),
    );
  }

  void _openProvideFeedbackDialog(BuildContext context, String reqId) {
    final sugCtrl = TextEditingController(text: 'Strong technical foundation. Highlight quantifiable performance metrics in your project descriptions.');
    final recCtrl = TextEditingController(text: 'Format skills with Languages first, followed by Cloud and Databases. Keep font size consistent 10-11pt.');
    final tipCtrl = TextEditingController(text: 'For technical rounds, practice thinking out loud and stating brute force time complexity first before optimizing.');
    int rating = 5;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setM) => AlertDialog(
          title: const Text('Submit Resume Feedback & Interview Guidance'),
          content: SizedBox(
            width: 500,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text('Overall Readiness Rating: ', style: TextStyle(fontWeight: FontWeight.bold)),
                      Row(
                        children: List.generate(5, (idx) {
                          return IconButton(
                            icon: Icon(
                              Icons.star,
                              color: idx < rating ? Colors.amber : Colors.grey.shade300,
                            ),
                            onPressed: () => setM(() => rating = idx + 1),
                          );
                        }),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(controller: sugCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Actionable Suggestions')),
                  const SizedBox(height: 12),
                  TextField(controller: recCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Structure & Formatting Recommendations')),
                  const SizedBox(height: 12),
                  TextField(controller: tipCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Interview Preparation Tips')),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.teal),
              onPressed: () async {
                Navigator.of(ctx).pop();
                await ApiService.submitResumeFeedback(
                  reqId,
                  sugCtrl.text.trim(),
                  recCtrl.text.trim(),
                  tipCtrl.text.trim(),
                  rating,
                );
                _fetchResumeData();
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Feedback published to student!')));
              },
              child: const Text('Publish Feedback'),
            ),
          ],
        ),
      ),
    );
  }
}
