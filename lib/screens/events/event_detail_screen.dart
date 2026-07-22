import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'event_registration_screen.dart';
import '../live_updates_screen.dart';
import '../event_feedback_screen.dart';
import '../checkin_screen.dart';

class EventDetailScreen extends StatelessWidget {
  final Map<String, dynamic> event;

  const EventDetailScreen({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    final eventId = event['id'] as String?;

    if (eventId == null || eventId.isEmpty || Firebase.apps.isEmpty) {
      return _buildContent(context, event, null);
    }

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('events')
          .doc(eventId)
          .snapshots(),
      builder: (context, snapshot) {
        Map<String, dynamic> liveData = Map<String, dynamic>.from(event);
        if (snapshot.hasData && snapshot.data != null && snapshot.data!.exists) {
          final docData = snapshot.data!.data() as Map<String, dynamic>?;
          if (docData != null) {
            liveData.addAll(docData);
          }
        }
        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('registrations')
              .where('eventId', isEqualTo: eventId)
              .snapshots(),
          builder: (context, regSnapshot) {
            final regCount = regSnapshot.data?.docs.length ??
                (liveData['registered'] as int? ?? 0);
            return _buildContent(context, liveData, regCount);
          },
        );
      },
    );
  }

  Widget _buildContent(
      BuildContext context, Map<String, dynamic> liveData, int? liveRegCount) {
    final registeredCount = liveRegCount ?? (liveData['registered'] as int? ?? 0);
    final spotsLeft = liveData['spotsLeft'] as int? ??
        ((liveData['capacity'] as int? ?? 100) - registeredCount);
    final capacity = liveData['capacity'] as int? ?? (registeredCount + spotsLeft);
    final progress = capacity > 0
        ? (registeredCount / capacity).clamp(0.0, 1.0)
        : 0.0;
    final progressPercent = (progress * 100).toInt();

    final title = liveData['title'] as String? ?? 'Event Title';
    final tag = liveData['tag'] as String? ?? 'Event';
    final date = liveData['date'] as String? ?? 'TBA';
    final time = liveData['time'] as String? ?? '9:00 AM – 5:00 PM';
    final venue = liveData['venue'] as String? ?? 'Main Campus';
    final description = liveData['description'] as String? ??
        'Join us for an exciting campus event where students come together to learn, collaborate, and innovate.\n\nDon\'t miss this chance to be part of something amazing!';
    final organizer = liveData['organizer'] as String? ??
        liveData['department'] as String? ??
        'Campus Department';
    final isFree = liveData['isFree'] == true || liveData['fee'] == null || liveData['fee'] == 0;
    final feeText = isFree ? '₹0' : '₹${liveData['fee']}';

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F13),
      body: CustomScrollView(
        slivers: [
          // Header Image
          SliverToBoxAdapter(
            child: Stack(
              children: [
                Container(
                  height: 220,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xFF2D2A5E),
                        Color(0xFF1A3A5C),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      liveData['icon'] as IconData? ?? Icons.event_rounded,
                      size: 80,
                      color: liveData['color'] as Color? ??
                          const Color(0xFF6C63FF),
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
                          color: Colors.black.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tag
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF43E8A0).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFF43E8A0).withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      tag,
                      style: const TextStyle(
                        color: Color(0xFF43E8A0),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Title
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Meta Info
                  _buildMetaRow(Icons.calendar_today_rounded, date),
                  const SizedBox(height: 8),
                  _buildMetaRow(Icons.access_time_rounded, time),
                  const SizedBox(height: 8),
                  _buildMetaRow(Icons.location_on_rounded, venue),
                  const SizedBox(height: 20),

                  // Stats Row (Real-time)
                  Row(
                    children: [
                      _buildStatCard('$registeredCount', 'Registered',
                          const Color(0xFF6C63FF)),
                      const SizedBox(width: 10),
                      _buildStatCard('$spotsLeft', 'Spots Left',
                          const Color(0xFF43E8A0)),
                      const SizedBox(width: 10),
                      _buildStatCard(feeText, 'Entry Fee',
                          const Color(0xFFFFD166)),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Progress Bar (Real-time)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Registration Progress',
                            style: TextStyle(
                              color: Color(0xFF9898B8),
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            '$progressPercent%',
                            style: const TextStyle(
                              color: Color(0xFF6C63FF),
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: progress,
                          backgroundColor: const Color(0xFF2A2A38),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                              Color(0xFF6C63FF)),
                          minHeight: 8,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // About Section
                  const Text(
                    'About this Event',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    description,
                    style: const TextStyle(
                      color: Color(0xFF9898B8),
                      fontSize: 14,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Organizer Section
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E2A),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFF2E2E42)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: const Color(0xFF6C63FF)
                                .withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.groups_rounded,
                            color: Color(0xFF6C63FF),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Organized by',
                              style: TextStyle(
                                color: Color(0xFF5A5A78),
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              organizer,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Register Button
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              EventRegistrationScreen(event: liveData),
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6C63FF),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Register Now',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Live Updates Button
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => LiveUpdatesScreen(event: liveData),
                        ),
                      ),
                      icon: const Icon(Icons.live_tv_rounded,
                          color: Color(0xFF43E8A0)),
                      label: const Text(
                        'Live Updates',
                        style: TextStyle(
                          color: Color(0xFF43E8A0),
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFF43E8A0)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Check-In Button
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CheckInScreen(
                            event: liveData,
                            teamName: 'My Team',
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.qr_code_rounded,
                          color: Color(0xFF6C63FF)),
                      label: const Text(
                        'View Check-In QR',
                        style: TextStyle(
                          color: Color(0xFF6C63FF),
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFF6C63FF)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Feedback Button
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              EventFeedbackScreen(event: liveData),
                        ),
                      ),
                      icon: const Icon(Icons.star_rounded,
                          color: Color(0xFFFFD166)),
                      label: const Text(
                        'Give Feedback',
                        style: TextStyle(
                          color: Color(0xFFFFD166),
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFFFD166)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetaRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF6C63FF), size: 16),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(
            color: Color(0xFF9898B8),
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String value, String label, Color color) {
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
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFF5A5A78),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}