import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/api_service.dart';

class ResourcesScreen extends StatefulWidget {
  const ResourcesScreen({Key? key}) : super(key: key);

  @override
  State<ResourcesScreen> createState() => _ResourcesScreenState();
}

class _ResourcesScreenState extends State<ResourcesScreen> {
  List<dynamic> _resources = [];
  bool _isLoading = true;
  String _selectedCategory = 'All';
  final TextEditingController _searchCtrl = TextEditingController();

  final List<String> _categories = [
    'All',
    'Technical Interview Questions',
    'Python',
    'Java',
    'SQL',
    'Data Structures and Algorithms',
    'Data Engineering',
    'Cloud Computing',
    'Aptitude',
    'Communication Skills',
    'Resume Templates',
  ];

  @override
  void initState() {
    super.initState();
    _fetchResources();
  }

  Future<void> _fetchResources() async {
    setState(() => _isLoading = true);
    try {
      final list = await ApiService.getResources(
        category: _selectedCategory,
        search: _searchCtrl.text.trim(),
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
          'Centralized Career Resource Library',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primaryNavy),
        ),
        const SizedBox(height: 4),
        const Text(
          'Download vetted technical notes, cheat sheets, interview questions, and ATS resume templates.',
          style: TextStyle(fontSize: 13.5, color: AppColors.textSecondary),
        ),

        const SizedBox(height: 20),

        // Search Bar
        TextField(
          controller: _searchCtrl,
          onSubmitted: (_) => _fetchResources(),
          decoration: const InputDecoration(
            hintText: 'Search resources by title, category, or keyword...',
            prefixIcon: Icon(Icons.search, size: 20),
          ),
        ),

        const SizedBox(height: 16),

        // Category Filter Chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _categories.map((c) {
              final isSel = _selectedCategory == c;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(c),
                  selected: isSel,
                  selectedColor: AppColors.primaryNavy,
                  labelStyle: TextStyle(color: isSel ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.w500, fontSize: 12.5),
                  onSelected: (_) {
                    setState(() => _selectedCategory = c);
                    _fetchResources();
                  },
                ),
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 24),

        if (_isLoading)
          const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()))
        else if (_resources.isEmpty)
          const Center(child: Padding(padding: EdgeInsets.all(40), child: Text('No resources found in this category.')))
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final crossAxisCount = constraints.maxWidth > 900 ? 3 : (constraints.maxWidth > 550 ? 2 : 1);
              final width = (constraints.maxWidth - (crossAxisCount - 1) * 16) / crossAxisCount;

              return Wrap(
                spacing: 16,
                runSpacing: 16,
                children: _resources.map((res) {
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
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: res['resource_type'] == 'doc' ? AppColors.lightPeachCard : AppColors.lightBlueCard,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                res['resource_type'] == 'doc' ? Icons.description : Icons.picture_as_pdf,
                                color: res['resource_type'] == 'doc' ? Colors.deepOrange : AppColors.primaryBlue,
                                size: 22,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(6)),
                              child: Text(res['file_size'] ?? '2.0 MB', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(res['title'] ?? '', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                        const SizedBox(height: 6),
                        Text(res['description'] ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(color: AppColors.lightMintCard, borderRadius: BorderRadius.circular(4)),
                              child: Text(res['category'] ?? '', style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: AppColors.teal)),
                            ),
                            const Spacer(),
                            Text('${res['download_count'] ?? 0} downloads', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                          ],
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryNavy),
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Downloading file from Supabase Storage: ${res['file_url']}')),
                              );
                            },
                            icon: const Icon(Icons.download, size: 16),
                            label: const Text('Download Resource'),
                          ),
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
