import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import 'club_detail_screen.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
  }

  IconData _getIconForString(String? iconName) {
    switch (iconName) {
      case 'computer': return Icons.computer_rounded;
      case 'theater': return Icons.theater_comedy_rounded;
      case 'sports': return Icons.sports_soccer_rounded;
      case 'camera': return Icons.camera_alt_rounded;
      case 'music': return Icons.music_note_rounded;
      case 'rocket': return Icons.rocket_launch_rounded;
      default: return Icons.groups_rounded;
    }
  }

  Color _getColorForString(String? colorString) {
    try {
      if (colorString != null && colorString.isNotEmpty) {
        return Color(int.parse(colorString.replaceFirst('#', '0xFF')));
      }
    } catch (_) {}
    return const Color(0xFF6C63FF);
  }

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
                  StreamBuilder<QuerySnapshot>(
                    stream: _db.collection('clubs').snapshots(),
                    builder: (context, clubSnap) {
                      int totalClubs = 0;
                      int totalMembers = 0;
                      if (clubSnap.hasData) {
                        totalClubs = clubSnap.data!.docs.length;
                        for (var doc in clubSnap.data!.docs) {
                          final data = doc.data() as Map<String, dynamic>;
                          totalMembers += (data['members'] as num?)?.toInt() ?? 0;
                        }
                      }
                      return StreamBuilder<QuerySnapshot>(
                        stream: _db.collection('events').snapshots(),
                        builder: (context, eventSnap) {
                          int totalEvents = 0;
                          if (eventSnap.hasData) {
                            totalEvents = eventSnap.data!.docs.length;
                          }
                          String memberStr = totalMembers >= 1000 
                              ? '${(totalMembers / 1000).toStringAsFixed(1)}k' 
                              : '$totalMembers';
                              
                          return Row(
                            children: [
                              _buildStatCard('$totalClubs', 'Clubs',
                                  Icons.groups_rounded,
                                  const Color(0xFF6C63FF)),
                              const SizedBox(width: 12),
                              _buildStatCard(memberStr, 'Members',
                                  Icons.people_rounded,
                                  const Color(0xFF43E8A0)),
                              const SizedBox(width: 12),
                              _buildStatCard('$totalEvents', 'Events',
                                  Icons.event_rounded,
                                  const Color(0xFFFFD166)),
                            ],
                          );
                        },
                      );
                    },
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
              child: StreamBuilder<QuerySnapshot>(
                stream: _db.collection('clubs').orderBy('members', descending: true).snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator(color: Color(0xFF6C63FF)));
                  }
                  if (snapshot.hasError) {
                    return const Center(child: Text('Error loading clubs', style: TextStyle(color: Color(0xFFFF6B6B))));
                  }
                  
                  final clubs = snapshot.data?.docs ?? [];
                  if (clubs.isEmpty) {
                    return const Center(
                      child: Text('No clubs found in database.', 
                          style: TextStyle(color: Color(0xFF9898B8), fontSize: 14)),
                    );
                  }

                  final currentUserUid = context.read<AuthService>().currentUser?.uid ?? '';

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: clubs.length,
                    itemBuilder: (context, index) {
                      final doc = clubs[index];
                      final data = doc.data() as Map<String, dynamic>;
                      
                      final rank = index + 1;
                      final memberUids = List<String>.from(data['memberUids'] ?? []);
                      final isJoined = memberUids.contains(currentUserUid);
                      final clubColor = _getColorForString(data['color']);
                      final clubIcon = _getIconForString(data['icon']);

                      return GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ClubDetailScreen(
                              club: {
                                'id': doc.id,
                                ...data,
                                'color': clubColor,
                                'icon': clubIcon,
                                'rank': rank,
                              }
                            ),
                          ),
                        ),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E1E2A),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFF2E2E42)),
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
                                            ? const Color(0xFFB0B0C8)
                                            : rank == 3
                                                ? const Color(0xFFCD7C4A)
                                                : const Color(0xFF5A5A78),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  )),
                              ),
                              const SizedBox(width: 8),

                              // Club Icon
                              Container(
                                width: 44, height: 44,
                                decoration: BoxDecoration(
                                  color: clubColor.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(clubIcon, color: clubColor, size: 22),
                              ),
                              const SizedBox(width: 12),

                              // Club Info
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(data['name'] ?? 'Unknown Club',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      )),
                                    const SizedBox(height: 3),
                                    Text(
                                      '${data['members'] ?? 0} members',
                                      style: const TextStyle(
                                          color: Color(0xFF9898B8),
                                          fontSize: 12)),
                                  ],
                                ),
                              ),

                              // Join Button
                              GestureDetector(
                                onTap: () async {
                                  if (currentUserUid.isEmpty) return;
                                  final docRef = _db.collection('clubs').doc(doc.id);
                                  if (isJoined) {
                                    await docRef.update({
                                      'memberUids': FieldValue.arrayRemove([currentUserUid]),
                                      'members': FieldValue.increment(-1),
                                    });
                                  } else {
                                    await docRef.update({
                                      'memberUids': FieldValue.arrayUnion([currentUserUid]),
                                      'members': FieldValue.increment(1),
                                    });
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                                  decoration: BoxDecoration(
                                    color: isJoined
                                        ? const Color(0xFF6C63FF).withValues(alpha: 0.2)
                                        : const Color(0xFF6C63FF),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: const Color(0xFF6C63FF)),
                                  ),
                                  child: Text(
                                    isJoined ? 'Joined' : '+ Join',
                                    style: TextStyle(
                                      color: isJoined
                                          ? const Color(0xFF6C63FF)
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