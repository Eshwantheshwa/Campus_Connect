import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ClubDetailScreen extends StatefulWidget {
  final Map<String, dynamic> club;
  const ClubDetailScreen({super.key, required this.club});

  @override
  State<ClubDetailScreen> createState() =>
      _ClubDetailScreenState();
}

class _ClubDetailScreenState extends State<ClubDetailScreen> {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  bool _isJoined = false;


  final List<Map<String, dynamic>> _members = [
    {'name': 'Arjun Kumar', 'role': 'President',
        'color': Color(0xFF6C63FF)},
    {'name': 'Priya Raj', 'role': 'Vice President',
        'color': Color(0xFFFF6B6B)},
    {'name': 'Sanjay K', 'role': 'Secretary',
        'color': Color(0xFF43E8A0)},
    {'name': 'Meena S', 'role': 'Member',
        'color': Color(0xFFFFD166)},
  ];

  @override
  Widget build(BuildContext context) {
    final color =
        widget.club['color'] as Color? ??
            const Color(0xFF6C63FF);

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F13),
      body: CustomScrollView(
        slivers: [
          // Header
          SliverToBoxAdapter(
            child: Stack(
              children: [
                Container(
                  height: 180,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        color.withValues(alpha: 0.3),
                        const Color(0xFF1A3A5C),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      widget.club['icon'] as IconData? ??
                          Icons.groups_rounded,
                      size: 72, color: color,
                    ),
                  ),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: IconButton(
                      icon: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.black
                              .withValues(alpha: 0.4),
                          borderRadius:
                              BorderRadius.circular(12),
                        ),
                        child: const Icon(
                            Icons.arrow_back_ios_rounded,
                            color: Colors.white, size: 18),
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),
              ],
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.club['name'] as String? ??
                                'Club',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '${widget.club['members'] ?? 0} members',
                            style: const TextStyle(
                                color: Color(0xFF9898B8),
                                fontSize: 13),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () => setState(
                            () => _isJoined = !_isJoined),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 10),
                          decoration: BoxDecoration(
                            color: _isJoined
                                ? color.withValues(alpha: 0.2)
                                : color,
                            borderRadius:
                                BorderRadius.circular(20),
                            border: Border.all(color: color),
                          ),
                          child: Text(
                            _isJoined ? 'Joined' : '+ Join',
                            style: TextStyle(
                              color: _isJoined
                                  ? color
                                  : Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Description
                  const Text(
                    'A vibrant community of students passionate about technology and innovation. We organize hackathons, workshops, and tech talks throughout the year.',
                    style: TextStyle(
                        color: Color(0xFF9898B8),
                        fontSize: 13, height: 1.6),
                  ),
                  const SizedBox(height: 24),

                  // Stats
                  Row(
                    children: [
                      _buildStat('${widget.club['members'] ?? 0}',
                          'Members', color),
                      const SizedBox(width: 12),
                      _buildStat('12', 'Events', color),
                      const SizedBox(width: 12),
                      _buildStat('4.8', 'Rating', color),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Upcoming Events
                  const Text('Upcoming Events',
                    style: TextStyle(color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  StreamBuilder<QuerySnapshot>(
                    stream: _db.collection('events').limit(5).snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator(color: Color(0xFF6C63FF)));
                      }
                      final events = snapshot.data?.docs ?? [];
                      if (events.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 10),
                          child: Text('No upcoming events found.', 
                              style: TextStyle(color: Color(0xFF9898B8), fontSize: 13)),
                        );
                      }
                      
                      return Column(
                        children: events.map((doc) {
                          final event = doc.data() as Map<String, dynamic>;
                          Color evColor = const Color(0xFF6C63FF);
                          try {
                            if (event['color'] != null) {
                              evColor = Color(int.parse((event['color'] as String).replaceFirst('#', '0xFF')));
                            }
                          } catch (_) {}
                          
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E1E2A),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color: const Color(0xFF2E2E42)),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 4, height: 36,
                                  decoration: BoxDecoration(
                                    color: evColor,
                                    borderRadius:
                                        BorderRadius.circular(4),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    event['title'] as String? ?? 'Event',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                Text(event['date'] as String? ?? '',
                                  style: const TextStyle(
                                      color: Color(0xFF9898B8),
                                      fontSize: 12)),
                              ],
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                  const SizedBox(height: 24),

                  // Members
                  const Text('Members',
                    style: TextStyle(color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  ..._members.map((member) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        Container(
                          width: 40, height: 40,
                          decoration: BoxDecoration(
                            color: (member['color'] as Color)
                                .withValues(alpha: 0.2),
                            borderRadius:
                                BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              (member['name'] as String)
                                  .substring(0, 2)
                                  .toUpperCase(),
                              style: TextStyle(
                                color:
                                    member['color'] as Color,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            member['name'] as String,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w500),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF6C63FF)
                                .withValues(alpha: 0.15),
                            borderRadius:
                                BorderRadius.circular(20),
                          ),
                          child: Text(
                            member['role'] as String,
                            style: const TextStyle(
                              color: Color(0xFF6C63FF),
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStat(
      String value, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E2A),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF2E2E42)),
        ),
        child: Column(
          children: [
            Text(value,
              style: TextStyle(
                  color: color,
                  fontSize: 18,
                  fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(label,
              style: const TextStyle(
                  color: Color(0xFF5A5A78), fontSize: 11)),
          ],
        ),
      ),
    );
  }
}