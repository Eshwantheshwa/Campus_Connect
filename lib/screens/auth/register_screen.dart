import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/credential_storage.dart';
import 'google_profile_screen.dart';
import 'login_screen.dart';
import '../home/home_screen.dart';
import '../organizer/organizer_dashboard.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _studentIdController = TextEditingController();
  final _storage = CredentialStorage();
  String _selectedDepartment = 'Computer Science';
  String _selectedRole = 'student';
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _rememberMe = false;
  String? _errorMessage;

  final List<String> _departments = [
    'Computer Science',
    'Electronics',
    'Mechanical',
    'Civil',
    'Information Technology',
    'Business Administration',
    'Arts & Science',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _studentIdController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (_nameController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _passwordController.text.isEmpty ||
        _studentIdController.text.isEmpty) {
      setState(() => _errorMessage = 'Please fill all fields');
      return;
    }
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    final authService = context.read<AuthService>();
    final error = await authService.register(
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
      name: _nameController.text.trim(),
      studentId: _studentIdController.text.trim(),
      department: _selectedDepartment,
      role: _selectedRole,
    );
    if (!mounted) return;
    if (error != null) {
      setState(() {
        if (error == 'EMAIL_ALREADY_EXISTS' ||
            error.contains('email-already-in-use') ||
            error.contains('already exists')) {
          _errorMessage =
              'This email is already registered. Please use a different email or sign in.';
        } else {
          _errorMessage = error;
        }
        _isLoading = false;
      });
      return;
    }

    if (_rememberMe) {
      await _storage.saveCredentials(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
        rememberMe: true,
      );
    }

    if (!mounted) return;

    if (_selectedRole == 'organizer') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
            builder: (_) => const OrganizerDashboard()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    }
  }

  Future<void> _registerWithGoogle() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    final authService = context.read<AuthService>();
    final result = await authService.signInWithGoogle();
    if (!mounted) return;

    if (result.containsKey('error')) {
      final msg = result['error'] as String;
      if (msg != 'Sign-in popup was closed.') {
        setState(() => _errorMessage = msg);
      }
      setState(() => _isLoading = false);
      return;
    }

    final isNewUser = result['isNewUser'] as bool;
    final user = authService.currentUser;

    if (isNewUser) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => GoogleProfileScreen(
            prefillName: user?.displayName ?? '',
            prefillEmail: user?.email ?? '',
          ),
        ),
      );
      return;
    }

    // Existing Google user — go straight home
    final userData = await authService.getUserData();
    if (!mounted) return;
    final role = userData?['role'] as String?;
    if (role == 'organizer') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const OrganizerDashboard()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    }
  }

  Widget _buildInput({
    Key? fieldKey,
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool isPassword = false,
    TextInputType keyboardType = TextInputType.text,
    List<String>? autofillHints,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF9898B8),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          key: fieldKey,
          controller: controller,
          obscureText: isPassword ? _obscurePassword : false,
          keyboardType: keyboardType,
          autofillHints: autofillHints,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle:
                const TextStyle(color: Color(0xFF5A5A78)),
            filled: true,
            fillColor: const Color(0xFF1E1E2A),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: Color(0xFF2E2E42)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: Color(0xFF2E2E42)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: Color(0xFF6C63FF)),
            ),
            prefixIcon:
                Icon(icon, color: const Color(0xFF5A5A78)),
            suffixIcon: isPassword
                ? IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: const Color(0xFF5A5A78),
                    ),
                    onPressed: () => setState(() =>
                        _obscurePassword = !_obscurePassword),
                  )
                : null,
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F13),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded,
              color: Color(0xFF9898B8)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: AutofillGroup(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Create Account',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Join your campus community',
                  style: TextStyle(
                    fontSize: 15,
                    color: Color(0xFF9898B8),
                  ),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const LoginScreen()),
                    ),
                    child: const Text(
                      'Already have an account? Sign in',
                      style: TextStyle(
                        color: Color(0xFF6C63FF),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Error Message
                if (_errorMessage != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF6B6B)
                          .withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFFFF6B6B)
                            .withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.error_outline,
                            color: Color(0xFFFF6B6B), size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                _errorMessage!,
                                style: const TextStyle(
                                  color: Color(0xFFFF6B6B),
                                  fontSize: 13,
                                ),
                              ),
                              if (_errorMessage!.contains(
                                  'already registered')) ...[
                                const SizedBox(height: 8),
                                GestureDetector(
                                  onTap: () =>
                                      Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const LoginScreen(),
                                    ),
                                  ),
                                  child: const Text(
                                    'Click here to Sign In →',
                                    style: TextStyle(
                                      color: Color(0xFF6C63FF),
                                      fontSize: 13,
                                      fontWeight:
                                          FontWeight.w600,
                                      decoration: TextDecoration
                                          .underline,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Role Selection
                const Text(
                  'I am a',
                  style: TextStyle(
                    color: Color(0xFF9898B8),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    // Student
                    Expanded(
                      child: GestureDetector(
                        key: const Key('registerRoleStudentButton'),
                        onTap: () => setState(
                            () => _selectedRole = 'student'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              vertical: 14),
                          decoration: BoxDecoration(
                            color: _selectedRole == 'student'
                                ? const Color(0xFF6C63FF).withOpacity(0.2)
                                : const Color(0xFF1E1E2A),
                            borderRadius:
                                BorderRadius.circular(12),
                            border: Border.all(
                              color: _selectedRole == 'student'
                                  ? const Color(0xFF6C63FF)
                                  : const Color(0xFF2E2E42),
                              width: 1.5,
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.school_rounded,
                                color:
                                    _selectedRole == 'student'
                                        ? const Color(0xFF6C63FF)
                                        : const Color(0xFF9898B8),
                                size: 28,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Student',
                                style: TextStyle(
                                  color: _selectedRole ==
                                          'student'
                                      ? const Color(0xFF6C63FF)
                                      : const Color(0xFF9898B8),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Organizer
                    Expanded(
                      child: GestureDetector(
                        key: const Key('registerRoleOrganizerButton'),
                        onTap: () => setState(
                            () => _selectedRole = 'organizer'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              vertical: 14),
                          decoration: BoxDecoration(
                            color: _selectedRole == 'organizer'
                                ? const Color(0xFF6C63FF).withOpacity(0.2)
                                : const Color(0xFF1E1E2A),
                            borderRadius:
                                BorderRadius.circular(12),
                            border: Border.all(
                              color:
                                  _selectedRole == 'organizer'
                                      ? const Color(0xFF6C63FF)
                                      : const Color(0xFF2E2E42),
                              width: 1.5,
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.manage_accounts_rounded,
                                color: _selectedRole ==
                                        'organizer'
                                    ? const Color(0xFF6C63FF)
                                    : const Color(0xFF9898B8),
                                size: 28,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Organizer',
                                style: TextStyle(
                                  color: _selectedRole ==
                                          'organizer'
                                      ? const Color(0xFF6C63FF)
                                      : const Color(0xFF9898B8),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                _buildInput(
                  fieldKey: const Key('registerNameField'),
                  controller: _nameController,
                  label: 'Full Name',
                  hint: 'Enter your full name',
                  icon: Icons.person_outline_rounded,
                  autofillHints: const [AutofillHints.name],
                ),
                _buildInput(
                  fieldKey: const Key('registerStudentIdField'),
                  controller: _studentIdController,
                  label: _selectedRole == 'student'
                      ? 'Student ID'
                      : 'Staff ID',
                  hint: _selectedRole == 'student'
                      ? 'Enter your student ID'
                      : 'Enter your staff ID',
                  icon: Icons.badge_outlined,
                ),
                _buildInput(
                  fieldKey: const Key('registerEmailField'),
                  controller: _emailController,
                  label: 'Email Address',
                  hint: 'Enter your email',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                ),
                _buildInput(
                  fieldKey: const Key('registerPasswordField'),
                  controller: _passwordController,
                  label: 'Password',
                  hint: '••••••••',
                  icon: Icons.lock_outlined,
                  isPassword: true,
                  autofillHints: const [
                    AutofillHints.newPassword
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Checkbox(
                      value: _rememberMe,
                      activeColor: const Color(0xFF6C63FF),
                      onChanged: (value) {
                        setState(() {
                          _rememberMe = value ?? false;
                        });
                      },
                    ),
                    const Text(
                      'Remember me',
                      style:
                          TextStyle(color: Color(0xFF9898B8)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Department Dropdown
                const Text(
                  'Department',
                  style: TextStyle(
                    color: Color(0xFF9898B8),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E2A),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: const Color(0xFF2E2E42)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedDepartment,
                      dropdownColor: const Color(0xFF1E1E2A),
                      style: const TextStyle(
                          color: Colors.white),
                      isExpanded: true,
                      items: _departments.map((dept) {
                        return DropdownMenuItem(
                          value: dept,
                          child: Text(dept),
                        );
                      }).toList(),
                      onChanged: (val) => setState(
                          () => _selectedDepartment = val!),
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // Register Button
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    key: const Key('registerSubmitButton'),
                    onPressed: _isLoading ? null : _register,
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          const Color(0xFF6C63FF),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(16),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Create Account',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: TextButton(
                    onPressed: () =>
                        Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const LoginScreen(),
                      ),
                    ),
                    child: const Text(
                      'Already have an account? Sign in',
                      style: TextStyle(
                        color: Color(0xFF6C63FF),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    'By continuing you agree to our Terms & Privacy Policy',
                    style: TextStyle(
                      fontSize: 12,
                      color: const Color(0xFF5A5A78),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 24),

                // ── OR divider ─────────────────────────────────────────
                Row(
                  children: [
                    const Expanded(child: Divider(color: Color(0xFF2E2E42), thickness: 1)),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        'OR',
                        style: TextStyle(
                          color: Color(0xFF5A5A78),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                    const Expanded(child: Divider(color: Color(0xFF2E2E42), thickness: 1)),
                  ],
                ),

                const SizedBox(height: 16),

                // ── Google Sign-In button ──────────────────────────────
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton(
                    key: const Key('registerGoogleButton'),
                    onPressed: _isLoading ? null : _registerWithGoogle,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Color(0xFF2E2E42)),
                      backgroundColor: const Color(0xFF1E1E2A),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 22,
                          height: 22,
                          child: CustomPaint(painter: _GoogleLogoPainter()),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'Continue with Google',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Draws the Google 'G' logo using its official four-colour arc segments.
class _GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width / 2;
    final paint = Paint()..style = PaintingStyle.stroke..strokeWidth = r * 0.38;
    final rect = Rect.fromCircle(center: Offset(cx, cy), radius: r * 0.72);

    paint.color = const Color(0xFFEA4335);
    canvas.drawArc(rect, -0.52, 1.57, false, paint);

    paint.color = const Color(0xFFFBBC05);
    canvas.drawArc(rect, 1.05, 1.05, false, paint);

    paint.color = const Color(0xFF34A853);
    canvas.drawArc(rect, 2.10, 1.05, false, paint);

    paint.color = const Color(0xFF4285F4);
    canvas.drawArc(rect, 3.14, 1.10, false, paint);

    final barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..strokeWidth = r * 0.38
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(cx, cy), Offset(cx + r * 0.72, cy), barPaint);
  }

  @override
  bool shouldRepaint(_GoogleLogoPainter oldDelegate) => false;
}