import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/auth_provider.dart';
import '../../core/services/api_service.dart';

class SupportScreen extends ConsumerStatefulWidget {
  const SupportScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends ConsumerState<SupportScreen> {
  List<dynamic> _tickets = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchTickets();
  }

  Future<void> _fetchTickets() async {
    setState(() => _isLoading = true);
    try {
      final list = await ApiService.getSupportRequests();
      setState(() {
        _tickets = list;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final isAdmin = authState.role == 'admin';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isAdmin ? 'Student Helpdesk & Support Resolution' : 'Student Support & Inquiries',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primaryNavy),
                ),
                const SizedBox(height: 4),
                Text(
                  isAdmin
                      ? 'Review student inquiries regarding alumni matching, scholarship verification, and mock interviews.'
                      : 'Submit a ticket for technical help, mentorship assignment, or scholarship guidance.',
                  style: const TextStyle(fontSize: 13.5, color: AppColors.textSecondary),
                ),
              ],
            ),
            if (!isAdmin)
              ElevatedButton.icon(
                onPressed: () => _openNewTicketDialog(context),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Open Support Ticket'),
              ),
          ],
        ),
        const SizedBox(height: 24),

        if (_isLoading)
          const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()))
        else if (_tickets.isEmpty)
          const Center(child: Padding(padding: EdgeInsets.all(40), child: Text('No active support tickets.')))
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _tickets.length,
            separatorBuilder: (ctx, i) => const SizedBox(height: 16),
            itemBuilder: (ctx, idx) {
              final t = _tickets[idx];
              final isResolved = t['status'] == 'resolved';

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
                        Text(t['subject'] ?? '', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: isResolved ? AppColors.lightMintCard : AppColors.lightPeachCard,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            (t['status'] ?? 'open').toUpperCase(),
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isResolved ? AppColors.teal : Colors.deepOrange),
                          ),
                        ),
                        const Spacer(),
                        Text(t['category'] ?? '', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(t['description'] ?? '', style: const TextStyle(fontSize: 13.5, color: AppColors.textPrimary)),
                    if (t['admin_response'] != null && (t['admin_response'] as String).isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.lightBlueCard,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.admin_panel_settings, color: AppColors.primaryNavy, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Administrator Response: ${t['admin_response']}',
                                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: AppColors.primaryNavy),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (isAdmin && !isResolved) ...[
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: AppColors.teal),
                            onPressed: () => _openResolveDialog(context, t['id']),
                            child: const Text('Resolve & Reply to Student'),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
      ],
    );
  }

  void _openNewTicketDialog(BuildContext context) {
    final subCtrl = TextEditingController();
    final catCtrl = TextEditingController(text: 'Mentorship Query');
    final descCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Open Support Ticket'),
        content: SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: catCtrl, decoration: const InputDecoration(labelText: 'Category')),
              const SizedBox(height: 12),
              TextField(controller: subCtrl, decoration: const InputDecoration(labelText: 'Subject / Issue')),
              const SizedBox(height: 12),
              TextField(controller: descCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Detailed Explanation')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (subCtrl.text.isNotEmpty) {
                Navigator.of(ctx).pop();
                await ApiService.submitSupportRequest(catCtrl.text.trim(), subCtrl.text.trim(), descCtrl.text.trim());
                _fetchTickets();
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Support ticket opened!')));
              }
            },
            child: const Text('Submit Ticket'),
          ),
        ],
      ),
    );
  }

  void _openResolveDialog(BuildContext context, String ticketId) {
    final resCtrl = TextEditingController(text: 'Issue investigated and resolved. Assigned senior alumni mentor for your preparation.');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Resolve Support Ticket'),
        content: SizedBox(
          width: 460,
          child: TextField(controller: resCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Resolution Message to Student')),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.teal),
            onPressed: () async {
              Navigator.of(ctx).pop();
              await ApiService.resolveSupportTicket(ticketId, resCtrl.text.trim());
              _fetchTickets();
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ticket resolved and notification sent!')));
            },
            child: const Text('Confirm Resolution'),
          ),
        ],
      ),
    );
  }
}
