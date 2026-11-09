import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/auth_provider.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  late TextEditingController _nameController;
  late TextEditingController _bioController;
  late TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).user ?? {};
    _nameController = TextEditingController(text: user['full_name'] ?? 'Rahul Kannan');
    _bioController = TextEditingController(text: user['bio'] ?? 'Final Year CSE Student at GCE Erode.');
    _phoneController = TextEditingController(text: user['phone'] ?? '+91 97911 22334');
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final user = authState.user ?? {};
    final isStudent = authState.role == 'student';
    final studentDetails = user['student_details'] as Map<String, dynamic>? ?? {};
    final alumniDetails = user['alumni_details'] as Map<String, dynamic>? ?? {};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'My Profile & Credentials',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primaryNavy),
        ),
        const SizedBox(height: 4),
        const Text(
          'Manage your academic information, skills inventory, and verified resume links.',
          style: TextStyle(fontSize: 13.5, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 24),

        // Profile Card
        Container(
          padding: const EdgeInsets.all(26),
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
                    radius: 40,
                    backgroundImage: user['avatar_url'] != null && user['avatar_url'].isNotEmpty
                        ? NetworkImage(user['avatar_url'])
                        : null,
                    child: user['avatar_url'] == null || user['avatar_url'].isEmpty
                        ? const Icon(Icons.person, size: 40)
                        : null,
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user['full_name'] ?? 'Rahul Kannan', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(user['email'] ?? 'rahul.student@gceerode.ac.in', style: const TextStyle(fontSize: 13.5, color: AppColors.textSecondary)),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(color: AppColors.lightBlueCard, borderRadius: BorderRadius.circular(12)),
                          child: Text(
                            authState.role.toUpperCase(),
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaryNavy),
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile information updated successfully!')));
                    },
                    child: const Text('Save Changes'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Divider(color: AppColors.border),
              const SizedBox(height: 20),

              // Edit Fields
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(labelText: 'Full Name'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextField(
                      controller: _phoneController,
                      decoration: const InputDecoration(labelText: 'Contact Phone Number'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _bioController,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Bio & Career Summary'),
              ),

              const SizedBox(height: 24),
              const Text('Academic & Professional Details', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),

              if (isStudent) ...[
                _detailTile('Anna University Register Number', studentDetails['register_number'] ?? '730421104045'),
                _detailTile('Degree & Major', studentDetails['degree'] ?? 'B.E. Computer Science and Engineering'),
                _detailTile('Batch Year', studentDetails['batch_year'] ?? '2023 - 2027'),
                _detailTile('Cumulative GPA (CGPA)', '${studentDetails['cgpa'] ?? 8.85} / 10.0'),
                _detailTile('Career Interest', studentDetails['career_interest'] ?? 'Software Engineering & Cloud'),
              ] else ...[
                _detailTile('Current Organization', alumniDetails['current_company'] ?? 'Google'),
                _detailTile('Designation', alumniDetails['designation'] ?? 'Staff Software Engineer'),
                _detailTile('Graduation Year', '${alumniDetails['graduation_year'] ?? 2017}'),
                _detailTile('Years of Experience', '${alumniDetails['years_of_experience'] ?? 8.5} Years'),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _detailTile(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          SizedBox(
            width: 220,
            child: Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
          ),
        ],
      ),
    );
  }
}
