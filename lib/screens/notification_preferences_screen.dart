import 'package:flutter/material.dart';

class NotificationPreferencesScreen extends StatefulWidget {
  const NotificationPreferencesScreen({super.key});

  @override
  State<NotificationPreferencesScreen> createState() =>
      _NotificationPreferencesScreenState();
}

class _NotificationPreferencesScreenState
    extends State<NotificationPreferencesScreen> {
  final Map<String, bool> _eventPrefs = {
    'Event reminders': true,
    'Registration open': true,
    'Live event updates': false,
    'Event cancellations': true,
    'Waitlist updates': true,
  };

  final Map<String, bool> _communityPrefs = {
    'Club announcements': true,
    'New members': false,
    'Club events': true,
  };

  final Map<String, bool> _systemPrefs = {
    'App updates': false,
    'Newsletter': false,
    'Tips & tricks': true,
  };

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
        title: const Text('Notification Preferences',
          style: TextStyle(color: Colors.white,
              fontSize: 18, fontWeight: FontWeight.w600)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Master Toggle
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF6C63FF)
                    .withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFF6C63FF)
                      .withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.notifications_rounded,
                      color: Color(0xFF6C63FF), size: 22),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text('All Notifications',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600)),
                        Text('Master notification toggle',
                          style: TextStyle(
                              color: Color(0xFF9898B8),
                              fontSize: 12)),
                      ],
                    ),
                  ),
                  Switch(
                    value: true,
                    onChanged: (_) {},
                    activeThumbColor: const Color(0xFF6C63FF),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Event Alerts
            _buildSection('Event Alerts', _eventPrefs,
                const Color(0xFF6C63FF)),
            const SizedBox(height: 20),

            // Community
            _buildSection('Community', _communityPrefs,
                const Color(0xFF43E8A0)),
            const SizedBox(height: 20),

            // System
            _buildSection('System', _systemPrefs,
                const Color(0xFFFFD166)),
            const SizedBox(height: 32),

            // Save Button
            SizedBox(
              width: double.infinity, height: 54,
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Preferences saved!'),
                      backgroundColor: Color(0xFF43E8A0),
                    ),
                  );
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C63FF),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('Save Preferences',
                  style: TextStyle(fontSize: 16,
                      fontWeight: FontWeight.w600)),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title,
      Map<String, bool> prefs, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 4, height: 16,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 8),
            Text(title,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600)),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E2A),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF2E2E42)),
          ),
          child: Column(
            children: prefs.entries.map((entry) {
              final isLast =
                  entry.key == prefs.keys.last;
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(entry.key,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13)),
                        ),
                        Switch(
                          value: entry.value,
                          onChanged: (val) => setState(
                              () => prefs[entry.key] = val),
                          activeThumbColor: color,
                        ),
                      ],
                    ),
                  ),
                  if (!isLast)
                    const Divider(
                        color: Color(0xFF2E2E42), height: 1),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}