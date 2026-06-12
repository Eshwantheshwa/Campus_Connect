import 'package:flutter/material.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  final List<Map<String, dynamic>> _users = const [
    {
      'name': 'Arjun Kumar',
      'dept': 'Computer Science',
      'points': 1240,
      'rank': 1,
      'color': Color(0xFF6C63FF),
    },
    {
      'name': 'Priya Raj',
      'dept': 'Electronics',
      'points': 1180,
      'rank': 2,
      'color': Color(0xFFFF6B6B),
    },
    {
      'name': 'Sanjay Kumar',
      'dept': 'Information Tech',
      'points': 1050,
      'rank': 3,
      'color': Color(0xFF43E8A0),
    },
    {
      'name': 'Meena S',
      'dept': 'Mechanical',
      'points': 980,
      'rank': 4,
      'color': Color(0xFFFFD166),
    },
    {
      'name': 'Rahul P',
      'dept': 'Computer Science',
      'points': 920,
      'rank': 5,
      'color': Color(0xFF6C63FF),
    },
    {
      'name': 'Divya M',
      'dept': 'Civil Engineering',
      'points': 870,
      'rank': 6,
      'color': Color(0xFFFF6B6B),
    },
    {
      'name': 'Karthik R',
      'dept': 'Electronics',
      'points': 820,
      'rank': 7,
      'color': Color(0xFF43E8A0),
    },
  ];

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
        title: const Text('Campus Leaderboard',
          style: TextStyle(color: Colors.white,
              fontSize: 18, fontWeight: FontWeight.w600)),
      ),
      body: Column(
        children: [
          // Top 3 Podium
          Padding(
            padding: const EdgeInsets.all(20),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2D2A5E), Color(0xFF1A3A5C)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFF2E2E42)),
              ),
              child: Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // 2nd place
                  _buildPodiumItem(_users[1], 2, 80),
                  // 1st place
                  _buildPodiumItem(_users[0], 1, 100),
                  // 3rd place
                  _buildPodiumItem(_users[2], 3, 60),
                ],
              ),
            ),
          ),

          // Rest of leaderboard
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _users.length - 3,
              itemBuilder: (context, index) {
                final user = _users[index + 3];
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E2A),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: const Color(0xFF2E2E42)),
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 28,
                        child: Text(
                          '#${user['rank']}',
                          style: const TextStyle(
                            color: Color(0xFF5A5A78),
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(
                          color: (user['color'] as Color)
                              .withValues(alpha: 0.2),
                          borderRadius:
                              BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(
                            (user['name'] as String)
                                .substring(0, 2)
                                .toUpperCase(),
                            style: TextStyle(
                              color: user['color'] as Color,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(user['name'] as String,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              )),
                            Text(user['dept'] as String,
                              style: const TextStyle(
                                color: Color(0xFF9898B8),
                                fontSize: 11,
                              )),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: const Color(0xFF6C63FF)
                              .withValues(alpha: 0.15),
                          borderRadius:
                              BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${user['points']} pts',
                          style: const TextStyle(
                            color: Color(0xFF6C63FF),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPodiumItem(
      Map<String, dynamic> user, int rank, double height) {
    final colors = {
      1: const Color(0xFFFFD166),
      2: const Color(0xFFB0B0C8),
      3: const Color(0xFFCD7C4A),
    };
    return Column(
      children: [
        Container(
          width: 52, height: 52,
          decoration: BoxDecoration(
            color: (user['color'] as Color).withValues(alpha: 0.2),
            shape: BoxShape.circle,
            border: Border.all(
              color: colors[rank]!,
              width: 2,
            ),
          ),
          child: Center(
            child: Text(
              (user['name'] as String).substring(0, 2).toUpperCase(),
              style: TextStyle(
                color: user['color'] as Color,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          (user['name'] as String).split(' ')[0],
          style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600),
        ),
        Text('${user['points']} pts',
          style: TextStyle(
              color: colors[rank]!,
              fontSize: 10,
              fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Container(
          width: 60,
          height: height,
          decoration: BoxDecoration(
            color: colors[rank]!.withValues(alpha: 0.2),
            borderRadius: const BorderRadius.vertical(
                top: Radius.circular(8)),
            border: Border.all(
                color: colors[rank]!.withValues(alpha: 0.4)),
          ),
          child: Center(
            child: Text('$rank',
              style: TextStyle(
                  color: colors[rank]!,
                  fontSize: 20,
                  fontWeight: FontWeight.w700)),
          ),
        ),
      ],
    );
  }
}