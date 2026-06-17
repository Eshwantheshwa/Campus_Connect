import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../auth/splash_screen.dart';
import 'create_event_screen.dart';
import '../send_announcement_screen.dart';
import '../attendee_management_screen.dart';

class OrganizerDashboard extends StatefulWidget {
  const OrganizerDashboard({super.key});

  @override
  State<OrganizerDashboard> createState() =>
      _OrganizerDashboardState();
}

class _OrganizerDashboardState
    extends State<OrganizerDashboard> {
  final List<Map<String, dynamic>> _myEvents = [
    {
      'icon': Icons.computer_rounded,
      'title': 'Hackathon 2025',
      'date': 'May 15–16',
      'registered': 342,
      'capacity': 500,
      'status': 'Live',
      'statusColor': Color(0xFF43E8A0),
      'color': Color(0xFF6C63FF),
      'venue': 'CSE Block B',
    },
    {
      'icon': Icons.camera_alt_rounded,
      'title': 'Photography Workshop',
      'date': 'May 18',
      'registered': 28,
      'capacity': 30,
      'status': 'Upcoming',
      'statusColor': Color(0xFFFFD166),
      'color': Color(0xFFFF6B6B),
      'venue': 'Media Lab',
    },
    {
      'icon': Icons.music_note_rounded,
      'title': 'Cultural Night 2025',
      'date': 'May 20',
      'registered': 210,
      'capacity': 500,
      'status': 'Upcoming',
      'statusColor': Color(0xFFFFD166),
      'color': Color(0xFFFFD166),
      'venue': 'Main Hall',
    },
  ];

  final List<double> _weeklyData = [
    0.7, 0.5, 0.9, 0.4, 0.8, 0.6, 1.0
  ];
  final List<String> _weekDays = [
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F13),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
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
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF6C63FF)
                              .withValues(alpha: 0.15),
                          borderRadius:
                              BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(0xFF6C63FF)
                                .withValues(alpha: 0.3),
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
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(
                          Icons.arrow_back_ios_rounded,
                          color: Color(0xFF9898B8),
                        ),
                      ),
                      IconButton(
                        onPressed: () async {
                          final navigator = Navigator.of(context);
                          final authService = context.read<AuthService>();
                          await authService.logout();
                          if (!mounted) return;
                          navigator.pushAndRemoveUntil(
                            MaterialPageRoute(
                              builder: (_) => const SplashScreen(),
                            ),
                            (route) => false,
                          );
                        },
                        icon: const Icon(
                          Icons.logout_rounded,
                          color: Color(0xFF9898B8),
                        ),
                        tooltip: 'Sign Out',
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Stat Cards
              Row(
                children: [
                  _buildStatCard('342', 'Total Registered',
                      Icons.people_rounded,
                      const Color(0xFF43E8A0)),
                  const SizedBox(width: 12),
                  _buildStatCard('3', 'Active Events',
                      Icons.event_rounded,
                      const Color(0xFF6C63FF)),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _buildStatCard('89%', 'Avg Attendance',
                      Icons.trending_up_rounded,
                      const Color(0xFFFFD166)),
                  const SizedBox(width: 12),
                  _buildStatCard('4.8', 'Avg Rating',
                      Icons.star_rounded,
                      const Color(0xFFFF6B6B)),
                ],
              ),

              const SizedBox(height: 24),

              // Announcement Button
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SendAnnouncementScreen(
                      eventTitle: 'Hackathon 2025',
                    ),
                  ),
                ),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF43E8A0)
                        .withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: const Color(0xFF43E8A0)
                          .withValues(alpha: 0.3),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.campaign_rounded,
                          color: Color(0xFF43E8A0), size: 20),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Send Announcement to Attendees',
                          style: TextStyle(
                            color: Color(0xFF43E8A0),
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Icon(Icons.arrow_forward_ios_rounded,
                          color: Color(0xFF43E8A0), size: 14),
                    ],
                  ),
                ),
              ),

              // Weekly Chart
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E2A),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: const Color(0xFF2E2E42)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Daily Registrations',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      )),
                    const SizedBox(height: 4),
                    const Text('This week',
                      style: TextStyle(
                          color: Color(0xFF5A5A78),
                          fontSize: 11)),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 80,
                      child: Row(
                        crossAxisAlignment:
                            CrossAxisAlignment.end,
                        children: List.generate(7, (index) {
                          final isLast = index == 6;
                          return Expanded(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(
                                      horizontal: 3),
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.end,
                                children: [
                                  Container(
                                    height: 60 *
                                        _weeklyData[index],
                                    decoration: BoxDecoration(
                                      color: isLast
                                          ? const Color(
                                              0xFF43E8A0)
                                          : const Color(
                                              0xFF6C63FF),
                                      borderRadius:
                                          const BorderRadius
                                              .vertical(
                                        top:
                                            Radius.circular(6),
                                      ),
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
                      mainAxisAlignment:
                          MainAxisAlignment.spaceAround,
                      children: _weekDays.map((day) {
                        return Text(day,
                          style: const TextStyle(
                              color: Color(0xFF5A5A78),
                              fontSize: 10));
                      }).toList(),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // My Events Header
              Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                children: [
                  const Text('My Events',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    )),
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            const CreateEventScreen(),
                      ),
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6C63FF),
                        borderRadius:
                            BorderRadius.circular(20),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.add_rounded,
                              color: Colors.white, size: 16),
                          SizedBox(width: 4),
                          Text('New Event',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            )),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Events List
              ..._myEvents.map((event) =>
                  _buildEventCard(event)),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String value, String label,
      IconData icon, Color color) {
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
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value,
                  style: TextStyle(
                    color: color,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  )),
                Text(label,
                  style: const TextStyle(
                      color: Color(0xFF5A5A78),
                      fontSize: 10)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEventCard(Map<String, dynamic> event) {
    final registered = event['registered'] as int;
    final capacity = event['capacity'] as int;
    final progress = registered / capacity;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              AttendeeManagementScreen(event: event),
        ),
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
                  width: 48, height: 48,
                  decoration: BoxDecoration(
                    color: (event['color'] as Color)
                        .withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    event['icon'] as IconData,
                    color: event['color'] as Color,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(event['title'] as String,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        )),
                      const SizedBox(height: 3),
                      Text(event['date'] as String,
                        style: const TextStyle(
                            color: Color(0xFF9898B8),
                            fontSize: 12)),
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
                          .withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(event['status'] as String,
                    style: TextStyle(
                      color: event['statusColor'] as Color,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    )),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                  children: [
                    Text('$registered / $capacity registered',
                      style: const TextStyle(
                          color: Color(0xFF9898B8),
                          fontSize: 11)),
                    Text('${(progress * 100).toInt()}%',
                      style: const TextStyle(
                        color: Color(0xFF6C63FF),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      )),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: const Color(0xFF2A2A38),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      event['color'] as Color,
                    ),
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}