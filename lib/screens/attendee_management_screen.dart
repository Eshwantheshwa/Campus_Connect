import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AttendeeManagementScreen extends StatefulWidget {
  final Map<String, dynamic> event;
  const AttendeeManagementScreen({
    super.key,
    required this.event,
  });

  @override
  State<AttendeeManagementScreen> createState() =>
      _AttendeeManagementScreenState();
}

class _AttendeeManagementScreenState
    extends State<AttendeeManagementScreen> {
  final _searchController = TextEditingController();

  final List<Color> _colors = const [
    Color(0xFF6C63FF),
    Color(0xFFFF6B6B),
    Color(0xFF43E8A0),
    Color(0xFFFFD166),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final eventId = widget.event['id'] ?? '';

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
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Attendees',
              style: TextStyle(color: Colors.white,
                  fontSize: 16, fontWeight: FontWeight.w600)),
            Text(
              widget.event['title'] as String? ?? 'Event',
              style: const TextStyle(
                  color: Color(0xFF9898B8), fontSize: 11),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.download_rounded,
                color: Color(0xFF6C63FF)),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('List exported!'),
                  backgroundColor: Color(0xFF43E8A0),
                ),
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('registrations')
            .where('eventId', isEqualTo: eventId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF6C63FF),
              ),
            );
          }

          final docs = snapshot.data?.docs ?? [];
          final allAttendees = docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final isPresent = data['isPresent'] as bool? ?? false;
            return {
              'id': doc.id,
              'name': data['userName'] ?? data['teamName'] ?? 'Attendee',
              'dept': data['userDept'] ?? 'CS',
              'team': data['teamName'] ?? 'No Team',
              'status': isPresent ? 'Checked In' : 'Pending',
              'statusColor': isPresent ? const Color(0xFF43E8A0) : const Color(0xFFFFD166),
              'isPresent': isPresent,
            };
          }).toList();

          final query = _searchController.text.toLowerCase();
          final filtered = allAttendees.where((a) {
            return query.isEmpty ||
                (a['name'] as String).toLowerCase().contains(query) ||
                (a['team'] as String).toLowerCase().contains(query);
          }).toList();

          final checkedIn = allAttendees.where((a) => a['isPresent'] == true).length;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Stats
                    Row(
                      children: [
                        _buildStatCard(
                            '${allAttendees.length}',
                            'Total',
                            const Color(0xFF6C63FF)),
                        const SizedBox(width: 10),
                        _buildStatCard(
                            '$checkedIn',
                            'Checked In',
                            const Color(0xFF43E8A0)),
                        const SizedBox(width: 10),
                        _buildStatCard(
                            '${allAttendees.length - checkedIn}',
                            'Pending',
                            const Color(0xFFFFD166)),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Search
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E1E2A),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color: const Color(0xFF2E2E42)),
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (_) => setState(() {}),
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          hintText: 'Search attendee...',
                          hintStyle: TextStyle(
                              color: Color(0xFF5A5A78)),
                          prefixIcon: Icon(Icons.search_rounded,
                              color: Color(0xFF5A5A78)),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                              vertical: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Attendee List
              Expanded(
                child: filtered.isEmpty
                    ? const Center(
                        child: Text(
                          'No attendees found',
                          style: TextStyle(color: Color(0xFF5A5A78)),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final attendee = filtered[index];
                          final name = attendee['name'] as String;
                          final color = _colors[name.hashCode % _colors.length];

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
                                Container(
                                  width: 44, height: 44,
                                  decoration: BoxDecoration(
                                    color: color.withValues(alpha: 0.2),
                                    borderRadius:
                                        BorderRadius.circular(14),
                                  ),
                                  child: Center(
                                    child: Text(
                                      name.length >= 2
                                          ? name.substring(0, 2).toUpperCase()
                                          : name.toUpperCase(),
                                      style: TextStyle(
                                        color: color,
                                        fontSize: 14,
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
                                      Text(
                                        name,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        '${attendee['dept']} • ${attendee['team']}',
                                        style: const TextStyle(
                                            color: Color(0xFF9898B8),
                                            fontSize: 11),
                                      ),
                                    ],
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () async {
                                    final isPresent = attendee['isPresent'] as bool;
                                    await FirebaseFirestore.instance
                                        .collection('registrations')
                                        .doc(attendee['id'] as String)
                                        .update({
                                      'isPresent': !isPresent,
                                    });
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: (attendee['statusColor']
                                              as Color)
                                          .withValues(alpha: 0.15),
                                      borderRadius:
                                          BorderRadius.circular(20),
                                      border: Border.all(
                                        color: (attendee['statusColor']
                                                as Color)
                                            .withValues(alpha: 0.3),
                                      ),
                                    ),
                                    child: Text(
                                      attendee['status'] as String,
                                      style: TextStyle(
                                        color: attendee['statusColor']
                                            as Color,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                      ),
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

  Widget _buildStatCard(
      String value, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E2A),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF2E2E42)),
        ),
        child: Column(
          children: [
            Text(value,
              style: TextStyle(
                  color: color,
                  fontSize: 18,
                  fontWeight: FontWeight.w700)),
            Text(label,
              style: const TextStyle(
                  color: Color(0xFF5A5A78), fontSize: 10)),
          ],
        ),
      ),
    );
  }
}