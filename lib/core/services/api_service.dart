import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiService {
  // Use 127.0.0.1 for Web and Desktop, and 10.0.2.2 for Android emulator
  static String get baseUrl {
    if (kIsWeb) return 'http://127.0.0.1:8000/api';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api';
    }
    return 'http://127.0.0.1:8000/api';
  }

  static String? authToken;

  static Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (authToken != null) 'Authorization': 'Bearer $authToken',
      };

  // Auth Endpoints
  static Future<Map<String, dynamic>> login(String email, String password, String role) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password, 'role': role}),
    );
    if (response.statusCode >= 200 && response.statusCode < 300) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      authToken = data['access_token'];
      return data;
    }
    final error = jsonDecode(response.body);
    throw Exception(error['detail'] ?? 'Login failed');
  }

  static Future<Map<String, dynamic>> registerStudent(Map<String, dynamic> payload) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register/student'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );
    if (response.statusCode >= 200 && response.statusCode < 300) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      authToken = data['access_token'];
      return data;
    }
    final error = jsonDecode(response.body);
    throw Exception(error['detail'] ?? 'Registration failed');
  }

  static Future<Map<String, dynamic>> registerAlumni(Map<String, dynamic> payload) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register/alumni'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );
    if (response.statusCode >= 200 && response.statusCode < 300) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      authToken = data['access_token'];
      return data;
    }
    final error = jsonDecode(response.body);
    throw Exception(error['detail'] ?? 'Registration failed');
  }

  // Alumni Matching (Feature 1)
  static Future<List<dynamic>> getAlumni({String? search, String? domain, String? company, String? skill}) async {
    final queryParams = <String, String>{};
    if (search != null && search.isNotEmpty) queryParams['search'] = search;
    if (domain != null && domain.isNotEmpty && domain != 'All') queryParams['domain'] = domain;
    if (company != null && company.isNotEmpty) queryParams['company'] = company;
    if (skill != null && skill.isNotEmpty) queryParams['skill'] = skill;

    final uri = Uri.parse('$baseUrl/alumni/').replace(queryParameters: queryParams);
    final response = await http.get(uri, headers: _headers);
    if (response.statusCode == 200) return jsonDecode(response.body);
    return [];
  }

  static Future<List<dynamic>> getRecommendations() async {
    final response = await http.get(Uri.parse('$baseUrl/alumni/recommendations'), headers: _headers);
    if (response.statusCode == 200) return jsonDecode(response.body);
    return [];
  }

  // Webinars (Feature 2)
  static Future<List<dynamic>> getWebinars({String? status}) async {
    final uri = Uri.parse('$baseUrl/webinars/').replace(
      queryParameters: status != null ? {'status': status} : null,
    );
    final response = await http.get(uri, headers: _headers);
    if (response.statusCode == 200) return jsonDecode(response.body);
    return [];
  }

  static Future<Map<String, dynamic>> registerWebinar(String webinarId) async {
    final response = await http.post(Uri.parse('$baseUrl/webinars/$webinarId/register'), headers: _headers);
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> createWebinar(Map<String, dynamic> payload) async {
    final response = await http.post(
      Uri.parse('$baseUrl/webinars/'),
      headers: _headers,
      body: jsonEncode(payload),
    );
    return jsonDecode(response.body);
  }

  // Jobs & Internships (Feature 3)
  static Future<List<dynamic>> getJobs({String? jobType, String? search}) async {
    final qp = <String, String>{};
    if (jobType != null && jobType.isNotEmpty && jobType != 'all') qp['job_type'] = jobType;
    if (search != null && search.isNotEmpty) qp['search'] = search;

    final uri = Uri.parse('$baseUrl/jobs/').replace(queryParameters: qp.isNotEmpty ? qp : null);
    final response = await http.get(uri, headers: _headers);
    if (response.statusCode == 200) return jsonDecode(response.body);
    return [];
  }

  static Future<Map<String, dynamic>> applyToJob(String jobId, String resumeUrl, String coverNote) async {
    final response = await http.post(
      Uri.parse('$baseUrl/jobs/apply'),
      headers: _headers,
      body: jsonEncode({'job_id': jobId, 'resume_url': resumeUrl, 'cover_note': coverNote}),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> createJob(Map<String, dynamic> payload) async {
    final response = await http.post(
      Uri.parse('$baseUrl/jobs/'),
      headers: _headers,
      body: jsonEncode(payload),
    );
    return jsonDecode(response.body);
  }

  // Workshops (Feature 4)
  static Future<List<dynamic>> getWorkshops({String? status}) async {
    final response = await http.get(Uri.parse('$baseUrl/workshops/'), headers: _headers);
    if (response.statusCode == 200) return jsonDecode(response.body);
    return [];
  }

  static Future<Map<String, dynamic>> registerWorkshop(String workshopId) async {
    final response = await http.post(Uri.parse('$baseUrl/workshops/$workshopId/register'), headers: _headers);
    return jsonDecode(response.body);
  }

  // Scholarships (Feature 5)
  static Future<List<dynamic>> getScholarships({String? category, String? search}) async {
    final qp = <String, String>{};
    if (category != null && category.isNotEmpty && category != 'All') qp['category'] = category;
    if (search != null && search.isNotEmpty) qp['search'] = search;

    final uri = Uri.parse('$baseUrl/scholarships/').replace(queryParameters: qp.isNotEmpty ? qp : null);
    final response = await http.get(uri, headers: _headers);
    if (response.statusCode == 200) return jsonDecode(response.body);
    return [];
  }

  static Future<Map<String, dynamic>> toggleSaveScholarship(String scholarshipId) async {
    final response = await http.post(Uri.parse('$baseUrl/scholarships/$scholarshipId/toggle-save'), headers: _headers);
    return jsonDecode(response.body);
  }

  // Roadmaps (Feature 6)
  static Future<List<dynamic>> getRoadmaps() async {
    final response = await http.get(Uri.parse('$baseUrl/roadmaps/'), headers: _headers);
    if (response.statusCode == 200) return jsonDecode(response.body);
    return [];
  }

  static Future<Map<String, dynamic>> toggleMilestone(String milestoneId) async {
    final response = await http.post(Uri.parse('$baseUrl/roadmaps/milestones/$milestoneId/toggle'), headers: _headers);
    return jsonDecode(response.body);
  }

  // Mentorship (Feature 7)
  static Future<List<dynamic>> getMentorshipRequests() async {
    final response = await http.get(Uri.parse('$baseUrl/mentorship/requests'), headers: _headers);
    if (response.statusCode == 200) return jsonDecode(response.body);
    return [];
  }

  static Future<Map<String, dynamic>> createMentorshipRequest(String alumniId, String goals, String message) async {
    final response = await http.post(
      Uri.parse('$baseUrl/mentorship/requests'),
      headers: _headers,
      body: jsonEncode({'alumni_id': alumniId, 'goals': goals, 'message': message}),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> updateMentorshipStatus(
      String requestId, String status, String meetingDetails, String notes) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/mentorship/requests/$requestId/status'),
      headers: _headers,
      body: jsonEncode({'status': status, 'meeting_details': meetingDetails, 'alumni_notes': notes}),
    );
    return jsonDecode(response.body);
  }

  // Resume Review (Feature 8)
  static Future<List<dynamic>> getResumeRequests() async {
    final response = await http.get(Uri.parse('$baseUrl/resume/requests'), headers: _headers);
    if (response.statusCode == 200) return jsonDecode(response.body);
    return [];
  }

  static Future<Map<String, dynamic>> submitResumeReview(
      String alumniId, String targetRole, String requestNotes, String resumeUrl, String fileName) async {
    final response = await http.post(
      Uri.parse('$baseUrl/resume/requests'),
      headers: _headers,
      body: jsonEncode({
        'alumni_id': alumniId,
        'target_role': targetRole,
        'request_notes': requestNotes,
        'resume_file_url': resumeUrl,
        'file_name': fileName,
      }),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> submitResumeFeedback(
      String requestId, String suggestions, String recommendations, String interviewTips, int rating) async {
    final response = await http.post(
      Uri.parse('$baseUrl/resume/requests/$requestId/feedback'),
      headers: _headers,
      body: jsonEncode({
        'suggestions': suggestions,
        'recommendations': recommendations,
        'interview_tips': interviewTips,
        'rating': rating,
        'status': 'feedback_provided',
      }),
    );
    return jsonDecode(response.body);
  }

  // Exams (Feature 9)
  static Future<List<dynamic>> getExamResources({String? examType, String? category}) async {
    final qp = <String, String>{};
    if (examType != null && examType != 'ALL') qp['exam_type'] = examType;
    if (category != null && category != 'ALL') qp['category'] = category;

    final uri = Uri.parse('$baseUrl/exams/').replace(queryParameters: qp.isNotEmpty ? qp : null);
    final response = await http.get(uri, headers: _headers);
    if (response.statusCode == 200) return jsonDecode(response.body);
    return [];
  }

  // Discussions (Feature 10)
  static Future<List<dynamic>> getDiscussionGroups() async {
    final response = await http.get(Uri.parse('$baseUrl/discussions/groups'), headers: _headers);
    if (response.statusCode == 200) return jsonDecode(response.body);
    return [];
  }

  static Future<List<dynamic>> getDiscussionPosts({String? groupId}) async {
    final uri = Uri.parse('$baseUrl/discussions/posts').replace(
      queryParameters: groupId != null ? {'group_id': groupId} : null,
    );
    final response = await http.get(uri, headers: _headers);
    if (response.statusCode == 200) return jsonDecode(response.body);
    return [];
  }

  static Future<Map<String, dynamic>> createDiscussionPost(String groupId, String title, String content) async {
    final response = await http.post(
      Uri.parse('$baseUrl/discussions/posts'),
      headers: _headers,
      body: jsonEncode({'group_id': groupId, 'title': title, 'content': content}),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> addDiscussionReply(String postId, String content) async {
    final response = await http.post(
      Uri.parse('$baseUrl/discussions/replies'),
      headers: _headers,
      body: jsonEncode({'post_id': postId, 'content': content}),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> likePost(String postId) async {
    final response = await http.post(Uri.parse('$baseUrl/discussions/posts/$postId/like'), headers: _headers);
    return jsonDecode(response.body);
  }

  // Startups (Feature 11)
  static Future<List<dynamic>> getStartupIdeas() async {
    final response = await http.get(Uri.parse('$baseUrl/startups/'), headers: _headers);
    if (response.statusCode == 200) return jsonDecode(response.body);
    return [];
  }

  static Future<Map<String, dynamic>> submitStartupIdea(Map<String, dynamic> payload) async {
    final response = await http.post(
      Uri.parse('$baseUrl/startups/'),
      headers: _headers,
      body: jsonEncode(payload),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> upvoteStartup(String ideaId) async {
    final response = await http.post(Uri.parse('$baseUrl/startups/$ideaId/upvote'), headers: _headers);
    return jsonDecode(response.body);
  }

  // Career Resources (Feature 12)
  static Future<List<dynamic>> getResources({String? category, String? search}) async {
    final qp = <String, String>{};
    if (category != null && category.isNotEmpty && category != 'All') qp['category'] = category;
    if (search != null && search.isNotEmpty) qp['search'] = search;

    final uri = Uri.parse('$baseUrl/resources/').replace(queryParameters: qp.isNotEmpty ? qp : null);
    final response = await http.get(uri, headers: _headers);
    if (response.statusCode == 200) return jsonDecode(response.body);
    return [];
  }

  // Events
  static Future<List<dynamic>> getEvents() async {
    final response = await http.get(Uri.parse('$baseUrl/events/'), headers: _headers);
    if (response.statusCode == 200) return jsonDecode(response.body);
    return [];
  }

  static Future<Map<String, dynamic>> registerEvent(String eventId) async {
    final response = await http.post(Uri.parse('$baseUrl/events/$eventId/register'), headers: _headers);
    return jsonDecode(response.body);
  }

  // Achievements
  static Future<List<dynamic>> getAchievements() async {
    final response = await http.get(Uri.parse('$baseUrl/achievements/'), headers: _headers);
    if (response.statusCode == 200) return jsonDecode(response.body);
    return [];
  }

  static Future<Map<String, dynamic>> addAchievement(String title, String description, String category) async {
    final response = await http.post(
      Uri.parse('$baseUrl/achievements/'),
      headers: _headers,
      body: jsonEncode({'title': title, 'description': description, 'category': category}),
    );
    return jsonDecode(response.body);
  }

  // Support Requests
  static Future<List<dynamic>> getSupportRequests() async {
    final response = await http.get(Uri.parse('$baseUrl/support/'), headers: _headers);
    if (response.statusCode == 200) return jsonDecode(response.body);
    return [];
  }

  static Future<Map<String, dynamic>> submitSupportRequest(String category, String subject, String description) async {
    final response = await http.post(
      Uri.parse('$baseUrl/support/'),
      headers: _headers,
      body: jsonEncode({'category': category, 'subject': subject, 'description': description}),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> resolveSupportTicket(String ticketId, String adminResponse) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/support/$ticketId/resolve'),
      headers: _headers,
      body: jsonEncode({'status': 'resolved', 'admin_response': adminResponse}),
    );
    return jsonDecode(response.body);
  }

  // Notifications
  static Future<Map<String, dynamic>> getNotifications() async {
    final response = await http.get(Uri.parse('$baseUrl/notifications/'), headers: _headers);
    if (response.statusCode == 200) return jsonDecode(response.body);
    return {'notifications': [], 'unread_count': 0};
  }

  static Future<void> markAllNotificationsRead() async {
    await http.post(Uri.parse('$baseUrl/notifications/read-all'), headers: _headers);
  }

  // Admin APIs
  static Future<Map<String, dynamic>> getAdminStats() async {
    final response = await http.get(Uri.parse('$baseUrl/admin/stats'), headers: _headers);
    if (response.statusCode == 200) return jsonDecode(response.body);
    return {};
  }

  static Future<List<dynamic>> getPendingVerifications() async {
    final response = await http.get(Uri.parse('$baseUrl/admin/pending-verifications'), headers: _headers);
    if (response.statusCode == 200) return jsonDecode(response.body);
    return [];
  }

  static Future<Map<String, dynamic>> verifyAlumni(String profileId, String action) async {
    final response = await http.post(
      Uri.parse('$baseUrl/admin/verify-alumni/$profileId?action=$action'),
      headers: _headers,
    );
    return jsonDecode(response.body);
  }
}
