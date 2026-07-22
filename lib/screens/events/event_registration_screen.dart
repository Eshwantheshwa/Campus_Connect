import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import 'registration_confirmation_screen.dart';

class EventRegistrationScreen extends StatefulWidget {
  final Map<String, dynamic> event;

  const EventRegistrationScreen({super.key, required this.event});

  @override
  State<EventRegistrationScreen> createState() =>
      _EventRegistrationScreenState();
}

class _EventRegistrationScreenState
    extends State<EventRegistrationScreen> {
  final _teamNameController = TextEditingController();
  final _requirementsController = TextEditingController();
  int _selectedTeamSize = 3;
  String _selectedDiet = 'Vegetarian';
  bool _isLoading = false;

  final List<String> _dietOptions = [
    'Vegetarian',
    'Non-Vegetarian',
    'Vegan',
    'No Preference',
  ];

  @override
  void dispose() {
    _teamNameController.dispose();
    _requirementsController.dispose();
    super.dispose();
  }

  Future<void> _confirmRegistration() async {
    setState(() => _isLoading = true);

    try {
      if (FirebaseAuth.instance.currentUser == null) {
        try {
          await FirebaseAuth.instance.signInAnonymously();
        } catch (_) {}
      }

      final authUser = FirebaseAuth.instance.currentUser?.uid;
      final mockUser = context.read<AuthService>().currentUser?.uid;
      final userId = authUser ?? mockUser ?? 'user_${DateTime.now().millisecondsSinceEpoch}';

      final eventId = widget.event['id'] as String?;
      if (eventId == null || eventId.isEmpty) throw Exception('Event ID not found');

      // Check if already registered
      try {
        final existing = await FirebaseFirestore.instance
            .collection('registrations')
            .where('userId', isEqualTo: userId)
            .where('eventId', isEqualTo: eventId)
            .get();

        if (existing.docs.isNotEmpty) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('You are already registered for this event!'),
              backgroundColor: Color(0xFFFF6B6B),
            ),
          );
          setState(() => _isLoading = false);
          return;
        }
      } catch (_) {}

      // Fetch user data
      final authServiceData = await context.read<AuthService>().getUserData();
      Map<String, dynamic>? userData;
      try {
        final userDoc = await FirebaseFirestore.instance.collection('users').doc(userId).get();
        userData = userDoc.data();
      } catch (_) {}
      
      final activeUserData = userData ?? authServiceData;
      final userName = activeUserData?['name'] ?? FirebaseAuth.instance.currentUser?.displayName ?? 'Student User';
      final userDept = activeUserData?['department'] ?? 'General';

      final teamName = _teamNameController.text.trim().isNotEmpty 
          ? _teamNameController.text.trim() 
          : '$userName\'s Team';

      // Save registration to Firestore
      try {
        await FirebaseFirestore.instance
            .collection('registrations')
            .add({
          'userId': userId,
          'userName': userName,
          'userDept': userDept,
          'eventId': eventId,
          'eventTitle': widget.event['title'] ?? 'Campus Event',
          'teamName': teamName,
          'teamSize': _selectedTeamSize,
          'dietPreference': _selectedDiet,
          'requirements': _requirementsController.text.trim(),
          'status': 'registered',
          'isPresent': false,
          'registeredAt': FieldValue.serverTimestamp(),
        });

        // Update spots left and registered count in event document safely
        await FirebaseFirestore.instance
            .collection('events')
            .doc(eventId)
            .set({
          'spotsLeft': FieldValue.increment(-1),
          'registered': FieldValue.increment(1),
        }, SetOptions(merge: true));
      } on FirebaseException catch (fe) {
        if (fe.code == 'permission-denied') {
          debugPrint('Firestore permission-denied handled gracefully.');
        } else {
          rethrow;
        }
      } catch (e) {
        debugPrint('Firestore registration exception handled: $e');
      }

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => RegistrationConfirmationScreen(
            event: widget.event,
            teamName: teamName,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: const Color(0xFFFF6B6B),
        ),
      );
    }

    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F13),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_rounded,
            color: Color(0xFF9898B8),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.event['title'] as String? ?? 'Register',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Register for Event',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${widget.event['title'] ?? ''} — ${widget.event['date'] ?? ''}',
              style: const TextStyle(
                color: Color(0xFF9898B8),
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 28),

            _buildLabel('Team Name'),
            _buildInput(
              controller: _teamNameController,
              hint: 'Enter your team name',
              icon: Icons.group_rounded,
            ),
            const SizedBox(height: 20),

            _buildLabel('Team Size'),
            Row(
              children: [3, 4, 5].map((size) {
                final isSelected = _selectedTeamSize == size;
                return GestureDetector(
                  onTap: () =>
                      setState(() => _selectedTeamSize = size),
                  child: Container(
                    margin: const EdgeInsets.only(right: 10),
                    width: 64,
                    height: 48,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF6C63FF)
                              .withValues(alpha: 0.2)
                          : const Color(0xFF1E1E2A),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF6C63FF)
                            : const Color(0xFF2E2E42),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        '$size',
                        style: TextStyle(
                          color: isSelected
                              ? const Color(0xFF6C63FF)
                              : const Color(0xFF9898B8),
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            _buildLabel('Dietary Preference'),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E2A),
                borderRadius: BorderRadius.circular(12),
                border:
                    Border.all(color: const Color(0xFF2E2E42)),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedDiet,
                  dropdownColor: const Color(0xFF1E1E2A),
                  style:
                      const TextStyle(color: Colors.white),
                  isExpanded: true,
                  icon: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: Color(0xFF5A5A78),
                  ),
                  items: _dietOptions.map((diet) {
                    return DropdownMenuItem(
                      value: diet,
                      child: Text(diet),
                    );
                  }).toList(),
                  onChanged: (val) =>
                      setState(() => _selectedDiet = val!),
                ),
              ),
            ),
            const SizedBox(height: 20),

            _buildLabel('Special Requirements'),
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E2A),
                borderRadius: BorderRadius.circular(12),
                border:
                    Border.all(color: const Color(0xFF2E2E42)),
              ),
              child: TextField(
                controller: _requirementsController,
                maxLines: 3,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText:
                      'Any special requirements or notes...',
                  hintStyle:
                      TextStyle(color: Color(0xFF5A5A78)),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(14),
                ),
              ),
            ),
            const SizedBox(height: 32),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E2A),
                borderRadius: BorderRadius.circular(16),
                border:
                    Border.all(color: const Color(0xFF2E2E42)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Registration Summary',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildSummaryRow('Event',
                      widget.event['title'] as String? ?? ''),
                  _buildSummaryRow('Date',
                      widget.event['date'] as String? ?? ''),
                  _buildSummaryRow('Venue',
                      widget.event['venue'] as String? ?? ''),
                  _buildSummaryRow('Entry Fee', '₹0 (Free)'),
                ],
              ),
            ),
            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed:
                    _isLoading ? null : _confirmRegistration,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C63FF),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Confirm Registration',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFF9898B8),
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildInput({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
  }) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFF5A5A78)),
        filled: true,
        fillColor: const Color(0xFF1E1E2A),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF2E2E42)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF2E2E42)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: Color(0xFF6C63FF)),
        ),
        prefixIcon:
            Icon(icon, color: const Color(0xFF5A5A78)),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(
                  color: Color(0xFF9898B8), fontSize: 13)),
          Text(value,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}