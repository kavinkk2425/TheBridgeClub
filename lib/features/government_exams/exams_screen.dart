import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/api_service.dart';

class GovernmentExamsScreen extends StatefulWidget {
  const GovernmentExamsScreen({Key? key}) : super(key: key);

  @override
  State<GovernmentExamsScreen> createState() => _GovernmentExamsScreenState();
}

class _GovernmentExamsScreenState extends State<GovernmentExamsScreen> {
  List<dynamic> _resources = [];
  bool _isLoading = true;
  String _selectedExam = 'ALL';
  String _selectedCategory = 'ALL';

  final List<String> _examTypes = ['ALL', 'TNPSC', 'UPSC', 'SSC'];
  final List<String> _categories = ['ALL', 'study_plan', 'pyq', 'practice_test'];

  @override
  void initState() {
    super.initState();
    _fetchExams();
  }

  Future<void> _fetchExams() async {
    setState(() => _isLoading = true);
    try {
      final list = await ApiService.getExamResources(
        examType: _selectedExam,
        category: _selectedCategory,
      );
      setState(() {
        _resources = list;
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
        const Text(
          'Competitive & Government Exam Support',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primaryNavy),
        ),
        const SizedBox(height: 4),
        const Text(
          'Study plans, previous year papers (PYQs), and mock practice tests for TNPSC CESE, UPSC IES, and SSC exams.',
          style: TextStyle(fontSize: 13.5, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 20),

        // Exam Type Chips
        Row(
          children: _examTypes.map((ex) {
            final isSel = _selectedExam == ex;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(ex == 'ALL' ? 'All Exams' : ex),
                selected: isSel,
                onSelected: (_) {
                  setState(() => _selectedExam = ex);
                  _fetchExams();
                },
              ),
            );
          }).toList(),
        ),

        const SizedBox(height: 24),

        if (_isLoading)
          const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()))
        else if (_resources.isEmpty)
          const Center(child: Padding(padding: EdgeInsets.all(40), child: Text('No exam materials found.')))
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _resources.length,
            separatorBuilder: (ctx, i) => const SizedBox(height: 14),
            itemBuilder: (ctx, idx) {
              final r = _resources[idx];
              return Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.lightPeachCard,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.assignment, color: Colors.deepOrange, size: 24),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(r['title'] ?? '', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              const SizedBox(width: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(color: AppColors.lightBlueCard, borderRadius: BorderRadius.circular(6)),
                                child: Text(r['exam_type'] ?? '', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaryNavy)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(r['description'] ?? '', style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4)),
                          const SizedBox(height: 8),
                          Text('Category: ${(r['category'] ?? '').replaceAll('_', ' ').toUpperCase()} • Session ${r['year_or_session'] ?? '2026'}',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.primaryBlue)),
                        ],
                      ),
                    ),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryNavy),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Downloading study material: ${r['file_url']}')),
                        );
                      },
                      icon: const Icon(Icons.download, size: 16),
                      label: const Text('Download PDF'),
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
