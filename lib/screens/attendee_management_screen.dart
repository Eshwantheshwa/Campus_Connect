import 'package:flutter/material.dart';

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

  final List<Map<String, dynamic>> _attendees = [
    {
      'name': 'Arjun Kumar',
      'dept': 'CS',
      'team': 'ByteForce',
      'status': 'Checked In',
      'statusColor': Color(0xFF43E8A0),
      'color': Color(0xFF6C63FF),
    },
    {
      'name': 'Priya Raj',
      'dept': 'ECE',
      'team': 'DataKings',
      'status': 'Pending',
      'statusColor': Color(0xFFFFD166),
      'color': Color(0xFFFF6B6B),
    },
    {
      'name': 'Sanjay K',
      'dept': 'IT',
      'team': 'CloudBurst',
      'status': 'Checked In',
      'statusColor': Color(0xFF43E8A0),
      'color': Color(0xFF43E8A0),
    },
    {
      'name': 'Meena S',
      'dept': 'Mech',
      'team': 'RoboTeam',
      'status': 'Absent',
      'statusColor': Color(0xFFFF6B6B),
      'color': Color(0xFFFFD166),
    },
    {
      'name': 'Rahul P',
      'dept': 'CS',
      'team': 'DevHawks',
      'status': 'Pending',
      'statusColor': Color(0xFFFFD166),
      'color': Color(0xFF6C63FF),
    },
  ];

  List<Map<String, dynamic>> get _filtered {
    if (_searchController.text.isEmpty) return _attendees;
    return _attendees.where((a) => (a['name'] as String)
        .toLowerCase()
        .contains(_searchController.text.toLowerCase()))
        .toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final checkedIn = _attendees
        .where((a) => a['status'] == 'Checked In')
        .length;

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
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Stats
                Row(
                  children: [
                    _buildStatCard(
                        '${_attendees.length}',
                        'Total',
                        const Color(0xFF6C63FF)),
                    const SizedBox(width: 10),
                    _buildStatCard(
                        '$checkedIn',
                        'Checked In',
                        const Color(0xFF43E8A0)),
                    const SizedBox(width: 10),
                    _buildStatCard(
                        '${_attendees.length - checkedIn}',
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
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(
                  horizontal: 20),
              itemCount: _filtered.length,
              itemBuilder: (context, index) {
                final attendee = _filtered[index];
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
                          color: (attendee['color'] as Color)
                              .withValues(alpha: 0.2),
                          borderRadius:
                              BorderRadius.circular(14),
                        ),
                        child: Center(
                          child: Text(
                            (attendee['name'] as String)
                                .substring(0, 2)
                                .toUpperCase(),
                            style: TextStyle(
                              color:
                                  attendee['color'] as Color,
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
                              attendee['name'] as String,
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
                        onTap: () {
                          setState(() {
                            attendee['status'] = 'Checked In';
                            attendee['statusColor'] =
                                const Color(0xFF43E8A0);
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