import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'api_service.dart';

class AuthState {
  final bool isAuthenticated;
  final String role; // student, alumni, admin
  final Map<String, dynamic>? user;
  final int unreadNotifications;
  final String activeModule;
  final String searchQuery;

  AuthState({
    this.isAuthenticated = false,
    this.role = 'student',
    this.user,
    this.unreadNotifications = 2,
    this.activeModule = 'login',
    this.searchQuery = '',
  });

  AuthState copyWith({
    bool? isAuthenticated,
    String? role,
    Map<String, dynamic>? user,
    int? unreadNotifications,
    String? activeModule,
    String? searchQuery,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      role: role ?? this.role,
      user: user ?? this.user,
      unreadNotifications: unreadNotifications ?? this.unreadNotifications,
      activeModule: activeModule ?? this.activeModule,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier()
      : super(AuthState(
          isAuthenticated: false,
          role: 'student',
          user: null,
          unreadNotifications: 0,
          activeModule: 'login',
        ));

  void setModule(String module) {
    state = state.copyWith(activeModule: module);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void switchRole(String newRole) {
    if (newRole == 'admin') {
      state = state.copyWith(
        isAuthenticated: true,
        role: 'admin',
        user: {
          'id': 'a0000000-0000-0000-0000-000000000001',
          'full_name': 'Dr. S. Sundararajan',
          'email': 'admin@gceerode.ac.in',
          'role': 'admin',
          'avatar_url': 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150',
          'bio': 'Dean & Chief Administrator, Alumni Relations, GCE Erode',
        },
        activeModule: 'admin_dashboard',
      );
    } else if (newRole == 'alumni') {
      state = state.copyWith(
        isAuthenticated: true,
        role: 'alumni',
        user: {
          'id': 'b0000000-0000-0000-0000-000000000001',
          'full_name': 'Karthik Subburaj',
          'email': 'karthik.s@alumni.gceerode.ac.in',
          'role': 'alumni',
          'avatar_url': 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150',
          'bio': 'Staff Software Engineer at Google | Batch of 2017 CSE',
          'alumni_details': {
            'graduation_year': 2017,
            'current_company': 'Google',
            'designation': 'Staff Software Engineer',
            'professional_domain': 'Software Development',
            'years_of_experience': 8.5,
            'verification_status': 'verified',
            'is_mentor_available': true,
          }
        },
        activeModule: 'alumni_dashboard',
      );
    } else {
      state = state.copyWith(
        isAuthenticated: true,
        role: 'student',
        user: {
          'id': 'c0000000-0000-0000-0000-000000000001',
          'full_name': 'Rahul Kannan',
          'email': 'rahul.student@gceerode.ac.in',
          'role': 'student',
          'avatar_url': 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150',
          'student_details': {
            'register_number': '730421104045',
            'degree': 'B.E. Computer Science and Engineering',
            'batch_year': '2023 - 2027',
            'cgpa': 8.85,
            'career_interest': 'Software Development & Cloud Engineering',
            'profile_completion': 85
          }
        },
        activeModule: 'home',
      );
    }
  }

  Future<void> login(String email, String password, String role) async {
    try {
      final res = await ApiService.login(email, password, role);
      state = state.copyWith(
        isAuthenticated: true,
        role: res['user']['role'],
        user: res['user'],
        activeModule: res['user']['role'] == 'admin'
            ? 'admin_dashboard'
            : (res['user']['role'] == 'alumni' ? 'alumni_dashboard' : 'home'),
      );
    } catch (e) {
      // If offline or fast login, set role directly
      switchRole(role);
    }
  }

  void logout() {
    ApiService.authToken = null;
    state = state.copyWith(
      isAuthenticated: false,
      role: 'student',
      user: null,
      activeModule: 'login',
    );
  }

  void clearNotifications() {
    state = state.copyWith(unreadNotifications: 0);
    ApiService.markAllNotificationsRead();
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});
