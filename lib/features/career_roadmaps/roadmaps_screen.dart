import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/api_service.dart';

class CareerRoadmapsScreen extends StatefulWidget {
  const CareerRoadmapsScreen({Key? key}) : super(key: key);

  @override
  State<CareerRoadmapsScreen> createState() => _CareerRoadmapsScreenState();
}

class _CareerRoadmapsScreenState extends State<CareerRoadmapsScreen> {
  List<dynamic> _roadmaps = [];
  bool _isLoading = true;
  int _selectedRoadmapIndex = 0;

  @override
  void initState() {
    super.initState();
    _fetchRoadmaps();
  }

  Future<void> _fetchRoadmaps() async {
    setState(() => _isLoading = true);
    try {
      final list = await ApiService.getRoadmaps();
      setState(() {
        _roadmaps = list;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _toggleMilestone(String milestoneId) async {
    await ApiService.toggleMilestone(milestoneId);
    _fetchRoadmaps();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()));
    }

    if (_roadmaps.isEmpty) {
      return const Center(child: Text('No roadmaps available.'));
    }

    final activeRoadmap = _roadmaps[_selectedRoadmapIndex];
    final milestones = activeRoadmap['milestones'] as List<dynamic>? ?? [];
    final progressPct = activeRoadmap['progress_percentage'] ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Personalized Career Roadmaps',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primaryNavy),
        ),
        const SizedBox(height: 4),
        const Text(
          'Step-by-step engineering tracks curated by alumni. Check off milestones as you build skills.',
          style: TextStyle(fontSize: 13.5, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 20),

        // Path Selector Tabs
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(_roadmaps.length, (idx) {
              final rm = _roadmaps[idx];
              final isSel = idx == _selectedRoadmapIndex;
              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: ChoiceChip(
                  label: Text('${rm['title']} (${rm['progress_percentage'] ?? 0}%)'),
                  selected: isSel,
                  selectedColor: AppColors.primaryNavy,
                  labelStyle: TextStyle(color: isSel ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.w600),
                  onSelected: (_) => setState(() => _selectedRoadmapIndex = idx),
                ),
              );
            }),
          ),
        ),

        const SizedBox(height: 24),

        // Active Roadmap Overview Card
        Container(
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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(activeRoadmap['title'] ?? '', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primaryNavy)),
                        const SizedBox(height: 4),
                        Text(activeRoadmap['description'] ?? '', style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.lightMintCard,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Text('$progressPct%', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.teal)),
                        const Text('Completed', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: AppColors.teal)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              LinearProgressIndicator(
                value: progressPct / 100,
                backgroundColor: AppColors.background,
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.teal),
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Milestones Stepper
        const Text('Roadmap Milestones & Tasks', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        const SizedBox(height: 14),

        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: milestones.length,
          separatorBuilder: (ctx, i) => const SizedBox(height: 12),
          itemBuilder: (ctx, idx) {
            final ms = milestones[idx];
            final isDone = ms['is_completed'] == true;

            return Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: isDone ? AppColors.lightMintCard.withOpacity(0.5) : AppColors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: isDone ? AppColors.teal.withOpacity(0.4) : AppColors.border),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Checkbox(
                    value: isDone,
                    activeColor: AppColors.teal,
                    onChanged: (_) => _toggleMilestone(ms['id']),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Step ${ms['step_order']}: ${ms['milestone_title']}',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            decoration: isDone ? TextDecoration.lineThrough : null,
                            color: isDone ? AppColors.textSecondary : AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(ms['description'] ?? '', style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.menu_book_outlined, size: 14, color: AppColors.primaryBlue),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                'Recommended: ${ms['learning_resources'] ?? ''}',
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.primaryBlue),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
