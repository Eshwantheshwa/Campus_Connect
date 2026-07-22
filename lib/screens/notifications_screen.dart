import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final Set<String> _readNotifIds = {};
  List<Map<String, dynamic>> _currentNotifs = [];

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month && date.day == now.day;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F13),
      body: SafeArea(
        child: StreamBuilder<QuerySnapshot>(
          stream: Firebase.apps.isNotEmpty
              ? FirebaseFirestore.instance
                  .collection('announcements')
                  .orderBy('createdAt', descending: true)
                  .snapshots()
              : const Stream<QuerySnapshot<Map<String, dynamic>>>.empty(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(
                  color: Color(0xFF6C63FF),
                ),
              );
            }

            final docs = snapshot.data?.docs ?? [];
            final List<Map<String, dynamic>> todayNotifs = [];
            final List<Map<String, dynamic>> yesterdayNotifs = [];

            _currentNotifs = docs.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              final id = doc.id;
              final timestamp = data['createdAt'] as Timestamp?;
              final date = timestamp?.toDate() ?? DateTime.now();
              final timeStr = data['time'] as String? ?? '';
              final eventTitle = data['eventTitle'] as String? ?? 'CampusConnect';
              final subject = data['subject'] as String? ?? 'Announcement';
              final message = data['message'] as String? ?? '';
              final type = data['type'] as String? ?? 'info';
              
              IconData icon;
              Color color;
              if (type == 'warning') {
                icon = Icons.warning_amber_rounded;
                color = const Color(0xFFFF6B6B);
              } else if (type == 'success') {
                icon = Icons.check_circle_rounded;
                color = const Color(0xFF43E8A0);
              } else {
                icon = Icons.notifications_rounded;
                color = const Color(0xFF6C63FF);
              }

              return {
                'id': id,
                'title': subject,
                'subtitle': '$timeStr • $eventTitle',
                'icon': icon,
                'color': color,
                'isRead': _readNotifIds.contains(id),
                'date': date,
                'body': message,
              };
            }).toList();

            for (var notif in _currentNotifs) {
              if (_isToday(notif['date'] as DateTime)) {
                todayNotifs.add(notif);
              } else {
                yesterdayNotifs.add(notif);
              }
            }

            final hasUnread = todayNotifs.any((n) => n['isRead'] == false) ||
                yesterdayNotifs.any((n) => n['isRead'] == false);

            return Column(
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
                        onPressed: () {
                          setState(() {
                            for (var notif in _currentNotifs) {
                              _readNotifIds.add(notif['id'] as String);
                            }
                          });
                        },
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
                if (hasUnread)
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
                            '${_currentNotifs.where((n) => n['isRead'] == false).length} unread notifications',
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
                  child: _currentNotifs.isEmpty
                      ? const Center(
                          child: Text(
                            'No notifications yet',
                            style: TextStyle(color: Color(0xFF5A5A78)),
                          ),
                        )
                      : ListView(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          children: [
                            if (todayNotifs.isNotEmpty) ...[
                              _buildSectionLabel('Today'),
                              ...todayNotifs.map(
                                (notif) => _buildNotifCard(notif),
                              ),
                              const SizedBox(height: 8),
                            ],
                            if (yesterdayNotifs.isNotEmpty) ...[
                              _buildSectionLabel('Yesterday & Earlier'),
                              ...yesterdayNotifs.map(
                                (notif) => _buildNotifCard(notif),
                              ),
                            ],
                            const SizedBox(height: 20),
                          ],
                        ),
                ),
              ],
            );
          },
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
    final id = notif['id'] as String;
    return GestureDetector(
      onTap: () {
        setState(() {
          _readNotifIds.add(id);
        });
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
                  if ((notif['body'] as String).isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      notif['body'] as String,
                      style: const TextStyle(
                        color: Color(0xFF9898B8),
                        fontSize: 11,
                      ),
                    ),
                  ],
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