import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../auth/login_screen.dart';
import '../notifications_screen.dart';
import '../organizer/organizer_dashboard.dart';
import '../admin/admin_dashboard.dart';
import '../achievements_screen.dart';
import '../settings_screen.dart';
import '../edit_profile_screen.dart';
import '../help_support_screen.dart';
import '../leaderboard_screen.dart';
import '../community_screen.dart';
import '../calendar_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _userData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final authService = context.read<AuthService>();
    final data = await authService.getUserData();
    if (mounted) {
      setState(() {
        _userData = data;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F13),
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(
                    color: Color(0xFF6C63FF)))
            : SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Profile Hero
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E1E2A),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: const Color(0xFF2E2E42)),
                      ),
                      child: Column(
                        children: [
                          GestureDetector(
                            key: const Key('profileEditButton'),
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => EditProfileScreen(
                                    userData: _userData ?? {},
                                  ),
                                ),
                              );
                              _loadUserData();
                            },
                            child: Stack(
                              children: [
                                Container(
                                  width: 72,
                                  height: 72,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF6C63FF),
                                    borderRadius:
                                        BorderRadius.circular(22),
                                    border: Border.all(
                                      color: const Color(0xFF6C63FF)
                                          .withValues(alpha: 0.4),
                                      width: 2,
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      _userData != null
                                          ? (_userData!['name']
                                                  as String)
                                              .substring(0, 2)
                                              .toUpperCase()
                                          : 'U',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 24,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: Container(
                                    width: 22,
                                    height: 22,
                                    decoration: BoxDecoration(
                                      color:
                                          const Color(0xFF43E8A0),
                                      borderRadius:
                                          BorderRadius.circular(6),
                                    ),
                                    child: const Icon(
                                        Icons.edit_rounded,
                                        color: Colors.white,
                                        size: 12),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _userData?['name'] ?? 'Student',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _userData?['department'] ??
                                'Department',
                            style: const TextStyle(
                                color: Color(0xFF9898B8),
                                fontSize: 13),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _userData?['email'] ?? '',
                            style: const TextStyle(
                                color: Color(0xFF5A5A78),
                                fontSize: 12),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.center,
                            children:
                                ['Tech', 'Sports', 'Music']
                                    .map((tag) => Container(
                                          margin:
                                              const EdgeInsets
                                                  .only(right: 6),
                                          padding: const EdgeInsets
                                              .symmetric(
                                            horizontal: 12,
                                            vertical: 5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(
                                                    0xFF6C63FF)
                                                .withValues(
                                                    alpha: 0.15),
                                            borderRadius:
                                                BorderRadius.circular(
                                                    20),
                                            border: Border.all(
                                              color: const Color(
                                                      0xFF6C63FF)
                                                  .withValues(
                                                      alpha: 0.3),
                                            ),
                                          ),
                                          child: Text(tag,
                                              style: const TextStyle(
                                                color:
                                                    Color(0xFF6C63FF),
                                                fontSize: 11,
                                                fontWeight:
                                                    FontWeight.w500,
                                              )),
                                        ))
                                    .toList(),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Stats
                    Row(
                      children: [
                        _buildStatCard('14', 'Events'),
                        const SizedBox(width: 10),
                        _buildStatCard('8', 'Clubs'),
                        const SizedBox(width: 10),
                        _buildStatCard('320', 'Points'),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // XP Progress
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E1E2A),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color: const Color(0xFF2E2E42)),
                      ),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          const Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Level 4 — Campus Explorer',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text('320 XP',
                                  style: TextStyle(
                                    color: Color(0xFF6C63FF),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  )),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius:
                                BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: 0.4,
                              backgroundColor:
                                  const Color(0xFF2A2A38),
                              valueColor:
                                  const AlwaysStoppedAnimation<Color>(
                                      Color(0xFF6C63FF)),
                              minHeight: 8,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                              '320 / 800 XP to Level 5',
                              style: TextStyle(
                                  color: Color(0xFF5A5A78),
                                  fontSize: 11)),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Menu Sections
                    _buildMenuSection([
                      {
                        'icon': Icons.emoji_events_rounded,
                        'label': 'Achievements',
                        'value': '4 badges',
                        'color': const Color(0xFFFFD166),
                        'onTap': () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    const AchievementsScreen())),
                      },
                      {
                        'icon': Icons.leaderboard_rounded,
                        'label': 'Leaderboard',
                        'value': '',
                        'color': const Color(0xFF43E8A0),
                        'onTap': () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    const LeaderboardScreen())),
                      },
                      {
                        'icon': Icons.calendar_month_rounded,
                        'label': 'Event Calendar',
                        'value': '',
                        'color': const Color(0xFF6C63FF),
                        'onTap': () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    const CalendarScreen())),
                      },
                      {
                        'icon': Icons.groups_rounded,
                        'label': 'Community',
                        'value': '',
                        'color': const Color(0xFF6C63FF),
                        'onTap': () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    const CommunityScreen())),
                      },
                    ]),

                    const SizedBox(height: 12),

                    _buildMenuSection([
                      {
                        'icon': Icons.notifications_outlined,
                        'label': 'Notifications',
                        'value': '',
                        'color': const Color(0xFF6C63FF),
                        'onTap': () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    const NotificationsScreen())),
                      },
                      if ((_userData?['role'] as String?) == 'organizer')
                        {
                          'icon': Icons.dashboard_rounded,
                          'label': 'Organizer Panel',
                          'value': '',
                          'color': const Color(0xFF43E8A0),
                          'onTap': () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      const OrganizerDashboard())),
                        },
                      if ((_userData?['role'] as String?) == 'admin')
                        {
                          'icon': Icons.admin_panel_settings_rounded,
                          'label': 'Admin Console',
                          'value': '',
                          'color': const Color(0xFFFF6B6B),
                          'onTap': () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      const AdminDashboard())),
                        },
                    ]),

                    const SizedBox(height: 12),

                    _buildMenuSection([
                      {
                        'icon': Icons.settings_outlined,
                        'label': 'Settings',
                        'value': '',
                        'color': const Color(0xFF9898B8),
                        'onTap': () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    const SettingsScreen())),
                      },
                      {
                        'icon': Icons.help_outline_rounded,
                        'label': 'Help & Support',
                        'value': '',
                        'color': const Color(0xFF9898B8),
                        'onTap': () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    const HelpSupportScreen())),
                      },
                    ]),

                    const SizedBox(height: 12),

                    // Logout
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        key: const Key('profileLogoutButton'),
                        onPressed: () async {
                          final navigator = Navigator.of(context);
                          await context
                              .read<AuthService>()
                              .logout();
                          if (!mounted) return;
                          navigator.pushReplacement(
                            MaterialPageRoute(
                                builder: (_) =>
                                    const LoginScreen()),
                          );
                        },
                        icon: const Icon(Icons.logout_rounded,
                            color: Color(0xFFFF6B6B)),
                        label: const Text('Logout',
                            style: TextStyle(
                              color: Color(0xFFFF6B6B),
                              fontWeight: FontWeight.w600,
                            )),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                              color: Color(0xFFFF6B6B)),
                          shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(14)),
                          padding: const EdgeInsets.symmetric(
                              vertical: 14),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildStatCard(String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E2A),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF2E2E42)),
        ),
        child: Column(
          children: [
            Text(value,
                style: const TextStyle(
                  color: Color(0xFF6C63FF),
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                )),
            const SizedBox(height: 4),
            Text(label,
                style: const TextStyle(
                    color: Color(0xFF9898B8), fontSize: 11)),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuSection(
      List<Map<String, dynamic>> items) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2E2E42)),
      ),
      child: Column(
        children: items.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          return Column(
            children: [
              GestureDetector(
                onTap: item['onTap'] as VoidCallback?,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: (item['color'] as Color)
                              .withValues(alpha: 0.15),
                          borderRadius:
                              BorderRadius.circular(10),
                        ),
                        child: Icon(
                          item['icon'] as IconData,
                          color: item['color'] as Color,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          item['label'] as String,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14),
                        ),
                      ),
                      if ((item['value'] as String)
                          .isNotEmpty)
                        Text(item['value'] as String,
                            style: const TextStyle(
                                color: Color(0xFF6C63FF),
                                fontSize: 12)),
                      const SizedBox(width: 8),
                      const Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: Color(0xFF5A5A78),
                          size: 14),
                    ],
                  ),
                ),
              ),
              if (index < items.length - 1)
                const Divider(
                    color: Color(0xFF2E2E42), height: 1),
            ],
          );
        }).toList(),
      ),
    );
  }
}