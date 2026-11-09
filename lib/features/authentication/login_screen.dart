import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/auth_provider.dart';
import '../../core/services/api_service.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _emailController = TextEditingController(text: 'rahul.student@gceerode.ac.in');
  final TextEditingController _passwordController = TextEditingController(text: 'student123');
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        setState(() {
          _errorMessage = null;
          if (_tabController.index == 0) {
            _emailController.text = 'rahul.student@gceerode.ac.in';
            _passwordController.text = 'student123';
          } else if (_tabController.index == 1) {
            _emailController.text = 'karthik.s@alumni.gceerode.ac.in';
            _passwordController.text = 'alumni123';
          } else {
            _emailController.text = 'admin@gceerode.ac.in';
            _passwordController.text = 'admin123';
          }
        });
      }
    });
  }

  String get _currentRole {
    if (_tabController.index == 0) return 'student';
    if (_tabController.index == 1) return 'alumni';
    return 'admin';
  }

  Future<void> _handleLogin() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await ref.read(authProvider.notifier).login(
            _emailController.text.trim(),
            _passwordController.text,
            _currentRole,
          );
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception:', '');
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 900;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 980),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                )
              ],
            ),
            child: Row(
              children: [
                // Left Brand Banner (on desktop)
                if (isDesktop)
                  Expanded(
                    flex: 5,
                    child: Container(
                      padding: const EdgeInsets.all(40),
                      decoration: const BoxDecoration(
                        color: AppColors.darkNavy,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(20),
                          bottomLeft: Radius.circular(20),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: const Text(
                              'BRIDGE CLUB 2.0',
                              style: TextStyle(
                                color: AppColors.cyanAccent,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'Government College\nof Engineering, Erode',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Connecting aspiring students with accomplished global alumni across Google, AWS, Microsoft, Nvidia, and top institutions.',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 14.5,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 36),
                          _featureBullet(Icons.handshake_outlined, '1-on-1 Mentorship & Career Guidance'),
                          _featureBullet(Icons.description_outlined, 'Resume Reviews & ATS Feedback'),
                          _featureBullet(Icons.work_outline, 'Exclusive Internships & Placements'),
                          _featureBullet(Icons.video_camera_front_outlined, 'Alumni Tech Webinars & Bootcamps'),
                        ],
                      ),
                    ),
                  ),

                // Right Login Box
                Expanded(
                  flex: 6,
                  child: Padding(
                    padding: EdgeInsets.all(isDesktop ? 40 : 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (!isDesktop) ...[
                          Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: AppColors.primaryNavy,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Center(
                                  child: Icon(Icons.account_balance, color: Colors.white, size: 22),
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'GCE ERODE',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.8,
                                      color: AppColors.primaryNavy,
                                    ),
                                  ),
                                  Text(
                                    'Bridge Club 2.0 Portal',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.teal,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                        ],
                        const Text(
                          'Welcome to Portal',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryNavy,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Select your role to access your dedicated dashboard.',
                          style: TextStyle(fontSize: 13.5, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 24),

                        // Tab Bar: Student | Alumni | Admin
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: TabBar(
                            controller: _tabController,
                            labelColor: const Color(0xFF0B0F19),
                            unselectedLabelColor: AppColors.textSecondary,
                            labelStyle: const TextStyle(fontWeight: FontWeight.bold),
                            indicatorSize: TabBarIndicatorSize.tab,
                            indicator: BoxDecoration(
                              color: AppColors.primaryBlue,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            tabs: const [
                              Tab(text: 'Student'),
                              Tab(text: 'Alumni'),
                              Tab(text: 'Admin'),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        if (_errorMessage != null)
                          Container(
                            padding: const EdgeInsets.all(12),
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              color: Colors.red.shade50,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.red.shade200),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.error_outline, color: Colors.redAccent, size: 20),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _errorMessage!,
                                    style: const TextStyle(color: Colors.red, fontSize: 13),
                                  ),
                                ),
                              ],
                            ),
                          ),

                        // Form Fields
                        Text(
                          _tabController.index == 0
                              ? 'College / Student Email'
                              : (_tabController.index == 1 ? 'Alumni Email' : 'Administrator Email'),
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _emailController,
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.email_outlined, size: 20),
                            hintText: _tabController.index == 0
                                ? 'name.student@gceerode.ac.in'
                                : (_tabController.index == 1 ? 'name@alumni.gceerode.ac.in' : 'admin@gceerode.ac.in'),
                          ),
                        ),
                        const SizedBox(height: 16),

                        const Text(
                          'Password',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _passwordController,
                          obscureText: true,
                          decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.lock_outline, size: 20),
                            hintText: 'Enter your password',
                          ),
                        ),

                        const SizedBox(height: 14),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Password reset instructions sent to registered college email.')),
                                );
                              },
                              child: const Text('Forgot password?', style: TextStyle(fontSize: 13, color: AppColors.primaryBlue)),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _handleLogin,
                            child: _isLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                  )
                                : Text('Sign In as ${_currentRole.toUpperCase()}'),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Registration option for Student and Alumni
                        if (_tabController.index != 2)
                          Center(
                            child: Wrap(
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  _tabController.index == 0
                                      ? "Don't have a student account? "
                                      : "Alumnus joining the portal? ",
                                  style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                                ),
                                GestureDetector(
                                  onTap: () => _openRegisterDialog(context, _tabController.index == 0),
                                  child: Text(
                                    _tabController.index == 0 ? 'Register Now' : 'Apply for Verification',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primaryBlue,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _featureBullet(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Icon(icon, color: AppColors.cyanAccent, size: 20),
          const SizedBox(width: 12),
          Text(
            text,
            style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  void _openRegisterDialog(BuildContext context, bool isStudent) {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    final regNoCtrl = TextEditingController();
    final companyCtrl = TextEditingController();
    final designationCtrl = TextEditingController();
    final yearCtrl = TextEditingController(text: isStudent ? '2027' : '2019');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isStudent ? 'Student Registration' : 'Alumni Registration & Verification'),
        content: Container(
          width: double.maxFinite,
          constraints: const BoxConstraints(maxWidth: 440),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Full Name')),
                const SizedBox(height: 12),
                TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Email Address')),
                const SizedBox(height: 12),
                TextField(controller: passCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'Password')),
                const SizedBox(height: 12),
                if (isStudent) ...[
                  TextField(controller: regNoCtrl, decoration: const InputDecoration(labelText: 'Register Number (Anna Univ)')),
                  const SizedBox(height: 12),
                  TextField(controller: yearCtrl, decoration: const InputDecoration(labelText: 'Graduation Year (e.g. 2027)')),
                ] else ...[
                  TextField(controller: companyCtrl, decoration: const InputDecoration(labelText: 'Current Organization / Company')),
                  const SizedBox(height: 12),
                  TextField(controller: designationCtrl, decoration: const InputDecoration(labelText: 'Designation / Job Role')),
                  const SizedBox(height: 12),
                  TextField(controller: yearCtrl, decoration: const InputDecoration(labelText: 'GCE Erode Batch / Graduation Year')),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              if (isStudent) {
                await ApiService.registerStudent({
                  'email': emailCtrl.text.trim(),
                  'password': passCtrl.text,
                  'full_name': nameCtrl.text.trim(),
                  'register_number': regNoCtrl.text.trim(),
                  'batch_year': '2023 - ${yearCtrl.text}',
                });
                ref.read(authProvider.notifier).switchRole('student');
              } else {
                await ApiService.registerAlumni({
                  'email': emailCtrl.text.trim(),
                  'password': passCtrl.text,
                  'full_name': nameCtrl.text.trim(),
                  'graduation_year': int.tryParse(yearCtrl.text) ?? 2018,
                  'current_company': companyCtrl.text.trim(),
                  'designation': designationCtrl.text.trim(),
                });
                ref.read(authProvider.notifier).switchRole('alumni');
              }
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(isStudent ? 'Student registration successful!' : 'Alumni registration submitted for verification!')),
                );
              }
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }
}
