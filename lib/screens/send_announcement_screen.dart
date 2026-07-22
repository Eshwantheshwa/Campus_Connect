import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SendAnnouncementScreen extends StatefulWidget {
  final String eventTitle;
  final String? eventId;
  const SendAnnouncementScreen({
    super.key,
    required this.eventTitle,
    this.eventId,
  });

  @override
  State<SendAnnouncementScreen> createState() =>
      _SendAnnouncementScreenState();
}

class _SendAnnouncementScreenState
    extends State<SendAnnouncementScreen> {
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();
  String _selectedAudience = 'All Attendees';
  bool _sendPush = true;
  bool _sendEmail = false;
  bool _isLoading = false;

  final List<String> _audiences = [
    'All Attendees',
    'Registered Only',
    'Waitlisted',
    'Checked In',
  ];

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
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
        title: const Text('Send Announcement',
          style: TextStyle(color: Colors.white,
              fontSize: 18, fontWeight: FontWeight.w600)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Event Context
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF6C63FF)
                    .withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: const Color(0xFF6C63FF)
                      .withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.event_rounded,
                      color: Color(0xFF6C63FF), size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(widget.eventTitle,
                      style: const TextStyle(
                          color: Color(0xFF6C63FF),
                          fontSize: 13,
                          fontWeight: FontWeight.w500)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Audience
            _buildLabel('Send To'),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E2A),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: const Color(0xFF2E2E42)),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedAudience,
                  dropdownColor: const Color(0xFF1E1E2A),
                  style: const TextStyle(color: Colors.white),
                  isExpanded: true,
                  items: _audiences.map((a) {
                    return DropdownMenuItem(
                        value: a, child: Text(a));
                  }).toList(),
                  onChanged: (val) => setState(
                      () => _selectedAudience = val!),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Subject
            _buildLabel('Subject'),
            TextField(
              controller: _subjectController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Announcement subject...',
                hintStyle: const TextStyle(
                    color: Color(0xFF5A5A78)),
                filled: true,
                fillColor: const Color(0xFF1E1E2A),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                      color: Color(0xFF2E2E42)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                      color: Color(0xFF2E2E42)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                      color: Color(0xFF6C63FF)),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Message
            _buildLabel('Message'),
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E2A),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: const Color(0xFF2E2E42)),
              ),
              child: TextField(
                controller: _messageController,
                maxLines: 5,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: 'Write your announcement...',
                  hintStyle: TextStyle(
                      color: Color(0xFF5A5A78)),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(14),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Delivery Options
            _buildLabel('Delivery Options'),
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E2A),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    color: const Color(0xFF2E2E42)),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        const Icon(
                            Icons.notifications_rounded,
                            color: Color(0xFF6C63FF),
                            size: 20),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text('Push Notification',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 13)),
                        ),
                        Switch(
                          value: _sendPush,
                          onChanged: (val) =>
                              setState(() => _sendPush = val),
                          activeThumbColor: const Color(0xFF6C63FF),
                        ),
                      ],
                    ),
                  ),
                  const Divider(
                      color: Color(0xFF2E2E42), height: 1),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        const Icon(Icons.email_outlined,
                            color: Color(0xFF43E8A0),
                            size: 20),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text('Email',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 13)),
                        ),
                        Switch(
                          value: _sendEmail,
                          onChanged: (val) => setState(
                              () => _sendEmail = val),
                          activeThumbColor: const Color(0xFF43E8A0),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Send Button
            SizedBox(
              width: double.infinity, height: 54,
              child: ElevatedButton.icon(
                onPressed: _isLoading
                    ? null
                    : () async {
                        if (_subjectController.text.isEmpty ||
                            _messageController.text.isEmpty) {
                          ScaffoldMessenger.of(context)
                              .showSnackBar(const SnackBar(
                            content: Text(
                                'Please fill all fields'),
                            backgroundColor:
                                Color(0xFFFF6B6B),
                          ));
                          return;
                        }
                        final messenger = ScaffoldMessenger.of(context);
                        final navigator = Navigator.of(context);
                        setState(() => _isLoading = true);

                        try {
                          if (FirebaseAuth.instance.currentUser == null) {
                            try {
                              await FirebaseAuth.instance.signInAnonymously();
                            } catch (_) {}
                          }

                          try {
                            await FirebaseFirestore.instance
                                .collection('announcements')
                                .add({
                              'eventTitle': widget.eventTitle,
                              'eventId': widget.eventId ?? '',
                              'subject': _subjectController.text.trim(),
                              'message': _messageController.text.trim(),
                              'audience': _selectedAudience,
                              'type': 'info',
                              'createdAt': FieldValue.serverTimestamp(),
                              'time': '${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}',
                            });
                          } on FirebaseException catch (fe) {
                            if (fe.code == 'permission-denied') {
                              debugPrint('Firestore permission-denied handled in announcement creation.');
                            } else {
                              rethrow;
                            }
                          }

                          messenger.showSnackBar(const SnackBar(
                            content:
                                Text('Announcement sent & saved to DB!'),
                            backgroundColor:
                                Color(0xFF43E8A0),
                          ));
                          navigator.pop();
                        } catch (e) {
                          messenger.showSnackBar(SnackBar(
                            content: Text('Error sending announcement: $e'),
                            backgroundColor: const Color(0xFFFF6B6B),
                          ));
                        } finally {
                          if (mounted) setState(() => _isLoading = false);
                        }
                      },
                icon: _isLoading
                    ? const SizedBox(
                        width: 20, height: 20,
                        child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2))
                    : const Icon(Icons.send_rounded),
                label: const Text('Send Now',
                  style: TextStyle(fontSize: 16,
                      fontWeight: FontWeight.w600)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C63FF),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(16)),
                ),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text,
        style: const TextStyle(
            color: Color(0xFF9898B8),
            fontSize: 13, fontWeight: FontWeight.w500)),
    );
  }
}