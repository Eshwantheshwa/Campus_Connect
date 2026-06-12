import 'package:flutter/material.dart';
import 'club_detail_screen.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() =>
      _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  final List<Map<String, dynamic>> _clubs = [
    {
      'icon': Icons.computer_rounded,
      'name': 'CS Club',
      'members': 248,
      'rank': 1,
      'color': Color(0xFF6C63FF),
      'joined': true,
    },
    {
      'icon': Icons.theater_comedy_rounded,
      'name': 'Drama Club',
      'members': 186,
      'rank': 2,
      'color': Color(0xFFFF6B6B),
      'joined': false,
    },
    {
      'icon': Icons.sports_soccer_rounded,
      'name': 'Sports Committee',
      'members': 155,
      'rank': 3,
      'color': Color(0xFF43E8A0),
      'joined': false,
    },
    {
      'icon': Icons.camera_alt_rounded,
      'name': 'Photography Club',
      'members': 132,
      'rank': 4,
      'color': Color(0xFFFFD166),
      'joined': true,
    },
    {
      'icon': Icons.music_note_rounded,
      'name': 'Music Society',
      'members': 118,
      'rank': 5,
      'color': Color(0xFF6C63FF),
      'joined': false,
    },
    {
      'icon': Icons.rocket_launch_rounded,
      'name': 'Entrepreneurship Club',
      'members': 98,
      'rank': 6,
      'color': Color(0xFFFF6B6B),
      'joined': false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F13),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Community',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.5,
                        )),
                      IconButton(
                        onPressed: () =>
                            Navigator.pop(context),
                        icon: const Icon(
                            Icons.arrow_back_ios_rounded,
                            color: Color(0xFF9898B8)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _buildStatCard('12', 'Clubs',
                          Icons.groups_rounded,
                          const Color(0xFF6C63FF)),
                      const SizedBox(width: 12),
                      _buildStatCard('1.2k', 'Members',
                          Icons.people_rounded,
                          const Color(0xFF43E8A0)),
                      const SizedBox(width: 12),
                      _buildStatCard('47', 'Events',
                          Icons.event_rounded,
                          const Color(0xFFFFD166)),
                    ],
                  ),
                ],
              ),
            ),

            // Section Header
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: 20),
              child: Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Top Clubs',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600)),
                  TextButton(
                    onPressed: () {},
                    child: const Text('See all',
                      style: TextStyle(
                          color: Color(0xFF6C63FF),
                          fontSize: 13)),
                  ),
                ],
              ),
            ),

            // Clubs List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20),
                itemCount: _clubs.length,
                itemBuilder: (context, index) {
                  final club = _clubs[index];
                  final rank = club['rank'] as int;
                  return GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            ClubDetailScreen(club: club),
                      ),
                    ),
                    child: Container(
                      margin:
                          const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E1E2A),
                        borderRadius:
                            BorderRadius.circular(16),
                        border: Border.all(
                            color: const Color(0xFF2E2E42)),
                      ),
                      child: Row(
                        children: [
                          // Rank
                          SizedBox(
                            width: 24,
                            child: Text('$rank',
                              style: TextStyle(
                                color: rank == 1
                                    ? const Color(0xFFFFD166)
                                    : rank == 2
                                        ? const Color(
                                            0xFFB0B0C8)
                                        : rank == 3
                                            ? const Color(
                                                0xFFCD7C4A)
                                            : const Color(
                                                0xFF5A5A78),
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              )),
                          ),
                          const SizedBox(width: 8),

                          // Club Icon
                          Container(
                            width: 44, height: 44,
                            decoration: BoxDecoration(
                              color: (club['color'] as Color)
                                  .withValues(alpha: 0.15),
                              borderRadius:
                                  BorderRadius.circular(14),
                            ),
                            child: Icon(
                              club['icon'] as IconData,
                              color: club['color'] as Color,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),

                          // Club Info
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(club['name'] as String,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight:
                                        FontWeight.w600,
                                  )),
                                const SizedBox(height: 3),
                                Text(
                                  '${club['members']} members',
                                  style: const TextStyle(
                                      color:
                                          Color(0xFF9898B8),
                                      fontSize: 12)),
                              ],
                            ),
                          ),

                          // Join Button
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                club['joined'] = !(club[
                                    'joined'] as bool);
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets
                                  .symmetric(
                                  horizontal: 14,
                                  vertical: 7),
                              decoration: BoxDecoration(
                                color:
                                    (club['joined'] as bool)
                                        ? const Color(
                                                0xFF6C63FF)
                                            .withValues(
                                                alpha: 0.2)
                                        : const Color(
                                            0xFF6C63FF),
                                borderRadius:
                                    BorderRadius.circular(20),
                                border: Border.all(
                                    color: const Color(
                                        0xFF6C63FF)),
                              ),
                              child: Text(
                                (club['joined'] as bool)
                                    ? 'Joined'
                                    : '+ Join',
                                style: TextStyle(
                                  color:
                                      (club['joined'] as bool)
                                          ? const Color(
                                              0xFF6C63FF)
                                          : Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String value, String label,
      IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
            vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E2A),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF2E2E42)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value,
                  style: TextStyle(
                      color: color,
                      fontSize: 16,
                      fontWeight: FontWeight.w700)),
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
}