import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/alumni_ui_kit.dart';

class InterestsSelectionScreen extends StatefulWidget {
  final VoidCallback onBack;
  final VoidCallback onContinue;

  const InterestsSelectionScreen({
    super.key,
    required this.onBack,
    required this.onContinue,
  });

  @override
  State<InterestsSelectionScreen> createState() => _InterestsSelectionScreenState();
}

class _InterestsSelectionScreenState extends State<InterestsSelectionScreen> {
  final Set<String> _selectedTags = {
    'Reading',
    'Software Dev',
    'AI & ML',
    'Self-care',
    'Work Life',
  };

  final List<String> _tags = [
    'TV/Movies',
    'Reading',
    'Gaming',
    'Studies',
    'Pets',
    'Travel',
    'Sports',
    'Software Dev',
    'AI & ML',
    'Cloud Computing',
    'Climate Change',
    'Culture',
    'Romance',
    'Shopping',
    'Self-care',
    'Language',
    'Placements',
    'GATE & Exams',
    'Astrology',
    'Fashion',
    'Outdoors',
    'Music',
    'Fitness',
    'Making Friends',
    'Startups',
    'Food',
    'Racing',
    'Work Life',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Bar with Back Button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CircleIconButton(
                    icon: Icons.chevron_left_rounded,
                    onTap: widget.onBack,
                  ),
                  const Text(
                    '9:30',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 44),
                ],
              ),
              const SizedBox(height: 20),

              // Progress Bar with Book Icon & 31% Badge
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.pastelLavender,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.menu_book_rounded,
                      size: 18,
                      color: AppColors.lavenderIcon,
                    ),
                  ),
                  const SizedBox(width: 10),
                  // 31% pill
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.darkCharcoal,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Text(
                      '31%',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Progress bar track
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: const LinearProgressIndicator(
                        value: 0.31,
                        backgroundColor: Color(0xFFF3E5EF),
                        valueColor: AlwaysStoppedAnimation(AppColors.primaryMagenta),
                        minHeight: 6,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 26),

              // Headline & Description
              const Text(
                'What Interested You?',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Select all that apply',
                style: TextStyle(
                  fontSize: 13.5,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 20),

              // Selectable Chip Cloud
              Expanded(
                child: SingleChildScrollView(
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 12,
                    children: _tags.map((tag) {
                      final isSelected = _selectedTags.contains(tag);
                      return InterestTagChip(
                        label: tag,
                        isSelected: isSelected,
                        onTap: () {
                          setState(() {
                            if (isSelected) {
                              _selectedTags.remove(tag);
                            } else {
                              _selectedTags.add(tag);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Full Width Vibrant Magenta CTA Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: widget.onContinue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryMagenta,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 0,
                    shadowColor: AppColors.primaryMagenta.withOpacity(0.4),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Text(
                        'Continue',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(width: 8),
                      Icon(Icons.arrow_forward_rounded, size: 18),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

