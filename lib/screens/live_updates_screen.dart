import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LiveUpdatesScreen extends StatefulWidget {
  final Map<String, dynamic> event;
  const LiveUpdatesScreen({super.key, required this.event});

  @override
  State<LiveUpdatesScreen> createState() => _LiveUpdatesScreenState();
}

class _LiveUpdatesScreenState extends State<LiveUpdatesScreen> {
  final List<Map<String, dynamic>> _timeline = [
    {
      'title': 'Opening Ceremony',
      'time': '9:00 AM',
      'status': 'completed',
      'description': 'Welcome speech and introduction',
    },
    {
      'title': 'Main Event Phase',
      'time': '10:00 AM – 2:30 PM',
      'status': 'current',
      'description': 'Main event activities and sessions',
    },
    {
      'title': 'Review & Evaluation',
      'time': '3:00 PM',
      'status': 'upcoming',
      'description': 'Judges and mentors review progress',
    },
    {
      'title': 'Closing & Awards',
      'time': '5:00 PM',
      'status': 'upcoming',
      'description': 'Winners announced and certificates distributed',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final eventId = widget.event['id'] as String? ?? '';
    final eventTitle = widget.event['title'] as String? ?? 'Event';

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
        title: Row(
          children: [
            const Text('Live Updates',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600)),
            const SizedBox(width: 10),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFFF6B6B),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                children: [
                  Icon(Icons.circle, color: Colors.white, size: 6),
                  SizedBox(width: 4),
                  Text('LIVE',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Event name
            Text(
              eventTitle,
              style: const TextStyle(color: Color(0xFF9898B8), fontSize: 13),
            ),
            const SizedBox(height: 20),

            // Real-time Announcements Stream from Firestore
            const Text('Announcements',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),

            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('announcements')
                  .where('eventId', isEqualTo: eventId)
                  .snapshots(),
              builder: (context, snapshot) {
                final docs = snapshot.data?.docs ?? [];
                if (docs.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E2A),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF2E2E42)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.info_outline_rounded,
                            color: Color(0xFF5A5A78), size: 16),
                        SizedBox(width: 8),
                        Text(
                          'No announcements published yet',
                          style: TextStyle(
                              color: Color(0xFF5A5A78), fontSize: 12),
                        ),
                      ],
                    ),
                  );
                }

                return Column(
                  children: docs.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    final isWarning = data['type'] == 'warning';
                    final subject = data['subject'] as String? ?? '';
                    final message = data['message'] as String? ?? '';
                    final time = data['time'] as String? ?? 'Just now';

                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: (isWarning
                                ? const Color(0xFFFFD166)
                                : const Color(0xFF6C63FF))
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: (isWarning
                                  ? const Color(0xFFFFD166)
                                  : const Color(0xFF6C63FF))
                              .withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isWarning
                                ? Icons.warning_amber_rounded
                                : Icons.info_outline_rounded,
                            color: isWarning
                                ? const Color(0xFFFFD166)
                                : const Color(0xFF6C63FF),
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (subject.isNotEmpty)
                                  Text(
                                    subject,
                                    style: TextStyle(
                                      color: isWarning
                                          ? const Color(0xFFFFD166)
                                          : const Color(0xFF6C63FF),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                Text(
                                  message,
                                  style: TextStyle(
                                    color: isWarning
                                        ? const Color(0xFFFFD166)
                                        : const Color(0xFF6C63FF),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(time,
                              style: const TextStyle(
                                  color: Color(0xFF5A5A78), fontSize: 10)),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),

            const SizedBox(height: 24),

            // Timeline
            const Text('Event Timeline',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),

            ..._timeline.asMap().entries.map((entry) {
              final index = entry.key;
              final step = entry.value;
              final isLast = index == _timeline.length - 1;
              final status = step['status'] as String;

              Color stepColor;
              IconData stepIcon;
              if (status == 'completed') {
                stepColor = const Color(0xFF43E8A0);
                stepIcon = Icons.check_circle_rounded;
              } else if (status == 'current') {
                stepColor = const Color(0xFF6C63FF);
                stepIcon = Icons.radio_button_checked_rounded;
              } else {
                stepColor = const Color(0xFF2E2E42);
                stepIcon = Icons.radio_button_unchecked_rounded;
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      Icon(stepIcon, color: stepColor, size: 22),
                      if (!isLast)
                        Container(
                          width: 2,
                          height: 50,
                          color: status == 'completed'
                              ? const Color(0xFF43E8A0)
                              : const Color(0xFF2E2E42),
                        ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(step['title'] as String,
                              style: TextStyle(
                                color: status == 'upcoming'
                                    ? const Color(0xFF9898B8)
                                    : Colors.white,
                                fontSize: 14,
                                fontWeight: status == 'current'
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              )),
                          const SizedBox(height: 3),
                          Text(step['time'] as String,
                              style: TextStyle(
                                color: status == 'current'
                                    ? stepColor
                                    : const Color(0xFF5A5A78),
                                fontSize: 11,
                              )),
                          const SizedBox(height: 3),
                          Text(step['description'] as String,
                              style: const TextStyle(
                                  color: Color(0xFF5A5A78), fontSize: 11)),
                          const SizedBox(height: 8),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}