import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/auth_provider.dart';
import '../../core/services/api_service.dart';

class AlumniMatchingScreen extends ConsumerStatefulWidget {
  const AlumniMatchingScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<AlumniMatchingScreen> createState() => _AlumniMatchingScreenState();
}

class _AlumniMatchingScreenState extends ConsumerState<AlumniMatchingScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedDomain = 'All';
  String _selectedCompany = '';
  List<dynamic> _alumniList = [];
  List<dynamic> _recommendations = [];
  bool _isLoading = true;

  final List<String> _domains = [
    'All',
    'Software Development',
    'Cloud Computing',
    'Data Engineering',
    'AI & Machine Learning',
    'Cybersecurity',
    'VLSI & Embedded Systems',
  ];

  @override
  void initState() {
    super.initState();
    _fetchAlumni();
  }

  Future<void> _fetchAlumni() async {
    setState(() => _isLoading = true);
    try {
      final futures = await Future.wait([
        ApiService.getAlumni(
          search: _searchController.text.trim(),
          domain: _selectedDomain,
          company: _selectedCompany,
        ),
        ApiService.getRecommendations(),
      ]);

      setState(() {
        _alumniList = futures[0];
        _recommendations = futures[1];
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title & Header
        const Text(
          'Smart Student-Alumni Matching',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primaryNavy),
        ),
        const SizedBox(height: 6),
        const Text(
          'Search verified GCE Erode alumni across global tech leaders, filter by department, domain, or skills, and request 1-on-1 mentorship.',
          style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),

        const SizedBox(height: 20),

        // Search & Filters Bar
        _buildFilterBar(),

        const SizedBox(height: 24),

        // Smart Recommendations Section
        if (_recommendations.isNotEmpty && _selectedDomain == 'All' && _searchController.text.isEmpty) ...[
          _buildRecommendationsSection(),
          const SizedBox(height: 28),
        ],

        // Alumni Directory Grid
        const Text(
          'All Verified Alumni Mentors',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 14),

        if (_isLoading)
          const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()))
        else if (_alumniList.isEmpty)
          _buildEmptyState()
        else
          _buildAlumniGrid(),
      ],
    );
  }

  Widget _buildFilterBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onSubmitted: (_) => _fetchAlumni(),
                  decoration: InputDecoration(
                    hintText: 'Search by alumni name, company (Google, AWS), skills (Python, SQL)...',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.arrow_forward, size: 18),
                      onPressed: _fetchAlumni,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _domains.map((dom) {
                final isSelected = _selectedDomain == dom;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(dom),
                    selected: isSelected,
                    onSelected: (val) {
                      setState(() => _selectedDomain = dom);
                      _fetchAlumni();
                    },
                    selectedColor: AppColors.primaryNavy,
                    labelStyle: TextStyle(
                      fontSize: 12.5,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                      color: isSelected ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.auto_awesome, color: AppColors.teal, size: 20),
            const SizedBox(width: 8),
            const Text(
              'AI Recommended Mentors for Your Profile',
              style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 175,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _recommendations.length,
            separatorBuilder: (ctx, i) => const SizedBox(width: 14),
            itemBuilder: (ctx, idx) {
              final rec = _recommendations[idx];
              return Container(
                width: 280,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.lightMintCard,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.teal.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundImage: rec['avatar_url'] != null && rec['avatar_url'].isNotEmpty
                              ? NetworkImage(rec['avatar_url'])
                              : null,
                          child: rec['avatar_url'] == null || rec['avatar_url'].isEmpty
                              ? const Icon(Icons.person, size: 20)
                              : null,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(rec['full_name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                              Text(rec['current_company'] ?? '', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${rec['designation'] ?? ''} • ${rec['professional_domain'] ?? ''}',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
                    ),
                    const Spacer(),
                    SizedBox(
                      width: double.infinity,
                      height: 32,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.teal,
                          padding: EdgeInsets.zero,
                        ),
                        onPressed: () => _openAlumniProfileModal(rec['profile_id']),
                        child: const Text('View Mentor Profile', style: TextStyle(fontSize: 12)),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAlumniGrid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 900 ? 3 : (constraints.maxWidth > 550 ? 2 : 1);
        final width = (constraints.maxWidth - (crossAxisCount - 1) * 16) / crossAxisCount;

        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: _alumniList.map((al) {
            return Container(
              width: width,
              padding: const EdgeInsets.all(20),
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
                        radius: 26,
                        backgroundImage: al['avatar_url'] != null && al['avatar_url'].isNotEmpty
                            ? NetworkImage(al['avatar_url'])
                            : null,
                        child: al['avatar_url'] == null || al['avatar_url'].isEmpty
                            ? const Icon(Icons.person, size: 26)
                            : null,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(al['full_name'] ?? '', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                            Text(al['current_company'] ?? '', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.primaryBlue)),
                            Text('Batch ${al['graduation_year'] ?? ''} • ${al['department_name'] ?? ''}', style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(al['designation'] ?? '', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                  const SizedBox(height: 4),
                  Text(al['bio'] ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  const SizedBox(height: 12),
                  // Skills Chips
                  if (al['skills'] != null && (al['skills'] as List).isNotEmpty)
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: (al['skills'] as List).take(3).map((s) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(color: AppColors.lightBlueCard, borderRadius: BorderRadius.circular(6)),
                          child: Text(s.toString(), style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w500, color: AppColors.primaryBlue)),
                        );
                      }).toList(),
                    ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _openAlumniProfileModal(al['profile_id']),
                          child: const Text('Profile', style: TextStyle(fontSize: 12.5)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => _openRequestMentorshipDialog(al),
                          child: const Text('Connect', style: TextStyle(fontSize: 12.5)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(16)),
      child: const Column(
        children: [
          Icon(Icons.search_off, size: 48, color: AppColors.textSecondary),
          SizedBox(height: 12),
          Text('No alumni found matching your criteria', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          SizedBox(height: 6),
          Text('Try adjusting your search terms or domain filters.', style: TextStyle(color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  void _openAlumniProfileModal(String profileId) {
    final al = _alumniList.firstWhere((element) => element['profile_id'] == profileId, orElse: () => _recommendations.firstWhere((r) => r['profile_id'] == profileId, orElse: () => null));
    if (al == null) return;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        contentPadding: const EdgeInsets.all(24),
        content: Container(
          width: double.maxFinite,
          constraints: const BoxConstraints(maxWidth: 500),
          child: SingleChildScrollView(
            child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(radius: 32, backgroundImage: NetworkImage(al['avatar_url'] ?? '')),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(al['full_name'] ?? '', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        Text('${al['designation'] ?? ''} at ${al['current_company'] ?? ''}', style: const TextStyle(color: AppColors.primaryBlue, fontWeight: FontWeight.w600)),
                        Text('${al['department_name'] ?? 'CSE'} • Batch of ${al['graduation_year'] ?? '2017'}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const Text('About Mentor', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 6),
              Text(al['bio'] ?? 'GCE Erode graduate working in software engineering and cloud systems.', style: const TextStyle(fontSize: 13, height: 1.4)),
              const SizedBox(height: 16),
              const Text('Professional Domain', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 4),
              Text(al['professional_domain'] ?? 'Software Development', style: const TextStyle(color: AppColors.teal, fontWeight: FontWeight.w600)),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    _openRequestMentorshipDialog(al);
                  },
                  child: const Text('Request 1-on-1 Mentorship'),
                ),
              ),
            ],
          ),
          ),
        ),
      ),
    );
  }

  void _openRequestMentorshipDialog(dynamic al) {
    final goalsCtrl = TextEditingController();
    final msgCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Request Mentorship from ${al['full_name']}'),
        content: Container(
          width: double.maxFinite,
          constraints: const BoxConstraints(maxWidth: 460),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: goalsCtrl,
                decoration: const InputDecoration(labelText: 'Mentorship Goals (e.g. Campus Placement, FAANG prep)'),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: msgCtrl,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Personal Message to Mentor'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              await ApiService.createMentorshipRequest(
                al['profile_id'],
                goalsCtrl.text.trim().isNotEmpty ? goalsCtrl.text.trim() : 'Career Guidance',
                msgCtrl.text.trim(),
              );
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Mentorship request sent to ${al['full_name']}!')),
              );
            },
            child: const Text('Submit Request'),
          ),
        ],
      ),
    );
  }
}
