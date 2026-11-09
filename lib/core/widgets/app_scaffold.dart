import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/app_colors.dart';
import '../services/auth_provider.dart';

class AppScaffold extends ConsumerStatefulWidget {
  final Widget body;
  final String title;

  const AppScaffold({super.key, required this.body, required this.title});

  @override
  ConsumerState<AppScaffold> createState() => _AppScaffoldState();
}

class _AppScaffoldState extends ConsumerState<AppScaffold> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, dynamic>> _navItems = [
    {'id': 'home', 'label': 'Dashboard', 'icon': Icons.dashboard_outlined},
    {'id': 'alumni_network', 'label': 'Alumni Network', 'icon': Icons.people_alt_outlined},
    {'id': 'mentorship', 'label': '1-on-1 Mentorship', 'icon': Icons.handshake_outlined},
    {'id': 'resume_prep', 'label': 'Resume & Interview', 'icon': Icons.description_outlined},
    {'id': 'internships_jobs', 'label': 'Jobs & Internships', 'icon': Icons.work_outline},
    {'id': 'webinars', 'label': 'Webinars & Sessions', 'icon': Icons.video_camera_front_outlined},
    {'id': 'workshops', 'label': 'Workshops & Bootcamps', 'icon': Icons.construction_outlined},
    {'id': 'scholarships', 'label': 'Scholarships', 'icon': Icons.school_outlined},
    {'id': 'roadmaps', 'label': 'Career Roadmaps', 'icon': Icons.route_outlined},
    {'id': 'exams', 'label': 'Govt & Comp Exams', 'icon': Icons.assignment_turned_in_outlined},
    {'id': 'discussions', 'label': 'Peer Learning', 'icon': Icons.forum_outlined},
    {'id': 'startups', 'label': 'Startup & Innovation', 'icon': Icons.rocket_launch_outlined},
    {'id': 'resources', 'label': 'Career Resource Library', 'icon': Icons.folder_shared_outlined},
    {'id': 'events', 'label': 'Events & Announcements', 'icon': Icons.campaign_outlined},
    {'id': 'achievements', 'label': 'Achievements', 'icon': Icons.emoji_events_outlined},
    {'id': 'support', 'label': 'Support Requests', 'icon': Icons.help_outline},
    {'id': 'profile', 'label': 'My Profile', 'icon': Icons.person_outline},
    {'id': 'settings', 'label': 'Settings', 'icon': Icons.settings_outlined},
  ];

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final isDesktop = MediaQuery.of(context).size.width >= 1024;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.background,
      drawer: isDesktop ? null : _buildSidebar(context, authState, isMobile: true),
      bottomNavigationBar: isDesktop ? null : _buildBottomNavBar(authState),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left Sidebar (Desktop)
          if (isDesktop)
            SizedBox(
              width: 275,
              height: MediaQuery.of(context).size.height,
              child: _buildSidebar(context, authState, isMobile: false),
            ),

          // Main Area
          Expanded(
            child: Column(
              children: [
                // Top Navigation Bar
                _buildTopNav(context, authState, isDesktop),

                // Content Area
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: isDesktop ? 28 : 16,
                      vertical: isDesktop ? 20 : 14,
                    ),
                    child: widget.body,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopNav(BuildContext context, AuthState authState, bool isDesktop) {
    return Container(
      height: 64,
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 24 : 8),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(bottom: BorderSide(color: AppColors.border, width: 1)),
      ),
      child: Row(
        children: [
          if (!isDesktop) ...[
            IconButton(
              icon: const Icon(Icons.menu, color: AppColors.primaryNavy, size: 22),
              onPressed: () => _scaffoldKey.currentState?.openDrawer(),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                widget.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryNavy,
                ),
              ),
            ),
          ] else ...[
            // Desktop Search Bar
            Expanded(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 420),
                height: 40,
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) {
                    ref.read(authProvider.notifier).setSearchQuery(val);
                  },
                  decoration: InputDecoration(
                    hintText: 'Search alumni, skills, jobs, webinars, resources...',
                    prefixIcon: const Icon(Icons.search, size: 18, color: AppColors.textSecondary),
                    filled: true,
                    fillColor: AppColors.background,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                  ),
                ),
              ),
            ),
            const Spacer(),

            // Desktop Role Switcher Pill
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.lightBlueCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.primaryBlue.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _roleChip('student', 'Student', authState.role),
                  _roleChip('alumni', 'Alumni', authState.role),
                  _roleChip('admin', 'Admin', authState.role),
                ],
              ),
            ),
          ],

          const SizedBox(width: 4),

          // Notification Bell
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined, color: AppColors.primaryNavy, size: 22),
                tooltip: 'Notifications',
                onPressed: () {
                  ref.read(authProvider.notifier).setModule('notifications');
                },
              ),
              if (authState.unreadNotifications > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(
                      color: Colors.redAccent,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(minWidth: 15, minHeight: 15),
                    child: Text(
                      '${authState.unreadNotifications}',
                      style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),

          // User Profile Dropdown
          PopupMenuButton<String>(
            color: AppColors.surfaceWhite,
            tooltip: 'User Account',
            onSelected: (val) {
              if (val == 'profile') {
                ref.read(authProvider.notifier).setModule('profile');
              } else if (val == 'settings') {
                ref.read(authProvider.notifier).setModule('settings');
              } else if (val == 'role_student') {
                ref.read(authProvider.notifier).switchRole('student');
              } else if (val == 'role_alumni') {
                ref.read(authProvider.notifier).switchRole('alumni');
              } else if (val == 'role_admin') {
                ref.read(authProvider.notifier).switchRole('admin');
              } else if (val == 'logout') {
                ref.read(authProvider.notifier).logout();
              }
            },
            itemBuilder: (ctx) => [
              PopupMenuItem(
                enabled: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      authState.user?['full_name'] ?? 'Rahul Kannan',
                      style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                    Text(
                      authState.user?['email'] ?? 'rahul.student@gceerode.ac.in',
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                    const Divider(),
                  ],
                ),
              ),
              if (!isDesktop) ...[
                PopupMenuItem(
                  value: 'role_student',
                  child: Row(
                    children: [
                      const Icon(Icons.school_outlined, size: 18, color: AppColors.primaryBlue),
                      const SizedBox(width: 8),
                      Text(
                        'Switch to Student',
                        style: TextStyle(
                          fontWeight: authState.role == 'student' ? FontWeight.bold : FontWeight.normal,
                          color: authState.role == 'student' ? AppColors.primaryBlue : AppColors.textPrimary,
                        ),
                      ),
                      if (authState.role == 'student') const Spacer(),
                      if (authState.role == 'student') const Icon(Icons.check, size: 16, color: AppColors.primaryBlue),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'role_alumni',
                  child: Row(
                    children: [
                      const Icon(Icons.people_outline, size: 18, color: AppColors.teal),
                      const SizedBox(width: 8),
                      Text(
                        'Switch to Alumni',
                        style: TextStyle(
                          fontWeight: authState.role == 'alumni' ? FontWeight.bold : FontWeight.normal,
                          color: authState.role == 'alumni' ? AppColors.teal : AppColors.textPrimary,
                        ),
                      ),
                      if (authState.role == 'alumni') const Spacer(),
                      if (authState.role == 'alumni') const Icon(Icons.check, size: 16, color: AppColors.teal),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'role_admin',
                  child: Row(
                    children: [
                      const Icon(Icons.admin_panel_settings_outlined, size: 18, color: Colors.purple),
                      const SizedBox(width: 8),
                      Text(
                        'Switch to Admin',
                        style: TextStyle(
                          fontWeight: authState.role == 'admin' ? FontWeight.bold : FontWeight.normal,
                          color: authState.role == 'admin' ? Colors.purple : AppColors.textPrimary,
                        ),
                      ),
                      if (authState.role == 'admin') const Spacer(),
                      if (authState.role == 'admin') const Icon(Icons.check, size: 16, color: Colors.purple),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
              ],
              const PopupMenuItem(
                value: 'profile',
                child: Row(
                  children: [
                    Icon(Icons.person_outline, size: 18),
                    SizedBox(width: 8),
                    Text('View Profile'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'settings',
                child: Row(
                  children: [
                    Icon(Icons.settings_outlined, size: 18),
                    SizedBox(width: 8),
                    Text('Settings'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, size: 18, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Logout', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
            child: Row(
              children: [
                CircleAvatar(
                  radius: 19,
                  backgroundColor: AppColors.primaryNavy,
                  backgroundImage: authState.user?['avatar_url'] != null && authState.user!['avatar_url'].isNotEmpty
                      ? NetworkImage(authState.user!['avatar_url'])
                      : null,
                  child: authState.user?['avatar_url'] == null || authState.user!['avatar_url'].isEmpty
                      ? const Icon(Icons.person, color: Colors.white, size: 20)
                      : null,
                ),
                if (isDesktop) ...[
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        authState.user?['full_name'] ?? 'Rahul Kannan',
                        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                      ),
                      Text(
                        authState.role.toUpperCase(),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: authState.role == 'admin'
                              ? Colors.purple
                              : (authState.role == 'alumni' ? AppColors.teal : AppColors.primaryBlue),
                        ),
                      ),
                    ],
                  ),
                  const Icon(Icons.keyboard_arrow_down, size: 18, color: AppColors.textSecondary),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _roleChip(String roleKey, String label, String currentRole) {
    final isSelected = currentRole == roleKey;
    return GestureDetector(
      onTap: () {
        ref.read(authProvider.notifier).switchRole(roleKey);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.normal,
            color: isSelected ? const Color(0xFF0B0F19) : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildSidebar(BuildContext context, AuthState authState, {required bool isMobile}) {
    // Dynamically filter items according to role
    final activeId = authState.activeModule;

    return Material(
      color: AppColors.white,
      child: Column(
        children: [
          // Header Logo & Institution
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border, width: 1)),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primaryNavy,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Center(
                    child: Icon(Icons.account_balance, color: Colors.white, size: 24),
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'GCE ERODE',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                          color: AppColors.primaryNavy,
                        ),
                      ),
                      Text(
                        'Bridge Club 2.0 Portal',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: AppColors.teal,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Mobile Role Switcher Pill in Drawer
          if (isMobile)
            Container(
              margin: const EdgeInsets.fromLTRB(14, 12, 14, 4),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Expanded(child: Center(child: _roleChip('student', 'Student', authState.role))),
                  Expanded(child: Center(child: _roleChip('alumni', 'Alumni', authState.role))),
                  Expanded(child: Center(child: _roleChip('admin', 'Admin', authState.role))),
                ],
              ),
            ),

          // Nav Items Scroll
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              itemCount: _navItems.length,
              separatorBuilder: (ctx, i) => const SizedBox(height: 2),
              itemBuilder: (context, index) {
                final item = _navItems[index];
                final isSelected = activeId == item['id'] ||
                    (item['id'] == 'home' && (activeId == 'alumni_dashboard' || activeId == 'admin_dashboard'));

                return Material(
                  color: isSelected ? AppColors.lightBlueCard : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  child: ListTile(
                    dense: true,
                    visualDensity: const VisualDensity(horizontal: 0, vertical: -2),
                    leading: Icon(
                      item['icon'] as IconData,
                      size: 20,
                      color: isSelected ? AppColors.primaryBlue : AppColors.textSecondary,
                    ),
                    title: Text(
                      item['label'] as String,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                        color: isSelected ? AppColors.primaryBlue : AppColors.textPrimary,
                      ),
                    ),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    onTap: () {
                      if (isMobile) Navigator.of(context).pop();
                      if (item['id'] == 'home') {
                        if (authState.role == 'admin') {
                          ref.read(authProvider.notifier).setModule('admin_dashboard');
                        } else if (authState.role == 'alumni') {
                          ref.read(authProvider.notifier).setModule('alumni_dashboard');
                        } else {
                          ref.read(authProvider.notifier).setModule('home');
                        }
                      } else {
                        ref.read(authProvider.notifier).setModule(item['id'] as String);
                      }
                    },
                  ),
                );
              },
            ),
          ),

          // Bottom Logout
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border, width: 1)),
            ),
            child: InkWell(
              onTap: () => ref.read(authProvider.notifier).logout(),
              child: const Row(
                children: [
                  Icon(Icons.logout, color: Colors.redAccent, size: 20),
                  SizedBox(width: 10),
                  Text(
                    'Logout Session',
                    style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w600, fontSize: 13.5),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavBar(AuthState authState) {
    final activeId = authState.activeModule;

    int currentIndex = 0;
    if (activeId == 'home' || activeId == 'student_dashboard' || activeId == 'alumni_dashboard' || activeId == 'admin_dashboard') {
      currentIndex = 0;
    } else if (activeId == 'alumni_network') {
      currentIndex = 1;
    } else if (activeId == 'mentorship') {
      currentIndex = 2;
    } else if (activeId == 'internships_jobs') {
      currentIndex = 3;
    } else {
      currentIndex = 4;
    }

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border, width: 1)),
        boxShadow: [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 8,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: BottomNavigationBar(
          currentIndex: currentIndex,
          type: BottomNavigationBarType.fixed,
          backgroundColor: AppColors.white,
          selectedItemColor: AppColors.primaryBlue,
          unselectedItemColor: AppColors.textSecondary,
          selectedFontSize: 11.5,
          unselectedFontSize: 11,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
          elevation: 0,
          onTap: (index) {
            switch (index) {
              case 0:
                if (authState.role == 'admin') {
                  ref.read(authProvider.notifier).setModule('admin_dashboard');
                } else if (authState.role == 'alumni') {
                  ref.read(authProvider.notifier).setModule('alumni_dashboard');
                } else {
                  ref.read(authProvider.notifier).setModule('home');
                }
                break;
              case 1:
                ref.read(authProvider.notifier).setModule('alumni_network');
                break;
              case 2:
                ref.read(authProvider.notifier).setModule('mentorship');
                break;
              case 3:
                ref.read(authProvider.notifier).setModule('internships_jobs');
                break;
              case 4:
                _scaffoldKey.currentState?.openDrawer();
                break;
            }
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined),
              activeIcon: Icon(Icons.dashboard),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.people_alt_outlined),
              activeIcon: Icon(Icons.people_alt),
              label: 'Alumni',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.handshake_outlined),
              activeIcon: Icon(Icons.handshake),
              label: 'Mentorship',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.work_outline),
              activeIcon: Icon(Icons.work),
              label: 'Jobs',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.menu),
              activeIcon: Icon(Icons.menu_open),
              label: 'More',
            ),
          ],
        ),
      ),
    );
  }
}
