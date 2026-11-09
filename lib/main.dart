import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'core/services/auth_provider.dart';
import 'core/widgets/app_scaffold.dart';

import 'features/authentication/login_screen.dart';
import 'features/student_dashboard/student_dashboard_screen.dart';
import 'features/alumni_dashboard/alumni_dashboard_screen.dart';
import 'features/admin_dashboard/admin_dashboard_screen.dart';
import 'features/alumni_matching/alumni_matching_screen.dart';
import 'features/mentorship/mentorship_screen.dart';
import 'features/resume_preparation/resume_screen.dart';
import 'features/jobs/jobs_screen.dart';
import 'features/webinars/webinars_screen.dart';
import 'features/workshops/workshops_screen.dart';
import 'features/scholarships/scholarships_screen.dart';
import 'features/career_roadmaps/roadmaps_screen.dart';
import 'features/government_exams/exams_screen.dart';
import 'features/discussions/discussions_screen.dart';
import 'features/startups/startups_screen.dart';
import 'features/resources/resources_screen.dart';
import 'features/events/events_screen.dart';
import 'features/achievements/achievements_screen.dart';
import 'features/support_requests/support_screen.dart';
import 'features/notifications/notifications_screen.dart';
import 'features/profile/profile_screen.dart';
import 'features/settings/settings_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const ProviderScope(
      child: BridgeClubApp(),
    ),
  );
}

class BridgeClubApp extends StatelessWidget {
  const BridgeClubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bridge Club 2.0 - GCE Erode',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark,
      home: const MainRouter(),
    );
  }
}

class MainRouter extends ConsumerWidget {
  const MainRouter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);

    if (!authState.isAuthenticated || authState.activeModule == 'login') {
      return const LoginScreen();
    }

    Widget contentScreen;
    String screenTitle;

    switch (authState.activeModule) {
      case 'home':
        if (authState.role == 'admin') {
          contentScreen = const AdminDashboardScreen();
          screenTitle = 'Admin Executive Dashboard';
        } else if (authState.role == 'alumni') {
          contentScreen = const AlumniDashboardScreen();
          screenTitle = 'Alumni Portal Dashboard';
        } else {
          contentScreen = const StudentDashboardScreen();
          screenTitle = 'Student Portal Dashboard';
        }
        break;

      case 'alumni_dashboard':
        contentScreen = const AlumniDashboardScreen();
        screenTitle = 'Alumni Portal Dashboard';
        break;

      case 'admin_dashboard':
        contentScreen = const AdminDashboardScreen();
        screenTitle = 'Admin Executive Dashboard';
        break;

      case 'alumni_network':
        contentScreen = const AlumniMatchingScreen();
        screenTitle = 'Alumni Directory & Network';
        break;

      case 'mentorship':
        contentScreen = const MentorshipScreen();
        screenTitle = '1-on-1 Mentorship Programs';
        break;

      case 'resume_prep':
        contentScreen = const ResumePreparationScreen();
        screenTitle = 'Resume & Mock Interview Prep';
        break;

      case 'internships_jobs':
        contentScreen = const JobsScreen();
        screenTitle = 'Jobs & Internships Board';
        break;

      case 'webinars':
        contentScreen = const WebinarsScreen();
        screenTitle = 'Webinars & Knowledge Sharing';
        break;

      case 'workshops':
        contentScreen = const WorkshopsScreen();
        screenTitle = 'Skill Bootcamps & Workshops';
        break;

      case 'scholarships':
        contentScreen = const ScholarshipsScreen();
        screenTitle = 'Scholarships & Sponsorships';
        break;

      case 'roadmaps':
        contentScreen = const CareerRoadmapsScreen();
        screenTitle = 'Career Pathways & Roadmaps';
        break;

      case 'exams':
        contentScreen = const GovernmentExamsScreen();
        screenTitle = 'Govt & Competitive Exams Guidance';
        break;

      case 'discussions':
        contentScreen = const DiscussionsScreen();
        screenTitle = 'Peer Learning & Discussions';
        break;

      case 'startups':
        contentScreen = const StartupsScreen();
        screenTitle = 'Startup & Innovation Cell';
        break;

      case 'resources':
        contentScreen = const ResourcesScreen();
        screenTitle = 'Career Resource Library';
        break;

      case 'events':
        contentScreen = const EventsScreen();
        screenTitle = 'Campus Events & Announcements';
        break;

      case 'achievements':
        contentScreen = const AchievementsScreen();
        screenTitle = 'Hall of Fame & Achievements';
        break;

      case 'support':
        contentScreen = const SupportScreen();
        screenTitle = 'Support & Helpdesk';
        break;

      case 'notifications':
        contentScreen = const NotificationsScreen();
        screenTitle = 'Notifications Center';
        break;

      case 'profile':
        contentScreen = const ProfileScreen();
        screenTitle = 'My Profile';
        break;

      case 'settings':
        contentScreen = const SettingsScreen();
        screenTitle = 'Account & System Settings';
        break;

      default:
        contentScreen = const StudentDashboardScreen();
        screenTitle = 'Student Portal Dashboard';
        break;
    }

    return AppScaffold(
      title: screenTitle,
      body: contentScreen,
    );
  }
}
