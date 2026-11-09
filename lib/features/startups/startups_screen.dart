import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/api_service.dart';

class StartupsScreen extends StatefulWidget {
  const StartupsScreen({Key? key}) : super(key: key);

  @override
  State<StartupsScreen> createState() => _StartupsScreenState();
}

class _StartupsScreenState extends State<StartupsScreen> {
  List<dynamic> _startups = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchStartups();
  }

  Future<void> _fetchStartups() async {
    setState(() => _isLoading = true);
    try {
      final list = await ApiService.getStartupIdeas();
      setState(() {
        _startups = list;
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
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Startup & Innovation Support',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primaryNavy),
                ),
                SizedBox(height: 4),
                Text(
                  'Showcase innovative student venture ideas and connect with alumni angel investors and startup founders.',
                  style: TextStyle(fontSize: 13.5, color: AppColors.textSecondary),
                ),
              ],
            ),
            ElevatedButton.icon(
              onPressed: () => _openSubmitIdeaDialog(context),
              icon: const Icon(Icons.rocket_launch, size: 18),
              label: const Text('Pitch Your Startup Idea'),
            ),
          ],
        ),

        const SizedBox(height: 24),

        if (_isLoading)
          const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()))
        else if (_startups.isEmpty)
          const Center(child: Padding(padding: EdgeInsets.all(40), child: Text('No startup pitches yet. Be the first!')))
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _startups.length,
            separatorBuilder: (ctx, i) => const SizedBox(height: 16),
            itemBuilder: (ctx, idx) {
              final su = _startups[idx];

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
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(color: AppColors.lightPeachCard, borderRadius: BorderRadius.circular(12)),
                          child: const Icon(Icons.lightbulb, color: Colors.deepOrange, size: 26),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(su['title'] ?? '', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                              Text('Pitched by ${su['author_name'] ?? 'Founder'} • Industry: ${su['industry'] ?? 'Tech'}',
                                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: AppColors.primaryBlue)),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: AppColors.lightMintCard, borderRadius: BorderRadius.circular(8)),
                          child: Text(su['funding_stage'] ?? 'Idea Stage', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.teal)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(su['summary'] ?? '', style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(8)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Problem Statement:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                          Text(su['problem_statement'] ?? '', style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
                          const SizedBox(height: 6),
                          const Text('Proposed Solution:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                          Text(su['solution'] ?? '', style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.favorite, color: Colors.redAccent, size: 20),
                          onPressed: () async {
                            await ApiService.upvoteStartup(su['id']);
                            _fetchStartups();
                          },
                        ),
                        Text('${su['likes_count'] ?? 0} Upvotes', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const Spacer(),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(backgroundColor: AppColors.teal),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Incubation & mentor connect request sent to GCE Alumni Entrepreneur Network!')),
                            );
                          },
                          icon: const Icon(Icons.handshake, size: 16),
                          label: const Text('Mentor / Invest in this Startup'),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }

  void _openSubmitIdeaDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final indCtrl = TextEditingController(text: 'AgriTech & IoT');
    final sumCtrl = TextEditingController();
    final probCtrl = TextEditingController();
    final solCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Pitch Startup Idea to Alumni Investors'),
        content: SizedBox(
          width: 500,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Startup / Venture Name')),
                const SizedBox(height: 12),
                TextField(controller: indCtrl, decoration: const InputDecoration(labelText: 'Industry / Domain')),
                const SizedBox(height: 12),
                TextField(controller: sumCtrl, decoration: const InputDecoration(labelText: 'One-line Elevator Pitch')),
                const SizedBox(height: 12),
                TextField(controller: probCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Problem Statement')),
                const SizedBox(height: 12),
                TextField(controller: solCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Technical Solution / Innovation')),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (titleCtrl.text.isNotEmpty) {
                Navigator.of(ctx).pop();
                await ApiService.submitStartupIdea({
                  'title': titleCtrl.text.trim(),
                  'industry': indCtrl.text.trim(),
                  'summary': sumCtrl.text.trim(),
                  'problem_statement': probCtrl.text.trim(),
                  'solution': solCtrl.text.trim(),
                  'funding_stage': 'Prototype Stage',
                });
                _fetchStartups();
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Startup pitch published to alumni community!')));
              }
            },
            child: const Text('Submit Pitch'),
          ),
        ],
      ),
    );
  }
}
