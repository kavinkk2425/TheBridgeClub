import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/auth_provider.dart';
import '../../core/services/api_service.dart';

class WebinarsScreen extends ConsumerStatefulWidget {
  const WebinarsScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<WebinarsScreen> createState() => _WebinarsScreenState();
}

class _WebinarsScreenState extends ConsumerState<WebinarsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<dynamic> _webinars = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _fetchWebinars();
  }

  Future<void> _fetchWebinars() async {
    setState(() => _isLoading = true);
    try {
      final list = await ApiService.getWebinars();
      setState(() {
        _webinars = list;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _registerWebinar(String webinarId, String title) async {
    final res = await ApiService.registerWebinar(webinarId);
    _fetchWebinars();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Registered for "$title"! Meeting link: ${res['meeting_link'] ?? 'Will be emailed'}'),
          backgroundColor: AppColors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final isAlumniOrAdmin = authState.role == 'alumni' || authState.role == 'admin';

    final upcoming = _webinars.where((w) => w['status'] == 'upcoming').toList();
    final completed = _webinars.where((w) => w['status'] == 'completed').toList();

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
                  'Webinars & Skill Sessions',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primaryNavy),
                ),
                SizedBox(height: 4),
                Text(
                  'Live masterclasses, interview tips, and tech architecture sessions conducted by GCE alumni.',
                  style: TextStyle(fontSize: 13.5, color: AppColors.textSecondary),
                ),
              ],
            ),
            if (isAlumniOrAdmin)
              ElevatedButton.icon(
                onPressed: () => _openCreateWebinarDialog(context),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Schedule Webinar'),
              ),
          ],
        ),

        const SizedBox(height: 20),

        Container(
          width: 320,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.border),
          ),
          child: TabBar(
            controller: _tabController,
            labelColor: AppColors.white,
            unselectedLabelColor: AppColors.textSecondary,
            indicatorSize: TabBarIndicatorSize.tab,
            indicator: BoxDecoration(
              color: AppColors.primaryNavy,
              borderRadius: BorderRadius.circular(8),
            ),
            tabs: [
              Tab(text: 'Upcoming (${upcoming.length})'),
              Tab(text: 'Completed (${completed.length})'),
            ],
          ),
        ),

        const SizedBox(height: 20),

        if (_isLoading)
          const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()))
        else
          SizedBox(
            height: 700,
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildWebinarList(upcoming, isUpcoming: true),
                _buildWebinarList(completed, isUpcoming: false),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildWebinarList(List<dynamic> list, {required bool isUpcoming}) {
    if (list.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(40),
        alignment: Alignment.center,
        child: Text(
          isUpcoming ? 'No upcoming webinars scheduled.' : 'No completed webinars recorded.',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 850 ? 2 : 1;
        final width = (constraints.maxWidth - (crossAxisCount - 1) * 16) / crossAxisCount;

        return SingleChildScrollView(
          child: Wrap(
            spacing: 16,
            runSpacing: 16,
            children: list.map((w) {
              return Container(
                width: width,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Banner Image
                    ClipRRect(
                      borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
                      child: Image.network(
                        w['banner_url'] != null && w['banner_url'].isNotEmpty
                            ? w['banner_url']
                            : 'https://images.unsplash.com/photo-1517694712202-14dd9538aa97?w=600',
                        height: 150,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: isUpcoming ? AppColors.lightMintCard : AppColors.lightPeachCard,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  isUpcoming ? 'UPCOMING' : 'RECORDED',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.bold,
                                    color: isUpcoming ? AppColors.teal : Colors.deepOrange,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              const Icon(Icons.people_outline, size: 16, color: AppColors.textSecondary),
                              const SizedBox(width: 4),
                              Text('${w['registered_count'] ?? 0} Registered', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            w['title'] ?? '',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            w['description'] ?? '',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 16),
                          // Speaker Row
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 18,
                                backgroundImage: NetworkImage(w['speaker_image_url'] ?? ''),
                              ),
                              const SizedBox(width: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(w['speaker_name'] ?? 'Speaker', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                  Text('${w['speaker_designation'] ?? ''} at ${w['speaker_company'] ?? ''}', style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          if (isUpcoming)
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryBlue),
                                onPressed: () => _registerWebinar(w['id'], w['title']),
                                icon: const Icon(Icons.how_to_reg, size: 18),
                                label: const Text('Register for Live Session'),
                              ),
                            )
                          else
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Opening recorded stream: ${w['recording_url'] ?? 'Stream available'}')),
                                  );
                                },
                                icon: const Icon(Icons.play_circle_outline, size: 18),
                                label: const Text('Watch Recording Stream'),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  void _openCreateWebinarDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final nameCtrl = TextEditingController(text: 'Karthik Subburaj');
    final compCtrl = TextEditingController(text: 'Google');
    final linkCtrl = TextEditingController(text: 'https://meet.google.com/gce-tech');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Schedule Live Alumni Webinar'),
        content: SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Webinar Title')),
              const SizedBox(height: 12),
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Speaker Name')),
              const SizedBox(height: 12),
              TextField(controller: compCtrl, decoration: const InputDecoration(labelText: 'Company / Organization')),
              const SizedBox(height: 12),
              TextField(controller: linkCtrl, decoration: const InputDecoration(labelText: 'Meeting Link (Google Meet/Zoom)')),
              const SizedBox(height: 12),
              TextField(controller: descCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Description & Agenda')),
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
                'speaker_name': nameCtrl.text.trim(),
                'speaker_designation': 'Senior Engineer',
                'speaker_company': compCtrl.text.trim(),
                'webinar_date': '2026-11-28T18:00:00Z',
                'duration_minutes': 60,
                'meeting_link': linkCtrl.text.trim(),
              });
              _fetchWebinars();
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Webinar announced!')));
            },
            child: const Text('Schedule'),
          ),
        ],
      ),
    );
  }
}
