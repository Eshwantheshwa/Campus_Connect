import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../events/event_detail_screen.dart';
import '../event_feedback_screen.dart';

class MyEventsScreen extends StatefulWidget {
  const MyEventsScreen({super.key});

  @override
  State<MyEventsScreen> createState() => _MyEventsScreenState();
}

class _MyEventsScreenState extends State<MyEventsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String get _currentUserId {
    final authUid = Firebase.apps.isNotEmpty ? FirebaseAuth.instance.currentUser?.uid : null;
    final mockUid = context.read<AuthService>().currentUser?.uid;
    return authUid ?? mockUid ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F13),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'My Events',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                ),
              ),
            ),
            Container(
              margin:
                  const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E2A),
                borderRadius: BorderRadius.circular(12),
              ),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  color: const Color(0xFF6C63FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                labelColor: Colors.white,
                unselectedLabelColor:
                    const Color(0xFF9898B8),
                labelStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600),
                tabs: const [
                  Tab(text: 'Upcoming'),
                  Tab(text: 'Past'),
                  Tab(text: 'Saved'),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildEventsList('registered'),
                  _buildEventsList('completed'),
                  _buildEventsList('saved'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEventsList(String type) {
    return StreamBuilder<QuerySnapshot>(
      stream: Firebase.apps.isNotEmpty
          ? FirebaseFirestore.instance
              .collection('registrations')
              .where('userId', isEqualTo: _currentUserId)
              .where('status', isEqualTo: type)
              .snapshots()
          : const Stream<QuerySnapshot<Map<String, dynamic>>>.empty(),
      builder: (context, snapshot) {
        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              color: Color(0xFF6C63FF),
            ),
          );
        }
        if (!snapshot.hasData ||
            snapshot.data!.docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  type == 'registered'
                      ? Icons.event_outlined
                      : type == 'completed'
                          ? Icons.history_rounded
                          : Icons.bookmark_outline_rounded,
                  color: const Color(0xFF5A5A78),
                  size: 48,
                ),
                const SizedBox(height: 12),
                Text(
                  type == 'registered'
                      ? 'No upcoming events'
                      : type == 'completed'
                          ? 'No past events'
                          : 'No saved events',
                  style: const TextStyle(
                    color: Color(0xFF5A5A78),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding:
              const EdgeInsets.symmetric(horizontal: 20),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            final reg = snapshot.data!.docs[index].data()
                as Map<String, dynamic>;
            return FutureBuilder<DocumentSnapshot?>(
              future: Firebase.apps.isNotEmpty
                  ? FirebaseFirestore.instance
                      .collection('events')
                      .doc(reg['eventId'])
                      .get()
                  : Future<DocumentSnapshot?>.value(null),
              builder: (context, eventSnapshot) {
                if (!eventSnapshot.hasData) {
                  return const SizedBox();
                }
                final event = eventSnapshot.data!.data()
                    as Map<String, dynamic>?;
                if (event == null) return const SizedBox();

                return GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EventDetailScreen(
                        event: {
                          ...event,
                          'id': reg['eventId'],
                          'icon': Icons.event_rounded,
                          'color': const Color(0xFF6C63FF),
                        },
                      ),
                    ),
                  ),
                  child: Container(
                    margin:
                        const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E2A),
                      borderRadius:
                          BorderRadius.circular(16),
                      border: Border.all(
                          color: const Color(0xFF2E2E42)),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: const Color(
                                        0xFF6C63FF)
                                    .withValues(alpha: 0.15),
                                borderRadius:
                                    BorderRadius.circular(
                                        14),
                              ),
                              child: const Icon(
                                Icons.event_rounded,
                                color: Color(0xFF6C63FF),
                                size: 26,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment
                                        .start,
                                children: [
                                  Text(
                                    event['title'] ?? '',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                      fontWeight:
                                          FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${event['date'] ?? ''} • ${event['venue'] ?? ''}',
                                    style: const TextStyle(
                                      color:
                                          Color(0xFF9898B8),
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding:
                                  const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF43E8A0)
                                    .withValues(alpha: 0.15),
                                borderRadius:
                                    BorderRadius.circular(20),
                              ),
                              child: const Text(
                                'Registered',
                                style: TextStyle(
                                  color: Color(0xFF43E8A0),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        // Feedback Button
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    EventFeedbackScreen(
                                  event: {
                                    ...event,
                                    'id': reg['eventId'],
                                  },
                                ),
                              ),
                            ),
                            icon: const Icon(
                              Icons.rate_review_outlined,
                              size: 16,
                              color: Color(0xFF6C63FF),
                            ),
                            label: const Text(
                              'Give Feedback',
                              style: TextStyle(
                                color: Color(0xFF6C63FF),
                                fontSize: 12,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                  color: Color(0xFF6C63FF)),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(10),
                              ),
                              padding:
                                  const EdgeInsets.symmetric(
                                      vertical: 8),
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
        );
      },
    );
  }
}