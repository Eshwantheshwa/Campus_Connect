import 'package:flutter/material.dart';

class LiveUpdatesScreen extends StatefulWidget {
  final Map<String, dynamic> event;
  const LiveUpdatesScreen({super.key, required this.event});

  @override
  State<LiveUpdatesScreen> createState() =>
      _LiveUpdatesScreenState();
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
      'title': 'Coding Phase 1',
      'time': '10:00 AM – 2:30 PM',
      'status': 'current',
      'description': 'Teams work on their projects',
    },
    {
      'title': 'Mentor Review',
      'time': '3:00 PM',
      'status': 'upcoming',
      'description': 'Industry mentors review progress',
    },
    {
      'title': 'Coding Phase 2',
      'time': '4:00 PM – 8:00 PM',
      'status': 'upcoming',
      'description': 'Final development sprint',
    },
    {
      'title': 'Presentations',
      'time': '8:30 PM',
      'status': 'upcoming',
      'description': 'Teams present their solutions',
    },
    {
      'title': 'Awards Ceremony',
      'time': '9:30 PM',
      'status': 'upcoming',
      'description': 'Winners announced and prizes given',
    },
  ];

  final List<Map<String, dynamic>> _announcements = [
    {
      'message': 'Venue change: Room shifted to Hall B',
      'time': '2:15 PM',
      'type': 'warning',
    },
    {
      'message': 'Snacks available at the cafeteria',
      'time': '1:30 PM',
      'type': 'info',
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
        title: Row(
          children: [
            const Text('Live Updates',
              style: TextStyle(color: Colors.white,
                  fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFFF6B6B),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                children: [
                  Icon(Icons.circle,
                      color: Colors.white, size: 6),
                  SizedBox(width: 4),
                  Text('LIVE',
                    style: TextStyle(color: Colors.white,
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
              widget.event['title'] as String? ?? 'Event',
              style: const TextStyle(
                  color: Color(0xFF9898B8), fontSize: 13),
            ),
            const SizedBox(height: 20),

            // Announcements
            if (_announcements.isNotEmpty) ...[
              const Text('Announcements',
                style: TextStyle(color: Colors.white,
                    fontSize: 14, fontWeight: FontWeight.w600)),
              const SizedBox(height: 10),
              ..._announcements.map((ann) {
                final isWarning = ann['type'] == 'warning';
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
                        child: Text(
                          ann['message'] as String,
                          style: TextStyle(
                            color: isWarning
                                ? const Color(0xFFFFD166)
                                : const Color(0xFF6C63FF),
                            fontSize: 12,
                          ),
                        ),
                      ),
                      Text(ann['time'] as String,
                        style: const TextStyle(
                            color: Color(0xFF5A5A78),
                            fontSize: 10)),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 20),
            ],

            // Timeline
            const Text('Event Timeline',
              style: TextStyle(color: Colors.white,
                  fontSize: 14, fontWeight: FontWeight.w600)),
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
                          width: 2, height: 50,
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
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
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
                                color: Color(0xFF5A5A78),
                                fontSize: 11)),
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