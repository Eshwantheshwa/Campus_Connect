import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'home/home_screen.dart';

class EventFeedbackScreen extends StatefulWidget {
  final Map<String, dynamic> event;
  const EventFeedbackScreen({super.key, required this.event});

  @override
  State<EventFeedbackScreen> createState() =>
      _EventFeedbackScreenState();
}

class _EventFeedbackScreenState
    extends State<EventFeedbackScreen> {
  int _rating = 4;
  final List<String> _enjoyedOptions = [
    'Networking', 'Challenges', 'Mentors',
    'Prizes', 'Workshops', 'Food'
  ];
  final List<String> _selected = [];
  final _commentsController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _commentsController.dispose();
    super.dispose();
  }

  Future<void> _submitFeedback() async {
    setState(() => _isLoading = true);
    try {
      final userId =
          FirebaseAuth.instance.currentUser?.uid;
      final eventId = widget.event['id'] as String?;

      await FirebaseFirestore.instance
          .collection('feedback')
          .add({
        'userId': userId,
        'eventId': eventId,
        'eventTitle': widget.event['title'],
        'rating': _rating,
        'enjoyed': _selected,
        'comments': _commentsController.text.trim(),
        'submittedAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Feedback submitted! Thank you 🎉'),
          backgroundColor: Color(0xFF43E8A0),
        ),
      );

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
            builder: (_) => const HomeScreen()),
        (route) => false,
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: const Color(0xFFFF6B6B),
        ),
      );
    }
    setState(() => _isLoading = false);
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
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 16),
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFF6C63FF)
                    .withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.celebration_rounded,
                  color: Color(0xFF6C63FF), size: 40),
            ),
            const SizedBox(height: 16),
            const Text('Event Completed! 🎉',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(
              widget.event['title'] as String? ?? 'Event',
              style: const TextStyle(
                  color: Color(0xFF9898B8), fontSize: 14),
            ),
            const SizedBox(height: 32),

            // Star Rating
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E2A),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: const Color(0xFF2E2E42)),
              ),
              child: Column(
                children: [
                  const Text('Rate your experience',
                      style: TextStyle(
                          color: Color(0xFF9898B8),
                          fontSize: 13)),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.center,
                    children: List.generate(5, (i) {
                      return GestureDetector(
                        onTap: () =>
                            setState(() => _rating = i + 1),
                        child: Padding(
                          padding: const EdgeInsets
                              .symmetric(horizontal: 6),
                          child: Icon(
                            i < _rating
                                ? Icons.star_rounded
                                : Icons.star_border_rounded,
                            color: const Color(0xFFFFD166),
                            size: 36,
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 8),
                  Text('$_rating / 5 stars',
                      style: const TextStyle(
                          color: Color(0xFF5A5A78),
                          fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // What did you enjoy
            const Align(
              alignment: Alignment.centerLeft,
              child: Text('What did you enjoy most?',
                  style: TextStyle(
                      color: Color(0xFF9898B8),
                      fontSize: 13,
                      fontWeight: FontWeight.w500)),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _enjoyedOptions.map((opt) {
                final isSelected = _selected.contains(opt);
                return GestureDetector(
                  onTap: () => setState(() {
                    isSelected
                        ? _selected.remove(opt)
                        : _selected.add(opt);
                  }),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF6C63FF)
                              .withValues(alpha: 0.2)
                          : const Color(0xFF1E1E2A),
                      borderRadius:
                          BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF6C63FF)
                            : const Color(0xFF2E2E42),
                      ),
                    ),
                    child: Text(opt,
                        style: TextStyle(
                          color: isSelected
                              ? const Color(0xFF6C63FF)
                              : const Color(0xFF9898B8),
                          fontSize: 12,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w400,
                        )),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // Comments
            const Align(
              alignment: Alignment.centerLeft,
              child: Text('Additional Comments',
                  style: TextStyle(
                      color: Color(0xFF9898B8),
                      fontSize: 13,
                      fontWeight: FontWeight.w500)),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E2A),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: const Color(0xFF2E2E42)),
              ),
              child: TextField(
                controller: _commentsController,
                maxLines: 4,
                style:
                    const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: 'Share your thoughts...',
                  hintStyle: TextStyle(
                      color: Color(0xFF5A5A78)),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(14),
                ),
              ),
            ),
            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed:
                    _isLoading ? null : _submitFeedback,
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      const Color(0xFF6C63FF),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(16)),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2))
                    : const Text('Submit Feedback',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight:
                                FontWeight.w600)),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}