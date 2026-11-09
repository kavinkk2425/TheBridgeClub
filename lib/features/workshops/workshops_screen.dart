import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/api_service.dart';

class WorkshopsScreen extends StatefulWidget {
  const WorkshopsScreen({Key? key}) : super(key: key);

  @override
  State<WorkshopsScreen> createState() => _WorkshopsScreenState();
}

class _WorkshopsScreenState extends State<WorkshopsScreen> {
  List<dynamic> _workshops = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchWorkshops();
  }

  Future<void> _fetchWorkshops() async {
    setState(() => _isLoading = true);
    try {
      final list = await ApiService.getWorkshops();
      setState(() {
        _workshops = list;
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
          'Workshops & Industry Bootcamps',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primaryNavy),
        ),
        const SizedBox(height: 4),
        const Text(
          'Hands-on technical bootcamps with practical code repositories and industry certification materials.',
          style: TextStyle(fontSize: 13.5, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 24),

        if (_isLoading)
          const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()))
        else if (_workshops.isEmpty)
          const Center(child: Padding(padding: EdgeInsets.all(40), child: Text('No workshops currently active.')))
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final crossAxisCount = constraints.maxWidth > 850 ? 2 : 1;
              final width = (constraints.maxWidth - (crossAxisCount - 1) * 16) / crossAxisCount;

              return Wrap(
                spacing: 16,
                runSpacing: 16,
                children: _workshops.map((wk) {
                  return Container(
                    width: width,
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
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.lightMintCard,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${wk['duration_hours'] ?? 4} Hours Immersion',
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.teal),
                              ),
                            ),
                            const Spacer(),
                            const Icon(Icons.people, size: 16, color: AppColors.textSecondary),
                            const SizedBox(width: 4),
                            Text('${wk['registered_count'] ?? 0} Enrolled', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          wk['title'] ?? '',
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                        ),
                        const SizedBox(height: 6),
                        Text(wk['description'] ?? '', style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4)),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            const Icon(Icons.person_pin, size: 18, color: AppColors.primaryBlue),
                            const SizedBox(width: 8),
                            Text(
                              'Trainer: ${wk['trainer_name'] ?? ''} (${wk['trainer_organization'] ?? ''})',
                              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.place_outlined, size: 18, color: AppColors.textSecondary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                wk['venue_or_link'] ?? '',
                                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryNavy),
                                onPressed: () async {
                                  final res = await ApiService.registerWorkshop(wk['id']);
                                  _fetchWorkshops();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(res['message'] ?? 'Enrolled in workshop!')),
                                  );
                                },
                                child: const Text('Enroll in Bootcamp'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            OutlinedButton.icon(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Downloading slides & code: ${wk['materials_url'] ?? 'materials'}')),
                                );
                              },
                              icon: const Icon(Icons.download, size: 16),
                              label: const Text('Materials'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }).toList(),
              );
            },
          ),
      ],
    );
  }
}
