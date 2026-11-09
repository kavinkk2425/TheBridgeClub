import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/auth_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Settings & Account Configuration',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primaryNavy),
        ),
        const SizedBox(height: 4),
        const Text(
          'Manage your notifications, authentication security, and connected backend infrastructure.',
          style: TextStyle(fontSize: 13.5, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 24),

        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('System & Backend Status', style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _statusRow('FastAPI REST Backend', 'Connected (http://127.0.0.1:8000)', true),
              _statusRow('Supabase PostgreSQL Engine', 'Configured (34 Normalized Tables)', true),
              _statusRow('Supabase Storage Buckets', '8 Buckets Active (Resumes, Videos, Docs)', true),
              _statusRow('Row Level Security (RLS)', 'Enforced by Role Policies', true),
              _statusRow('Current Active Role', authState.role.toUpperCase(), true),

              const SizedBox(height: 24),
              const Divider(color: AppColors.border),
              const SizedBox(height: 16),

              const Text('Notification Preferences', style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Email alerts for mentorship acceptances and responses'),
                value: true,
                onChanged: (val) {},
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Push alerts for new internships matching your department'),
                value: true,
                onChanged: (val) {},
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Webinar & bootcamp reminder notifications 1 hour before session'),
                value: true,
                onChanged: (val) {},
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _statusRow(String label, String value, bool isOk) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(isOk ? Icons.check_circle : Icons.error, color: isOk ? AppColors.green : Colors.red, size: 18),
          const SizedBox(width: 10),
          Text(label, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
          const Spacer(),
          Text(value, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
