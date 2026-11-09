import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/api_service.dart';

class DiscussionsScreen extends ConsumerStatefulWidget {
  const DiscussionsScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<DiscussionsScreen> createState() => _DiscussionsScreenState();
}

class _DiscussionsScreenState extends ConsumerState<DiscussionsScreen> {
  List<dynamic> _groups = [];
  List<dynamic> _posts = [];
  bool _isLoading = true;
  String? _selectedGroupId;

  @override
  void initState() {
    super.initState();
    _fetchDiscussions();
  }

  Future<void> _fetchDiscussions() async {
    setState(() => _isLoading = true);
    try {
      final futures = await Future.wait([
        ApiService.getDiscussionGroups(),
        ApiService.getDiscussionPosts(groupId: _selectedGroupId),
      ]);

      setState(() {
        _groups = futures[0];
        _posts = futures[1];
        if (_selectedGroupId == null && _groups.isNotEmpty) {
          _selectedGroupId = _groups[0]['id'];
        }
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
                  'Peer Learning & Group Discussions',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.primaryNavy),
                ),
                SizedBox(height: 4),
                Text(
                  'Collaborative discussion groups for DSA, Cloud, GATE, and campus interview questions.',
                  style: TextStyle(fontSize: 13.5, color: AppColors.textSecondary),
                ),
              ],
            ),
            ElevatedButton.icon(
              onPressed: () => _openNewPostDialog(context),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('New Question / Topic'),
            ),
          ],
        ),

        const SizedBox(height: 20),

        // Group selector chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _groups.map((g) {
              final isSel = _selectedGroupId == g['id'];
              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: ChoiceChip(
                  label: Text('${g['name']} (${g['member_count']} members)'),
                  selected: isSel,
                  selectedColor: AppColors.primaryNavy,
                  labelStyle: TextStyle(color: isSel ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.w600),
                  onSelected: (_) {
                    setState(() => _selectedGroupId = g['id']);
                    _fetchDiscussions();
                  },
                ),
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 24),

        if (_isLoading)
          const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()))
        else if (_posts.isEmpty)
          const Center(child: Padding(padding: EdgeInsets.all(40), child: Text('No discussion threads yet. Post a question!')))
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _posts.length,
            separatorBuilder: (ctx, i) => const SizedBox(height: 16),
            itemBuilder: (ctx, idx) {
              final p = _posts[idx];
              final replies = p['replies'] as List<dynamic>? ?? [];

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
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: AppColors.lightBlueCard,
                          child: Text(p['author_name'] != null ? p['author_name'][0] : 'U', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryNavy)),
                        ),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p['author_name'] ?? 'User', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                            const Text('GCE Student Member', style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
                          ],
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.thumb_up_alt_outlined, size: 18, color: AppColors.primaryBlue),
                          onPressed: () async {
                            await ApiService.likePost(p['id']);
                            _fetchDiscussions();
                          },
                        ),
                        Text('${p['likes_count'] ?? 0}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(p['title'] ?? '', style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                    const SizedBox(height: 6),
                    Text(p['content'] ?? '', style: const TextStyle(fontSize: 13.5, color: AppColors.textPrimary, height: 1.4)),
                    const SizedBox(height: 16),

                    // Replies Section
                    if (replies.isNotEmpty) ...[
                      const Divider(color: AppColors.border),
                      const SizedBox(height: 8),
                      const Text('Answers & Replies:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textSecondary)),
                      const SizedBox(height: 8),
                      ...replies.map((r) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(r['author_name'] ?? 'Alumnus', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5, color: AppColors.primaryNavy)),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                    decoration: BoxDecoration(color: AppColors.lightMintCard, borderRadius: BorderRadius.circular(4)),
                                    child: const Text('ALUMNI MENTOR', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppColors.teal)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(r['content'] ?? '', style: const TextStyle(fontSize: 13, height: 1.35)),
                            ],
                          ),
                        );
                      }),
                    ],

                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton.icon(
                          onPressed: () => _openReplyDialog(context, p['id']),
                          icon: const Icon(Icons.reply, size: 16),
                          label: const Text('Post Reply'),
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

  void _openNewPostDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final contentCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Post Discussion Topic / Question'),
        content: Container(
          width: double.maxFinite,
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Topic Title / Question')),
              const SizedBox(height: 12),
              TextField(controller: contentCtrl, maxLines: 4, decoration: const InputDecoration(labelText: 'Elaborate your problem statement or query')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (_selectedGroupId != null && titleCtrl.text.isNotEmpty) {
                Navigator.of(ctx).pop();
                await ApiService.createDiscussionPost(_selectedGroupId!, titleCtrl.text.trim(), contentCtrl.text.trim());
                _fetchDiscussions();
              }
            },
            child: const Text('Post'),
          ),
        ],
      ),
    );
  }

  void _openReplyDialog(BuildContext context, String postId) {
    final replyCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Answer or Solution'),
        content: Container(
          width: double.maxFinite,
          constraints: const BoxConstraints(maxWidth: 460),
          child: TextField(controller: replyCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Your answer / explanation')),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (replyCtrl.text.isNotEmpty) {
                Navigator.of(ctx).pop();
                await ApiService.addDiscussionReply(postId, replyCtrl.text.trim());
                _fetchDiscussions();
              }
            },
            child: const Text('Submit Answer'),
          ),
        ],
      ),
    );
  }
}
