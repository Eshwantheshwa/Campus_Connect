import 'package:flutter/material.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final List<Map<String, dynamic>> _todayNotifs = [
    {
      'title': 'Hackathon starts in 2 hours!',
      'subtitle': '3:00 PM • CampusConnect',
      'icon': Icons.rocket_launch_rounded,
      'color': Color(0xFF6C63FF),
      'isRead': false,
    },
    {
      'title': 'Your team was approved',
      'subtitle': '1:30 PM • Event System',
      'icon': Icons.check_circle_rounded,
      'color': Color(0xFF43E8A0),
      'isRead': false,
    },
    {
      'title': 'Registration closing soon!',
      'subtitle': '11:00 AM • Photography Workshop',
      'icon': Icons.timer_rounded,
      'color': Color(0xFFFFD166),
      'isRead': false,
    },
  ];

  final List<Map<String, dynamic>> _yesterdayNotifs = [
    {
      'title': 'New event: Photography Workshop',
      'subtitle': 'Yesterday • Event Updates',
      'icon': Icons.camera_alt_rounded,
      'color': Color(0xFFFF6B6B),
      'isRead': true,
    },
    {
      'title': 'Registration deadline reminder',
      'subtitle': 'Yesterday • Tech Talk',
      'icon': Icons.notifications_rounded,
      'color': Color(0xFF6C63FF),
      'isRead': true,
    },
    {
      'title': 'Cultural Night tickets available',
      'subtitle': 'Yesterday • Drama Club',
      'icon': Icons.theater_comedy_rounded,
      'color': Color(0xFFFFD166),
      'isRead': true,
    },
  ];

  void _markAllRead() {
    setState(() {
      for (var notif in _todayNotifs) {
        notif['isRead'] = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F13),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios_rounded,
                          color: Color(0xFF9898B8),
                          size: 20,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Text(
                        'Notifications',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  ),
                  TextButton(
                    onPressed: _markAllRead,
                    child: const Text(
                      'Mark all read',
                      style: TextStyle(
                        color: Color(0xFF6C63FF),
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Unread count
            if (_todayNotifs.any((n) => n['isRead'] == false))
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6C63FF).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFF6C63FF).withValues(alpha: 0.2),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.notifications_active_rounded,
                        color: Color(0xFF6C63FF),
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${_todayNotifs.where((n) => n['isRead'] == false).length} unread notifications',
                        style: const TextStyle(
                          color: Color(0xFF6C63FF),
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 16),

            // Notification List
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  // Today Section
                  _buildSectionLabel('Today'),
                  ..._todayNotifs.map(
                    (notif) => _buildNotifCard(notif),
                  ),

                  const SizedBox(height: 8),

                  // Yesterday Section
                  _buildSectionLabel('Yesterday'),
                  ..._yesterdayNotifs.map(
                    (notif) => _buildNotifCard(notif),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 4),
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF5A5A78),
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildNotifCard(Map<String, dynamic> notif) {
    final isRead = notif['isRead'] as bool;
    return GestureDetector(
      onTap: () {
        setState(() => notif['isRead'] = true);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isRead
              ? const Color(0xFF1E1E2A)
              : const Color(0xFF6C63FF).withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isRead
                ? const Color(0xFF2E2E42)
                : const Color(0xFF6C63FF).withValues(alpha: 0.2),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: (notif['color'] as Color).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                notif['icon'] as IconData,
                color: notif['color'] as Color,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notif['title'] as String,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: isRead
                          ? FontWeight.w400
                          : FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notif['subtitle'] as String,
                    style: const TextStyle(
                      color: Color(0xFF5A5A78),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            if (!isRead)
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Color(0xFF6C63FF),
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}