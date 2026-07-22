import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/auth_service.dart';
import '../auth/splash_screen.dart';
import '../home/home_screen.dart';
import 'create_event_screen.dart';
import '../send_announcement_screen.dart';
import '../attendee_management_screen.dart';
import '../profile/profile_screen.dart';
import '../settings_screen.dart';
import 'registered_students_screen.dart';

class OrganizerDashboard extends StatefulWidget {
  const OrganizerDashboard({super.key});

  @override
  State<OrganizerDashboard> createState() => _OrganizerDashboardState();
}

class _OrganizerDashboardState extends State<OrganizerDashboard> {
  final List<String> _weekDays = [
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'
  ];
  int _selectedNav = 0; // 0=Overview, 1=Students, 2=Announcements
  bool _showPastEvents = false;

  @override
  Widget build(BuildContext context) {
    final authUid = Firebase.apps.isNotEmpty
        ? FirebaseAuth.instance.currentUser?.uid
        : null;
    final mockUid = context.read<AuthService>().currentUser?.uid;
    final currentUserId = authUid ?? mockUid ?? '';
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth >= 900;
    final isTablet = screenWidth >= 600 && screenWidth < 900;

    return StreamBuilder<QuerySnapshot>(
      stream: Firebase.apps.isNotEmpty
          ? FirebaseFirestore.instance.collection('events').snapshots()
          : const Stream<QuerySnapshot<Map<String, dynamic>>>.empty(),
      builder: (context, eventSnapshot) {
        if (eventSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Color(0xFF0F0F13),
            body: Center(
              child: CircularProgressIndicator(color: Color(0xFF6C63FF)),
            ),
          );
        }

        final allEventDocs = eventSnapshot.data?.docs ?? [];
        final eventDocs = allEventDocs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final orgId = data['organizerId'] as String? ??
              data['creatorId'] as String? ??
              '';
          if (currentUserId.isEmpty) return true;
          return orgId == currentUserId ||
              orgId.isEmpty ||
              orgId == 'mock_uid_test' ||
              orgId == 'guest_user';
        }).toList();

        final eventIds = eventDocs.map((doc) => doc.id).toList();

        final activeEvents = eventDocs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final status = data['status'] as String? ?? 'upcoming';
          return status != 'completed';
        }).length;

        return StreamBuilder<QuerySnapshot>(
          stream: Firebase.apps.isNotEmpty
              ? FirebaseFirestore.instance
                  .collection('registrations')
                  .snapshots()
              : const Stream<QuerySnapshot<Map<String, dynamic>>>.empty(),
          builder: (context, regSnapshot) {
            final allRegDocs = regSnapshot.data?.docs ?? [];
            final regDocs = allRegDocs.where((doc) {
              final data = doc.data() as Map<String, dynamic>;
              final regEventId = data['eventId'] as String? ?? '';
              return eventIds.contains(regEventId);
            }).toList();

            final totalRegistered = regDocs.length;

            double avgAttendancePct = 0.0;
            if (regDocs.isNotEmpty) {
              final presentCount = regDocs.where((doc) {
                final data = doc.data() as Map<String, dynamic>;
                return data['isPresent'] == true;
              }).length;
              avgAttendancePct = (presentCount / regDocs.length) * 100;
            }

            final now = DateTime.now();
            final monday = now.subtract(Duration(days: now.weekday - 1));
            final startOfWeek =
                DateTime(monday.year, monday.month, monday.day);
            final weeklyCounts = List<int>.filled(7, 0);
            for (var doc in regDocs) {
              final data = doc.data() as Map<String, dynamic>;
              final timestamp = data['registeredAt'] as Timestamp?;
              if (timestamp != null) {
                final date = timestamp.toDate();
                final difference = date.difference(startOfWeek).inDays;
                if (difference >= 0 && difference < 7) {
                  weeklyCounts[difference]++;
                }
              }
            }
            final maxCount =
                weeklyCounts.reduce((a, b) => a > b ? a : b);
            final weeklyData = weeklyCounts
                .map((cnt) => maxCount > 0 ? cnt / maxCount : 0.0)
                .toList();

            return StreamBuilder<QuerySnapshot>(
              stream: Firebase.apps.isNotEmpty
                  ? FirebaseFirestore.instance
                      .collection('feedback')
                      .snapshots()
                  : const Stream<QuerySnapshot<Map<String, dynamic>>>.empty(),
              builder: (context, feedbackSnapshot) {
                final feedbackDocs = feedbackSnapshot.data?.docs ?? [];
                double avgRating = 4.8;
                if (feedbackDocs.isNotEmpty) {
                  double ratingSum = 0.0;
                  for (var doc in feedbackDocs) {
                    final data = doc.data() as Map<String, dynamic>;
                    ratingSum +=
                        (data['rating'] as num? ?? 4.0).toDouble();
                  }
                  avgRating = ratingSum / feedbackDocs.length;
                }

                return Scaffold(
                  backgroundColor: const Color(0xFF0F0F13),
                  body: SafeArea(
                    child: isDesktop
                        ? _buildDesktopLayout(
                            context,
                            eventDocs,
                            allRegDocs,
                            activeEvents,
                            totalRegistered,
                            avgAttendancePct,
                            avgRating,
                            weeklyData,
                          )
                        : _buildMobileLayout(
                            context,
                            eventDocs,
                            allRegDocs,
                            activeEvents,
                            totalRegistered,
                            avgAttendancePct,
                            avgRating,
                            weeklyData,
                            isTablet,
                          ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  // ─────────────────────────────────────────────────────────────
  // DESKTOP LAYOUT — left sidebar + main content
  // ─────────────────────────────────────────────────────────────
  Widget _buildDesktopLayout(
    BuildContext context,
    List eventDocs,
    List allRegDocs,
    int activeEvents,
    int totalRegistered,
    double avgAttendancePct,
    double avgRating,
    List<double> weeklyData,
  ) {
    return Row(
      children: [
        // ── Left Sidebar ────────────────────────────────────────
        Container(
          width: 240,
          height: double.infinity,
          decoration: const BoxDecoration(
            color: Color(0xFF13131A),
            border: Border(
              right: BorderSide(color: Color(0xFF2E2E42)),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Logo / title
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Organizer Panel',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6C63FF).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFF6C63FF).withValues(alpha: 0.3),
                        ),
                      ),
                      child: const Text(
                        'CS Club',
                        style: TextStyle(
                          color: Color(0xFF6C63FF),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Divider(color: Color(0xFF2E2E42)),
              ),

              // Nav items
              _sidebarItem(Icons.dashboard_rounded, 'Overview', 0),
              _sidebarItem(Icons.people_alt_rounded, 'Registered Students', 1),
              _sidebarItem(Icons.campaign_rounded, 'Announcements', 2),

              const Spacer(),

              // Back + Logout at bottom
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _sidebarActionBtn(
                      Icons.person_outline_rounded,
                      'Profile',
                      () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen())),
                    ),
                    const SizedBox(height: 8),
                    _sidebarActionBtn(
                      Icons.settings_outlined,
                      'Settings',
                      () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
                    ),
                    const SizedBox(height: 8),
                    _sidebarActionBtn(
                      Icons.logout_rounded,
                      'Logout',
                      () async {
                        final navigator = Navigator.of(context);
                        await context.read<AuthService>().logout();
                        if (!mounted) return;
                        navigator.pushAndRemoveUntil(
                          MaterialPageRoute(
                              builder: (_) => const SplashScreen()),
                          (route) => false,
                        );
                      },
                      isDestructive: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // ── Main Content ────────────────────────────────────────
        Expanded(
          child: _selectedNav == 1
              ? const RegisteredStudentsScreen()
              : _selectedNav == 2
                  ? _buildAnnouncementsPanel(context, eventDocs)
                  : _buildOverviewDesktop(
                      context,
                      eventDocs,
                      allRegDocs,
                      activeEvents,
                      totalRegistered,
                      avgAttendancePct,
                      avgRating,
                      weeklyData,
                    ),
        ),
      ],
    );
  }

  Widget _sidebarItem(IconData icon, String label, int index) {
    final selected = _selectedNav == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedNav = index),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFF6C63FF).withValues(alpha: 0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: selected
              ? Border.all(
                  color: const Color(0xFF6C63FF).withValues(alpha: 0.25))
              : null,
        ),
        child: Row(
          children: [
            Icon(icon,
                color: selected
                    ? const Color(0xFF6C63FF)
                    : const Color(0xFF5A5A78),
                size: 18),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : const Color(0xFF9898B8),
                fontSize: 13,
                fontWeight:
                    selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sidebarActionBtn(IconData icon, String label, VoidCallback onTap,
      {bool isDestructive = false}) {
    final color = isDestructive
        ? const Color(0xFFFF6B6B)
        : const Color(0xFF5A5A78);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isDestructive
              ? const Color(0xFFFF6B6B).withValues(alpha: 0.08)
              : const Color(0xFF1E1E2A),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDestructive
                ? const Color(0xFFFF6B6B).withValues(alpha: 0.2)
                : const Color(0xFF2E2E42),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 10),
            Text(label,
                style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  // ── Overview for Desktop ──────────────────────────────────────
  Widget _buildOverviewDesktop(
    BuildContext context,
    List eventDocs,
    List allRegDocs,
    int activeEvents,
    int totalRegistered,
    double avgAttendancePct,
    double avgRating,
    List<double> weeklyData,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Page title
          const Text(
            'Overview',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _formattedDate(),
            style: const TextStyle(color: Color(0xFF5A5A78), fontSize: 13),
          ),

          const SizedBox(height: 24),

          // ── 4-column stats row ──────────────────────────────
          Row(
            children: [
              _buildStatCard('$activeEvents', 'Active Events',
                  Icons.event_available_rounded, const Color(0xFF6C63FF)),
              const SizedBox(width: 14),
              _buildStatCard('$totalRegistered', 'Total Registrations',
                  Icons.people_outline_rounded, const Color(0xFF43E8A0)),
              const SizedBox(width: 14),
              _buildStatCard(
                  '${avgAttendancePct.toStringAsFixed(0)}%',
                  'Avg. Attendance',
                  Icons.how_to_reg_rounded,
                  const Color(0xFFFFD166)),
            ],
          ),

          const SizedBox(height: 24),

          // ── Main content: chart + quick actions side by side ──
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Weekly chart
              Expanded(
                flex: 3,
                child: _buildWeeklyChart(weeklyData),
              ),
              const SizedBox(width: 20),
              // Quick actions
              Expanded(
                flex: 2,
                child: _buildQuickActions(context, eventDocs),
              ),
            ],
          ),

          const SizedBox(height: 28),

          // ── My Events section ──────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Text(
                    'My Events',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 16),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _showPastEvents = !_showPastEvents;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E1E2A),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF2E2E42)),
                      ),
                      child: Text(
                        _showPastEvents ? 'Show Active' : 'Show Past',
                        style: const TextStyle(
                          color: Color(0xFF9898B8),
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const CreateEventScreen()),
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6C63FF),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.add_rounded,
                          color: Colors.white, size: 16),
                      SizedBox(width: 6),
                      Text(
                        'New Event',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Events grid (2 cols on desktop)
          Builder(
            builder: (context) {
              final filteredEvents = eventDocs.where((doc) {
                final data = doc.data() as Map<String, dynamic>;
                final status = data['status'] as String? ?? 'upcoming';
                final isCompleted = status.toLowerCase() == 'completed' || status.toLowerCase() == 'past';
                return _showPastEvents ? isCompleted : !isCompleted;
              }).toList();
              
              if (filteredEvents.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Text(
                      _showPastEvents ? 'No past events' : 'No active events',
                      style: const TextStyle(color: Color(0xFF5A5A78)),
                    ),
                  ),
                );
              }
              return _buildEventsGrid(context, filteredEvents, allRegDocs);
            },
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // ── Announcements panel (desktop side pane) ───────────────────
  Widget _buildAnnouncementsPanel(BuildContext context, List eventDocs) {
    final firstEventTitle = eventDocs.isNotEmpty
        ? (eventDocs.first.data() as Map<String, dynamic>)['title'] ??
            'My Event'
        : 'My Event';
    final firstEventId = eventDocs.isNotEmpty ? eventDocs.first.id : null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Announcements',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Send updates to your event attendees',
            style: TextStyle(color: Color(0xFF5A5A78), fontSize: 13),
          ),
          const SizedBox(height: 28),
          GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SendAnnouncementScreen(
                  eventTitle: firstEventTitle,
                  eventId: firstEventId,
                ),
              ),
            ),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF43E8A0), Color(0xFF00B386)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                children: [
                  Icon(Icons.campaign_rounded,
                      color: Colors.white, size: 26),
                  SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Send New Announcement',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Notify all attendees instantly',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.arrow_forward_ios_rounded,
                      color: Colors.white, size: 16),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Past announcements live stream
          StreamBuilder<QuerySnapshot>(
            stream: Firebase.apps.isNotEmpty
                ? FirebaseFirestore.instance
                    .collection('announcements')
                    .orderBy('createdAt', descending: true)
                    .snapshots()
                : const Stream<QuerySnapshot<Map<String, dynamic>>>.empty(),
            builder: (context, snap) {
              final docs = snap.data?.docs ?? [];
              if (docs.isEmpty) {
                return const Text(
                  'No announcements sent yet.',
                  style: TextStyle(color: Color(0xFF5A5A78)),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Past Announcements',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  ...docs.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    final isWarning = data['type'] == 'warning';
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E1E2A),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF2E2E42)),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isWarning
                                ? Icons.warning_amber_rounded
                                : Icons.notifications_rounded,
                            color: isWarning
                                ? const Color(0xFFFFD166)
                                : const Color(0xFF6C63FF),
                            size: 18,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  data['subject'] ?? 'Announcement',
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600),
                                ),
                                Text(
                                  data['message'] ?? '',
                                  style: const TextStyle(
                                      color: Color(0xFF9898B8),
                                      fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            data['eventTitle'] ?? '',
                            style: const TextStyle(
                                color: Color(0xFF5A5A78), fontSize: 10),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────
  // MOBILE LAYOUT (original scrollable column)
  // ─────────────────────────────────────────────────────────────
  Widget _buildMobileLayout(
    BuildContext context,
    List eventDocs,
    List allRegDocs,
    int activeEvents,
    int totalRegistered,
    double avgAttendancePct,
    double avgRating,
    List<double> weeklyData,
    bool isTablet,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Organizer Panel',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6C63FF).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFF6C63FF).withValues(alpha: 0.3),
                      ),
                    ),
                    child: const Text(
                      'CS Club',
                      style: TextStyle(
                        color: Color(0xFF6C63FF),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen())),
                    icon: const Icon(Icons.person_outline_rounded, color: Color(0xFF9898B8)),
                    tooltip: 'Profile',
                  ),
                  IconButton(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
                    icon: const Icon(Icons.settings_outlined, color: Color(0xFF9898B8)),
                    tooltip: 'Settings',
                  ),
                  IconButton(
                    onPressed: () async {
                      final navigator = Navigator.of(context);
                      final authService = context.read<AuthService>();
                      await authService.logout();
                      if (!mounted) return;
                      navigator.pushAndRemoveUntil(
                        MaterialPageRoute(
                            builder: (_) => const SplashScreen()),
                        (route) => false,
                      );
                    },
                    icon: const Icon(Icons.logout_rounded,
                        color: Color(0xFF9898B8)),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Stats grid
          Row(children: [
            _buildStatCard('$activeEvents', 'Active Events',
                Icons.event_available_rounded, const Color(0xFF6C63FF)),
            const SizedBox(width: 10),
            _buildStatCard('$totalRegistered', 'Total Registrations',
                Icons.people_outline_rounded, const Color(0xFF43E8A0)),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            _buildStatCard(
                '${avgAttendancePct.toStringAsFixed(0)}%',
                'Avg. Attendance',
                Icons.how_to_reg_rounded,
                const Color(0xFFFFD166)),
          ]),

          const SizedBox(height: 20),

          _buildQuickActions(context, eventDocs),

          const SizedBox(height: 20),

          _buildWeeklyChart(weeklyData),

          const SizedBox(height: 24),

          // My Events header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Text('My Events',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _showPastEvents = !_showPastEvents;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E1E2A),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF2E2E42)),
                      ),
                      child: Text(
                        _showPastEvents ? 'Show Active' : 'Show Past',
                        style: const TextStyle(
                          color: Color(0xFF9898B8),
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const CreateEventScreen()),
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6C63FF),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(children: [
                    Icon(Icons.add_rounded, color: Colors.white, size: 16),
                    SizedBox(width: 4),
                    Text('New Event',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600)),
                  ]),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          Builder(
            builder: (context) {
              final filteredEvents = eventDocs.where((doc) {
                final data = doc.data() as Map<String, dynamic>;
                final status = data['status'] as String? ?? 'upcoming';
                final isCompleted = status.toLowerCase() == 'completed' || status.toLowerCase() == 'past';
                return _showPastEvents ? isCompleted : !isCompleted;
              }).toList();
              
              if (filteredEvents.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Text(
                      _showPastEvents ? 'No past events' : 'No active events',
                      style: const TextStyle(color: Color(0xFF5A5A78)),
                    ),
                  ),
                );
              }
              return Column(
                children: filteredEvents.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final liveRegCount = allRegDocs.where((r) {
                    final rd = r.data() as Map<String, dynamic>;
                    return rd['eventId'] == doc.id;
                  }).length;
                  final event = _buildEventMap(doc, data, liveRegCount);
                  return _buildEventCard(context, event);
                }).toList(),
              );
            },
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────
  // SHARED WIDGETS
  // ─────────────────────────────────────────────────────────────

  Widget _buildQuickActions(BuildContext context, List eventDocs) {
    final firstEventTitle = eventDocs.isNotEmpty
        ? (eventDocs.first.data() as Map<String, dynamic>)['title'] ??
            'My Event'
        : 'My Event';
    final firstEventId = eventDocs.isNotEmpty ? eventDocs.first.id : null;

    return Column(
      children: [
        // Announcement button
        GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => SendAnnouncementScreen(
                eventTitle: firstEventTitle,
                eventId: firstEventId,
              ),
            ),
          ),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF43E8A0).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: const Color(0xFF43E8A0).withValues(alpha: 0.3)),
            ),
            child: const Row(children: [
              Icon(Icons.campaign_rounded,
                  color: Color(0xFF43E8A0), size: 20),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Send Announcement to Attendees',
                  style: TextStyle(
                      color: Color(0xFF43E8A0),
                      fontSize: 13,
                      fontWeight: FontWeight.w500),
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded,
                  color: Color(0xFF43E8A0), size: 14),
            ]),
          ),
        ),

        // Registered students button
        GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => const RegisteredStudentsScreen()),
          ),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF6C63FF).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: const Color(0xFF6C63FF).withValues(alpha: 0.3)),
            ),
            child: const Row(children: [
              Icon(Icons.people_alt_rounded,
                  color: Color(0xFF6C63FF), size: 20),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'View Registered Students',
                  style: TextStyle(
                      color: Color(0xFF6C63FF),
                      fontSize: 13,
                      fontWeight: FontWeight.w500),
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded,
                  color: Color(0xFF6C63FF), size: 14),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _buildWeeklyChart(List<double> weeklyData) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2E2E42)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Daily Registrations',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 2),
          const Text('This week',
              style: TextStyle(color: Color(0xFF5A5A78), fontSize: 11)),
          const SizedBox(height: 20),
          SizedBox(
            height: 80,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(7, (index) {
                final isLast = index == 6;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 400),
                          height: 60 * weeklyData[index],
                          decoration: BoxDecoration(
                            color: isLast
                                ? const Color(0xFF43E8A0)
                                : const Color(0xFF6C63FF),
                            borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(6)),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: List.generate(7, (index) {
              return Expanded(
                child: Center(
                  child: Text(
                    _weekDays[index],
                    style: const TextStyle(
                        color: Color(0xFF5A5A78), fontSize: 10),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  // Desktop 2-column events grid
  Widget _buildEventsGrid(BuildContext context, List eventDocs, List allRegDocs) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 420,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        mainAxisExtent: 190,
      ),
      itemCount: eventDocs.length,
      itemBuilder: (context, index) {
        final doc = eventDocs[index];
        final data = doc.data() as Map<String, dynamic>;
        final liveRegCount = allRegDocs.where((r) {
          final rd = r.data() as Map<String, dynamic>;
          return rd['eventId'] == doc.id;
        }).length;
        final event = _buildEventMap(doc, data, liveRegCount);
        return _buildEventCard(context, event);
      },
    );
  }

  Map<String, dynamic> _buildEventMap(doc, Map<String, dynamic> data, int liveRegCount) {
    return {
      'id': doc.id,
      'title': data['title'] ?? 'Event Title',
      'date': data['date'] ?? 'TBA',
      'registered': liveRegCount > 0 ? liveRegCount : (data['registered'] as num? ?? 0).toInt(),
      'capacity': (data['capacity'] as num? ?? 100).toInt(),
      'status': data['status'] ?? 'Upcoming',
      'statusColor': (data['status'] == 'Live')
          ? const Color(0xFF43E8A0)
          : const Color(0xFFFFD166),
      'color': const Color(0xFF6C63FF),
      'icon': Icons.event_rounded,
      'venue': data['venue'] ?? 'TBA',
    };
  }

  Widget _buildStatCard(String value, String label, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E2A),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF2E2E42)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value,
                      style: TextStyle(
                          color: color,
                          fontSize: 20,
                          fontWeight: FontWeight.w700)),
                  Text(label,
                      style: const TextStyle(
                          color: Color(0xFF5A5A78), fontSize: 10)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEventCard(BuildContext context, Map<String, dynamic> event) {
    final registered = event['registered'] as int;
    final capacity = event['capacity'] as int;
    final progress = capacity > 0 ? registered / capacity : 0.0;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => AttendeeManagementScreen(event: event)),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E2A),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF2E2E42)),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: (event['color'] as Color).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(event['icon'] as IconData,
                      color: event['color'] as Color, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(event['title'] as String,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600)),
                      const SizedBox(height: 3),
                      Text(event['date'] as String,
                          style: const TextStyle(
                              color: Color(0xFF9898B8), fontSize: 12)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: (event['statusColor'] as Color)
                        .withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: (event['statusColor'] as Color)
                            .withValues(alpha: 0.3)),
                  ),
                  child: Text(event['status'] as String,
                      style: TextStyle(
                          color: event['statusColor'] as Color,
                          fontSize: 11,
                          fontWeight: FontWeight.w600)),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: () => _confirmDelete(context, event['id'] as String, event['title'] as String),
                  child: const Icon(Icons.delete_outline_rounded, color: Color(0xFFFF6B6B), size: 20),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('$registered / $capacity registered',
                    style: const TextStyle(
                        color: Color(0xFF9898B8), fontSize: 11)),
                Text('${(progress * 100).toInt()}%',
                    style: const TextStyle(
                        color: Color(0xFF6C63FF),
                        fontSize: 11,
                        fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: const Color(0xFF2A2A38),
                valueColor: AlwaysStoppedAnimation<Color>(
                    event['color'] as Color),
                minHeight: 6,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => RegisteredStudentsScreen(
                          filterEventId: event['id'] as String,
                          filterEventTitle: event['title'] as String,
                        ),
                      ),
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6C63FF).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF6C63FF).withValues(alpha: 0.3)),
                      ),
                      child: const Center(
                        child: Text('View Registrations',
                            style: TextStyle(
                                color: Color(0xFF6C63FF),
                                fontSize: 12,
                                fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, String eventId, String title) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Event', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
        content: Text('Are you sure you want to delete "$title"? This action cannot be undone.',
            style: const TextStyle(color: Color(0xFF9898B8), fontSize: 13)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Color(0xFF9898B8))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF6B6B),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await FirebaseFirestore.instance.collection('events').doc(eventId).delete();
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Permission denied: You can only delete events you created.'),
                      backgroundColor: Color(0xFFFF6B6B),
                    ),
                  );
                }
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  String _formattedDate() {
    final now = DateTime.now();
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    const days = [
      'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
    ];
    return '${days[now.weekday - 1]}, ${now.day} ${months[now.month - 1]} ${now.year}';
  }
}