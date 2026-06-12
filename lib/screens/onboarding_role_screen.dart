import 'package:flutter/material.dart';
import 'auth/login_screen.dart';

class OnboardingRoleScreen extends StatefulWidget {
  const OnboardingRoleScreen({super.key});

  @override
  State<OnboardingRoleScreen> createState() =>
      _OnboardingRoleScreenState();
}

class _OnboardingRoleScreenState
    extends State<OnboardingRoleScreen> {
  String _selectedRole = '';

  final List<Map<String, dynamic>> _roles = [
    {
      'icon': Icons.school_rounded,
      'title': 'Student',
      'description':
          'Browse events, join clubs and track your campus activities',
      'color': Color(0xFF6C63FF),
    },
    {
      'icon': Icons.event_rounded,
      'title': 'Organizer',
      'description':
          'Create and manage events, track registrations and analytics',
      'color': Color(0xFF43E8A0),
    },
    {
      'icon': Icons.admin_panel_settings_rounded,
      'title': 'Admin',
      'description':
          'Manage users, approve events and control system settings',
      'color': Color(0xFFFF6B6B),
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F13),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              RichText(
                text: const TextSpan(
                  style: TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w700),
                  children: [
                    TextSpan(
                      text: 'Campus',
                      style: TextStyle(color: Color(0xFF6C63FF)),
                    ),
                    TextSpan(
                      text: 'Connect',
                      style: TextStyle(color: Color(0xFF43E8A0)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              const Text('I am a...',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                )),
              const SizedBox(height: 8),
              const Text(
                'Select your role to get the best experience',
                style: TextStyle(
                    color: Color(0xFF9898B8), fontSize: 14),
              ),
              const SizedBox(height: 32),

              // Role Cards
              ..._roles.map((role) {
                final isSelected =
                    _selectedRole == role['title'];
                return GestureDetector(
                  onTap: () => setState(
                      () => _selectedRole =
                          role['title'] as String),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? (role['color'] as Color)
                              .withValues(alpha: 0.1)
                          : const Color(0xFF1E1E2A),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isSelected
                            ? role['color'] as Color
                            : const Color(0xFF2E2E42),
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 56, height: 56,
                          decoration: BoxDecoration(
                            color: (role['color'] as Color)
                                .withValues(alpha: 0.15),
                            borderRadius:
                                BorderRadius.circular(16),
                          ),
                          child: Icon(
                            role['icon'] as IconData,
                            color: role['color'] as Color,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(role['title'] as String,
                                style: TextStyle(
                                  color: isSelected
                                      ? role['color'] as Color
                                      : Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                )),
                              const SizedBox(height: 4),
                              Text(
                                role['description'] as String,
                                style: const TextStyle(
                                    color: Color(0xFF9898B8),
                                    fontSize: 12,
                                    height: 1.4),
                              ),
                            ],
                          ),
                        ),
                        if (isSelected)
                          Icon(Icons.check_circle_rounded,
                            color: role['color'] as Color,
                            size: 22),
                      ],
                    ),
                  ),
                );
              }),

              const Spacer(),

              SizedBox(
                width: double.infinity, height: 54,
                child: ElevatedButton(
                  onPressed: _selectedRole.isEmpty
                      ? null
                      : () => Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    const LoginScreen()),
                          ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6C63FF),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor:
                        const Color(0xFF2E2E42),
                    shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(16)),
                  ),
                  child: const Text('Continue',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}