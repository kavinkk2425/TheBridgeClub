import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/auth_provider.dart';
import '../../core/services/api_service.dart';

class JobsScreen extends ConsumerStatefulWidget {
  const JobsScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<JobsScreen> createState() => _JobsScreenState();
}

class _JobsScreenState extends ConsumerState<JobsScreen> {
  List<dynamic> _jobs = [];
  bool _isLoading = true;
  String _selectedType = 'all';
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchJobs();
  }

  Future<void> _fetchJobs() async {
    setState(() => _isLoading = true);
    try {
      final list = await ApiService.getJobs(
        jobType: _selectedType,
        search: _searchCtrl.text.trim(),
      );
      setState(() {
        _jobs = list;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final canPost = authState.role == 'alumni' || authState.role == 'admin';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Internships & Job Opportunities',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primaryNavy),
                ),
                SizedBox(height: 4),
                Text(
                  'Exclusive opportunities shared directly by GCE alumni at top tier tech firms.',
                  style: TextStyle(fontSize: 13.5, color: AppColors.textSecondary),
                ),
              ],
            ),
            if (canPost)
              ElevatedButton.icon(
                onPressed: () => _openCreateJobDialog(context),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Post Opportunity'),
              ),
          ],
        ),

        const SizedBox(height: 20),

        // Filter Bar
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchCtrl,
                  onSubmitted: (_) => _fetchJobs(),
                  decoration: const InputDecoration(
                    hintText: 'Search roles, companies (Zoho, AWS, Microsoft), or skills...',
                    prefixIcon: Icon(Icons.search, size: 20),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              DropdownButton<String>(
                value: _selectedType,
                underline: const SizedBox(),
                items: const [
                  DropdownMenuItem(value: 'all', child: Text('All Types')),
                  DropdownMenuItem(value: 'internship', child: Text('Internships')),
                  DropdownMenuItem(value: 'full_time', child: Text('Full-time Roles')),
                ],
                onChanged: (val) {
                  setState(() => _selectedType = val!);
                  _fetchJobs();
                },
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        if (_isLoading)
          const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()))
        else if (_jobs.isEmpty)
          const Center(child: Padding(padding: EdgeInsets.all(40), child: Text('No job openings found.')))
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _jobs.length,
            separatorBuilder: (ctx, i) => const SizedBox(height: 14),
            itemBuilder: (ctx, idx) {
              final j = _jobs[idx];
              final isIntern = j['job_type'] == 'internship';

              return Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isMobile = constraints.maxWidth < 550;

                    final headerBlock = Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppColors.lightBlueCard,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              j['company_name'] != null && j['company_name'].isNotEmpty ? j['company_name'][0] : 'J',
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primaryNavy),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 8,
                                runSpacing: 4,
                                children: [
                                  Text(j['title'] ?? '', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: isIntern ? AppColors.lightMintCard : AppColors.lightPeachCard,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      isIntern ? 'INTERNSHIP' : 'FULL-TIME',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: isIntern ? AppColors.teal : Colors.deepOrange,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${j['company_name'] ?? ''} • ${j['location'] ?? ''} ${j['is_remote'] == true ? '(Remote)' : ''}',
                                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: AppColors.primaryBlue),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );

                    final contentBlock = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 10),
                        Text(j['description'] ?? '', style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4)),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'Compensation: ${j['salary_or_stipend'] ?? 'Competitive'}',
                                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                              ),
                            ),
                            Text('Deadline: ${j['application_deadline'] ?? 'Open'}', style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
                          ],
                        ),
                      ],
                    );

                    final applyBtn = ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryNavy,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      ),
                      onPressed: () => _openApplyDialog(context, j),
                      child: const Text('Apply Now'),
                    );

                    if (isMobile) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          headerBlock,
                          contentBlock,
                          const SizedBox(height: 14),
                          SizedBox(width: double.infinity, child: applyBtn),
                        ],
                      );
                    }

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              headerBlock,
                              contentBlock,
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        applyBtn,
                      ],
                    );
                  },
                ),
              );
            },
          ),
      ],
    );
  }

  void _openApplyDialog(BuildContext context, dynamic job) {
    final noteCtrl = TextEditingController();
    final resumeUrlCtrl = TextEditingController(text: 'https://storage.supabase.co/resumes/rahul_resume_v2.pdf');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Apply to ${job['company_name']} - ${job['title']}'),
        content: Container(
          width: double.maxFinite,
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Submit your verified student profile and resume for review.', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
              const SizedBox(height: 16),
              TextField(
                controller: resumeUrlCtrl,
                decoration: const InputDecoration(labelText: 'Resume Link (Supabase Storage URL or PDF link)'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: noteCtrl,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Short Cover Note / Why are you a good fit?'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              final res = await ApiService.applyToJob(
                job['id'],
                resumeUrlCtrl.text.trim(),
                noteCtrl.text.trim(),
              );
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(res['message'] ?? 'Application submitted successfully!')),
              );
            },
            child: const Text('Submit Application'),
          ),
        ],
      ),
    );
  }

  void _openCreateJobDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final compCtrl = TextEditingController();
    final salCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String type = 'internship';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setM) => AlertDialog(
          title: const Text('Post Job Opening'),
          content: Container(
            width: double.maxFinite,
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title')),
                const SizedBox(height: 12),
                TextField(controller: compCtrl, decoration: const InputDecoration(labelText: 'Company')),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: type,
                  decoration: const InputDecoration(labelText: 'Type'),
                  items: const [
                    DropdownMenuItem(value: 'internship', child: Text('Internship')),
                    DropdownMenuItem(value: 'full_time', child: Text('Full-time')),
                  ],
                  onChanged: (v) => setM(() => type = v!),
                ),
                const SizedBox(height: 12),
                TextField(controller: salCtrl, decoration: const InputDecoration(labelText: 'Salary / Stipend')),
                const SizedBox(height: 12),
                TextField(controller: descCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Description')),
              ],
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
                  'location': 'Bengaluru',
                  'description': descCtrl.text.trim(),
                  'requirements': 'Open to engineering students.',
                  'required_skills': 'Python, SQL',
                  'salary_or_stipend': salCtrl.text.trim(),
                });
                _fetchJobs();
              },
              child: const Text('Publish'),
            ),
          ],
        ),
      ),
    );
  }
}
