import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../auth/login_screen.dart';
import '../events/events_screen.dart';
import '../events/my_events_screen.dart';
import '../profile/profile_screen.dart';
import '../events/event_detail_screen.dart';
import '../notifications_screen.dart';
import '../search_results_screen.dart';
import '../organizer/organizer_dashboard.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  String? _userRole;

  @override
  void initState() {
    super.initState();
    _loadUserRole();
  }

  Future<void> _loadUserRole() async {
    final authService = context.read<AuthService>();
    final role = await authService.getUserRole();
    if (mounted) {
      setState(() {
        _userRole = role;
      });
    }
  }

  final List<Widget> _screens = [
    const HomeFeedScreen(),
    const EventsScreen(),
    const MyEventsScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 900;

        if (isDesktop) {
          return Scaffold(
            backgroundColor: const Color(0xFF0F0F13),
            body: Row(
              children: [
                // Desktop / Windows Sidebar
                Container(
                  width: 220,
                  decoration: const BoxDecoration(
                    color: Color(0xFF14141E),
                    border: Border(
                      right: BorderSide(color: Color(0xFF2E2E42)),
                    ),
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 24),
                      // Logo
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF6C63FF).withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.school_rounded, color: Color(0xFF6C63FF), size: 22),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: RichText(
                                  text: const TextSpan(
                                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                                    children: [
                                      TextSpan(text: 'Campus', style: TextStyle(color: Color(0xFF6C63FF))),
                                      TextSpan(text: 'Connect', style: TextStyle(color: Color(0xFF43E8A0))),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),
                      // Nav items
                      _buildSidebarItem(0, Icons.home_rounded, 'Home'),
                      _buildSidebarItem(1, Icons.explore_rounded, 'Explore'),
                      _buildSidebarItem(2, Icons.calendar_month_rounded, 'My Events'),
                      _buildSidebarItem(3, Icons.person_rounded, 'Profile'),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        child: Divider(color: Color(0xFF2E2E42)),
                      ),
                      if (_userRole == 'organizer')
                        _buildSidebarAction(
                          icon: Icons.dashboard_rounded,
                          label: 'Organizer Panel',
                          color: const Color(0xFF43E8A0),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const OrganizerDashboard()),
                          ),
                        ),
                      const Spacer(),
                      // Logout button in sidebar
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                        child: Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () async {
                              await context.read<AuthService>().logout();
                              if (!mounted) return;
                              Navigator.of(context, rootNavigator: true)
                                  .pushAndRemoveUntil(
                                MaterialPageRoute(builder: (_) => const LoginScreen()),
                                (_) => false,
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              child: Row(
                                children: [
                                  const Icon(Icons.logout_rounded, color: Color(0xFFFF6B6B), size: 20),
                                  const SizedBox(width: 14),
                                  const Text(
                                    'Logout',
                                    style: TextStyle(
                                      color: Color(0xFFFF6B6B),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      // User workspace chip
                      Container(
                        margin: const EdgeInsets.fromLTRB(14, 8, 14, 16),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E1E2A),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFF2E2E42)),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 16,
                              backgroundColor: const Color(0xFF6C63FF),
                              child: Text(
                                (_userRole == 'organizer') ? 'O' : 'S',
                                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    (_userRole == 'organizer') ? 'Organizer Workspace' : 'Student Workspace',
                                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                                  ),
                                  const Text('Online', style: TextStyle(color: Color(0xFF43E8A0), fontSize: 9)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                // Main Content Workspace
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1200),
                      child: _screens[_currentIndex],
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          backgroundColor: const Color(0xFF0F0F13),
          body: _screens[_currentIndex],
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              color: Color(0xFF1A1A24),
              border: Border(top: BorderSide(color: Color(0xFF2E2E42))),
            ),
            child: BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: (i) => setState(() => _currentIndex = i),
              backgroundColor: Colors.transparent,
              elevation: 0,
              selectedItemColor: const Color(0xFF6C63FF),
              unselectedItemColor: const Color(0xFF5A5A78),
              type: BottomNavigationBarType.fixed,
              selectedFontSize: 11,
              unselectedFontSize: 11,
              items: const [
                BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
                BottomNavigationBarItem(icon: Icon(Icons.explore_rounded), label: 'Explore'),
                BottomNavigationBarItem(icon: Icon(Icons.calendar_month_rounded), label: 'My Events'),
                BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Profile'),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSidebarItem(int index, IconData icon, String label) {
    final isActive = _currentIndex == index;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      child: Material(
        color: isActive
            ? const Color(0xFF6C63FF).withValues(alpha: 0.15)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => setState(() => _currentIndex = index),
          hoverColor: const Color(0xFF6C63FF).withValues(alpha: 0.08),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: isActive
                  ? Border.all(color: const Color(0xFF6C63FF).withValues(alpha: 0.3))
                  : null,
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: isActive ? const Color(0xFF6C63FF) : const Color(0xFF5A5A78),
                  size: 20,
                ),
                const SizedBox(width: 14),
                Text(
                  label,
                  style: TextStyle(
                    color: isActive ? Colors.white : const Color(0xFF9898B8),
                    fontSize: 13,
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSidebarAction({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          hoverColor: color.withValues(alpha: 0.08),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 14),
                Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class HomeFeedScreen extends StatelessWidget {
  const HomeFeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F13),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                  children: [
                    RichText(
                      text: const TextSpan(
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700),
                        children: [
                          TextSpan(
                              text: 'Campus',
                              style: TextStyle(
                                  color: Color(0xFF6C63FF))),
                          TextSpan(
                              text: 'Connect',
                              style: TextStyle(
                                  color: Color(0xFF43E8A0))),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        Stack(
                          children: [
                            IconButton(
                              icon: const Icon(
                                  Icons.notifications_outlined,
                                  color: Color(0xFF9898B8)),
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        const NotificationsScreen()),
                              ),
                            ),
                            Positioned(
                              right: 8,
                              top: 8,
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFFF6B6B),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    const SearchResultsScreen()),
                          ),
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: const Color(0xFF6C63FF),
                              borderRadius:
                                  BorderRadius.circular(12),
                            ),
                            child: const Center(
                              child: Text('CC',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  )),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Search Bar
            SliverToBoxAdapter(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20),
                child: GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) =>
                            const SearchResultsScreen()),
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E2A),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: const Color(0xFF2E2E42)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.search_rounded,
                            color: Color(0xFF5A5A78), size: 20),
                        SizedBox(width: 10),
                        Text('Search events, clubs...',
                            style: TextStyle(
                                color: Color(0xFF5A5A78),
                                fontSize: 13)),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            const SliverToBoxAdapter(
                child: SizedBox(height: 20)),

            // Featured Event from Firestore
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Featured Event',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        )),
                    const SizedBox(height: 12),
                    StreamBuilder<QuerySnapshot>(
                      stream: Firebase.apps.isNotEmpty
                          ? FirebaseFirestore.instance
                              .collection('events')
                              .limit(1)
                              .snapshots()
                          : const Stream<QuerySnapshot<Map<String, dynamic>>>.empty(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData ||
                            snapshot.data!.docs.isEmpty) {
                          return Container(
                            height: 200,
                            decoration: BoxDecoration(
                              borderRadius:
                                  BorderRadius.circular(20),
                              color: const Color(0xFF1E1E2A),
                              border: Border.all(
                                  color:
                                      const Color(0xFF2E2E42)),
                            ),
                            child: const Center(
                              child: Text(
                                'No featured event',
                                style: TextStyle(
                                    color: Color(0xFF5A5A78)),
                              ),
                            ),
                          );
                        }
                        final data = snapshot.data!.docs.first
                            .data() as Map<String, dynamic>;
                        final eventId =
                            snapshot.data!.docs.first.id;
                        return GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => EventDetailScreen(
                                event: {
                                  ...data,
                                  'id': eventId,
                                  'icon': Icons.event_rounded,
                                  'color':
                                      const Color(0xFF6C63FF),
                                },
                              ),
                            ),
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius:
                                  BorderRadius.circular(20),
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFF2D2A5E),
                                  Color(0xFF1A3A5C)
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              border: Border.all(
                                  color:
                                      const Color(0xFF2E2E42)),
                            ),
                            child: Column(
                              children: [
                                Container(
                                  height: 140,
                                  decoration: BoxDecoration(
                                    borderRadius:
                                        const BorderRadius
                                            .vertical(
                                                top: Radius
                                                    .circular(
                                                        20)),
                                    gradient: LinearGradient(
                                      colors: [
                                        const Color(0xFF6C63FF)
                                            .withValues(alpha: 0.3),
                                        const Color(0xFF43E8A0)
                                            .withValues(alpha: 0.1),
                                      ],
                                    ),
                                  ),
                                  child: const Center(
                                    child: Icon(
                                        Icons.event_rounded,
                                        size: 56,
                                        color:
                                            Color(0xFF6C63FF)),
                                  ),
                                ),
                                Padding(
                                  padding:
                                      const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment
                                            .start,
                                    children: [
                                      if (data['isFree'] ==
                                          true)
                                        Container(
                                          padding: const EdgeInsets
                                              .symmetric(
                                              horizontal: 10,
                                              vertical: 4),
                                          decoration:
                                              BoxDecoration(
                                            color: const Color(
                                                    0xFF43E8A0)
                                                .withValues(
                                                    alpha: 0.15),
                                            borderRadius:
                                                BorderRadius
                                                    .circular(
                                                        20),
                                          ),
                                          child: const Text(
                                              'Free',
                                              style: TextStyle(
                                                color: Color(
                                                    0xFF43E8A0),
                                                fontSize: 11,
                                                fontWeight:
                                                    FontWeight
                                                        .w600,
                                              )),
                                        ),
                                      const SizedBox(height: 8),
                                      Text(
                                        data['title'] ?? '',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight:
                                              FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '📅 ${data['date'] ?? ''}  •  📍 ${data['venue'] ?? ''}',
                                        style: const TextStyle(
                                            color: Color(
                                                0xFF9898B8),
                                            fontSize: 12),
                                      ),
                                      const SizedBox(height: 12),
                                      SizedBox(
                                        width: double.infinity,
                                        child: ElevatedButton(
                                          onPressed: () =>
                                              Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  EventDetailScreen(
                                                event: {
                                                  ...data,
                                                  'id': eventId,
                                                  'icon': Icons
                                                      .event_rounded,
                                                  'color':
                                                      const Color(
                                                          0xFF6C63FF),
                                                },
                                              ),
                                            ),
                                          ),
                                          style: ElevatedButton
                                              .styleFrom(
                                            backgroundColor:
                                                const Color(
                                                    0xFF6C63FF),
                                            foregroundColor:
                                                Colors.white,
                                            shape:
                                                RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius
                                                      .circular(
                                                          12),
                                            ),
                                          ),
                                          child: const Text(
                                              'Register Now'),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

            const SliverToBoxAdapter(
                child: SizedBox(height: 24)),

            // Upcoming Events Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20),
                child: Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Upcoming Events',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        )),
                    TextButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                const SearchResultsScreen()),
                      ),
                      child: const Text('See all',
                          style: TextStyle(
                              color: Color(0xFF6C63FF))),
                    ),
                  ],
                ),
              ),
            ),

            // Upcoming Events from Firestore
            StreamBuilder<QuerySnapshot>(
              stream: Firebase.apps.isNotEmpty
                  ? FirebaseFirestore.instance
                      .collection('events')
                      .limit(5)
                      .snapshots()
                  : const Stream<QuerySnapshot<Map<String, dynamic>>>.empty(),
              builder: (context, snapshot) {
                if (!snapshot.hasData ||
                    snapshot.data!.docs.isEmpty) {
                  return const SliverToBoxAdapter(
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Text('No upcoming events',
                            style: TextStyle(
                                color: Color(0xFF5A5A78))),
                      ),
                    ),
                  );
                }
                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final data = snapshot.data!.docs[index]
                          .data() as Map<String, dynamic>;
                      final eventId =
                          snapshot.data!.docs[index].id;
                      final color = const Color(0xFF6C63FF);
                      return GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EventDetailScreen(
                              event: {
                                ...data,
                                'id': eventId,
                                'icon': Icons.event_rounded,
                                'color': color,
                              },
                            ),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 6),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E1E2A),
                              borderRadius:
                                  BorderRadius.circular(16),
                              border: Border.all(
                                  color:
                                      const Color(0xFF2E2E42)),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: color
                                        .withValues(alpha: 0.15),
                                    borderRadius:
                                        BorderRadius.circular(
                                            14),
                                  ),
                                  child: Icon(
                                      Icons.event_rounded,
                                      color: color,
                                      size: 24),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment
                                            .start,
                                    children: [
                                      Text(
                                        data['title'] ?? '',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 13,
                                          fontWeight:
                                              FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${data['date'] ?? ''} • ${data['venue'] ?? ''}',
                                        style: const TextStyle(
                                          color:
                                              Color(0xFF9898B8),
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4),
                                  decoration: BoxDecoration(
                                    color:
                                        color.withValues(alpha: 0.15),
                                    borderRadius:
                                        BorderRadius.circular(
                                            20),
                                  ),
                                  child: Text(
                                    data['tag'] ?? '',
                                    style: TextStyle(
                                      color: color,
                                      fontSize: 10,
                                      fontWeight:
                                          FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                    childCount: snapshot.data!.docs.length,
                  ),
                );
              },
            ),

            const SliverToBoxAdapter(
                child: SizedBox(height: 20)),
          ],
        ),
      ),
    );
  }
}