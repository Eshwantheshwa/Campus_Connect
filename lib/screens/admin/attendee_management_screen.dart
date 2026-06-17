import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AttendeeManagementScreen extends StatefulWidget {
  final String eventId;
  final String eventTitle;

  const AttendeeManagementScreen({
    super.key,
    required this.eventId,
    required this.eventTitle,
  });

  @override
  State<AttendeeManagementScreen> createState() =>
      _AttendeeManagementScreenState();
}

class _AttendeeManagementScreenState
    extends State<AttendeeManagementScreen> {

  Future<void> _markAttendance(
      String registrationId, bool isPresent) async {
    try {
      await FirebaseFirestore.instance
          .collection('registrations')
          .doc(registrationId)
          .update({
        'isPresent': isPresent,
        'attendanceMarkedAt': FieldValue.serverTimestamp(),
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isPresent
              ? 'Marked as Present ✅'
              : 'Marked as Absent ❌'),
          backgroundColor: isPresent
              ? const Color(0xFF43E8A0)
              : const Color(0xFFFF6B6B),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: const Color(0xFFFF6B6B),
        ),
      );
    }
  }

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
        title: Text(
          widget.eventTitle,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Attendance',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('registrations')
                      .where('eventId',
                          isEqualTo: widget.eventId)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const SizedBox();
                    }
                    final total =
                        snapshot.data!.docs.length;
                    final present = snapshot.data!.docs
                        .where((d) =>
                            (d.data() as Map<String,
                                dynamic>)['isPresent'] ==
                            true)
                        .length;
                    return Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF43E8A0)
                            .withValues(alpha: 0.15),
                        borderRadius:
                            BorderRadius.circular(20),
                      ),
                      child: Text(
                        '$present / $total present',
                        style: const TextStyle(
                          color: Color(0xFF43E8A0),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('registrations')
                  .where('eventId',
                      isEqualTo: widget.eventId)
                  .snapshots(),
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
                  return const Center(
                    child: Text(
                      'No registrations yet',
                      style: TextStyle(
                          color: Color(0xFF5A5A78)),
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20),
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                    final doc =
                        snapshot.data!.docs[index];
                    final data = doc.data()
                        as Map<String, dynamic>;
                    final isPresent =
                        data['isPresent'] as bool? ??
                            false;
                    return Container(
                      margin: const EdgeInsets.only(
                          bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E1E2A),
                        borderRadius:
                            BorderRadius.circular(16),
                        border: Border.all(
                            color:
                                const Color(0xFF2E2E42)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: isPresent
                                  ? const Color(0xFF43E8A0)
                                      .withValues(alpha: 0.15)
                                  : const Color(0xFFFF6B6B)
                                      .withValues(alpha: 0.15),
                              borderRadius:
                                  BorderRadius.circular(
                                      14),
                            ),
                            child: Icon(
                              isPresent
                                  ? Icons.check_circle_rounded
                                  : Icons.cancel_rounded,
                              color: isPresent
                                  ? const Color(0xFF43E8A0)
                                  : const Color(0xFFFF6B6B),
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  data['teamName'] ??
                                      'Student',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight:
                                        FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  data['userId'] ?? '',
                                  style: const TextStyle(
                                    color:
                                        Color(0xFF9898B8),
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () =>
                                    _markAttendance(
                                        doc.id, true),
                                child: Container(
                                  padding: const EdgeInsets
                                      .symmetric(
                                      horizontal: 12,
                                      vertical: 6),
                                  decoration: BoxDecoration(
                                    color: const Color(
                                            0xFF43E8A0)
                                        .withValues(alpha: 0.15),
                                    borderRadius:
                                        BorderRadius
                                            .circular(20),
                                    border: Border.all(
                                      color: const Color(
                                          0xFF43E8A0),
                                    ),
                                  ),
                                  child: const Text(
                                    'Present',
                                    style: TextStyle(
                                      color:
                                          Color(0xFF43E8A0),
                                      fontSize: 11,
                                      fontWeight:
                                          FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () =>
                                    _markAttendance(
                                        doc.id, false),
                                child: Container(
                                  padding: const EdgeInsets
                                      .symmetric(
                                      horizontal: 12,
                                      vertical: 6),
                                  decoration: BoxDecoration(
                                    color: const Color(
                                            0xFFFF6B6B)
                                        .withValues(alpha: 0.15),
                                    borderRadius:
                                        BorderRadius
                                            .circular(20),
                                    border: Border.all(
                                      color: const Color(
                                          0xFFFF6B6B),
                                    ),
                                  ),
                                  child: const Text(
                                    'Absent',
                                    style: TextStyle(
                                      color:
                                          Color(0xFFFF6B6B),
                                      fontSize: 11,
                                      fontWeight:
                                          FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}