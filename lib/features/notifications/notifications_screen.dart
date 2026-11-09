import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/auth_provider.dart';
import '../../core/services/api_service.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  List<dynamic> _notifications = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchNotes();
  }

  Future<void> _fetchNotes() async {
    setState(() => _isLoading = true);
    try {
      final res = await ApiService.getNotifications();
      setState(() {
        _notifications = res['notifications'] as List<dynamic>? ?? [];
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
                  'Notifications & Alerts',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primaryNavy),
                ),
                SizedBox(height: 4),
                Text(
                  'Stay updated on mentorship responses, resume feedback, event reminders, and job postings.',
                  style: TextStyle(fontSize: 13.5, color: AppColors.textSecondary),
                ),
              ],
            ),
            OutlinedButton.icon(
              onPressed: () {
                ref.read(authProvider.notifier).clearNotifications();
                _fetchNotes();
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('All marked as read.')));
              },
              icon: const Icon(Icons.done_all, size: 16),
              label: const Text('Mark All as Read'),
            ),
          ],
        ),
        const SizedBox(height: 24),

        if (_isLoading)
          const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()))
        else if (_notifications.isEmpty)
          Container(
            padding: const EdgeInsets.all(40),
            alignment: Alignment.center,
            decoration: BoxDecoration(color: AppColors.white, borderRadius: BorderRadius.circular(16)),
            child: const Text('No notifications at this time.', style: TextStyle(color: AppColors.textSecondary)),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _notifications.length,
            separatorBuilder: (ctx, i) => const SizedBox(height: 12),
            itemBuilder: (ctx, idx) {
              final n = _notifications[idx];
              final isRead = n['is_read'] == true;

              return Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: isRead ? AppColors.white : AppColors.lightBlueCard.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: isRead ? AppColors.border : AppColors.primaryBlue.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isRead ? AppColors.background : AppColors.primaryBlue,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.notifications_active,
                        size: 18,
                        color: isRead ? AppColors.textSecondary : Colors.white,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(n['title'] ?? '', style: TextStyle(fontSize: 14.5, fontWeight: isRead ? FontWeight.w600 : FontWeight.bold, color: AppColors.textPrimary)),
                          const SizedBox(height: 4),
                          Text(n['message'] ?? '', style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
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
