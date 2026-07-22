import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Color _getColorForRank(int rank) {
    if (rank == 1) return const Color(0xFFFFD166);
    if (rank == 2) return const Color(0xFFB0B0C8);
    if (rank == 3) return const Color(0xFFCD7C4A);
    if (rank % 2 == 0) return const Color(0xFF6C63FF);
    return const Color(0xFFFF6B6B);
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
        title: const Text('Campus Leaderboard',
          style: TextStyle(color: Colors.white,
              fontSize: 18, fontWeight: FontWeight.w600)),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _db.collection('users')
                   .where('role', isNotEqualTo: 'organizer')
                   .orderBy('points', descending: true)
                   .limit(20)
                   .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF6C63FF)));
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Error loading leaderboard', style: TextStyle(color: Color(0xFFFF6B6B))));
          }
          
          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(
              child: Text('No users found in database.', 
                  style: TextStyle(color: Color(0xFF9898B8), fontSize: 14)),
            );
          }

          final usersList = docs.map((doc) => doc.data() as Map<String, dynamic>).toList();

          return Column(
            children: [
              // Top 3 Podium
              if (usersList.isNotEmpty)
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
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        // 2nd place
                        if (usersList.length > 1) _buildPodiumItem(usersList[1], 2, 80),
                        if (usersList.length == 1) const SizedBox(width: 52), // placeholder
                        // 1st place
                        _buildPodiumItem(usersList[0], 1, 100),
                        // 3rd place
                        if (usersList.length > 2) _buildPodiumItem(usersList[2], 3, 60),
                        if (usersList.length <= 2) const SizedBox(width: 52), // placeholder
                      ],
                    ),
                  ),
                ),

              // Rest of leaderboard
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: usersList.length > 3 ? usersList.length - 3 : 0,
                  itemBuilder: (context, index) {
                    final user = usersList[index + 3];
                    final rank = index + 4;
                    final userColor = _getColorForRank(rank);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E1E2A),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFF2E2E42)),
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 28,
                            child: Text(
                              '#$rank',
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
                              color: userColor.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Text(
                                (user['name'] as String? ?? '?').substring(0, 1).toUpperCase(),
                                style: TextStyle(
                                  color: userColor,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(user['name'] ?? 'Unknown',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  )),
                                Text(user['department'] ?? 'Department',
                                  style: const TextStyle(
                                    color: Color(0xFF9898B8),
                                    fontSize: 11,
                                  )),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: const Color(0xFF6C63FF).withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${user['points'] ?? 0} pts',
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
          );
        },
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
    final userColor = _getColorForRank(rank);
    final userName = user['name'] as String? ?? 'User';

    return Column(
      children: [
        Container(
          width: 52, height: 52,
          decoration: BoxDecoration(
            color: userColor.withValues(alpha: 0.2),
            shape: BoxShape.circle,
            border: Border.all(
              color: colors[rank]!,
              width: 2,
            ),
          ),
          child: Center(
            child: Text(
              userName.substring(0, 1).toUpperCase(),
              style: TextStyle(
                color: userColor,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          userName.split(' ')[0],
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