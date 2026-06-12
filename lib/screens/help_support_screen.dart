import 'package:flutter/material.dart';

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() =>
      _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  final List<Map<String, dynamic>> _faqs = [
    {
      'question': 'How do I register for an event?',
      'answer':
          'Go to the event detail page and tap "Register Now". Fill in the required details and confirm your registration.',
      'isOpen': false,
    },
    {
      'question': 'Can I cancel my event registration?',
      'answer':
          'Yes, you can cancel your registration up to 24 hours before the event from the My Events screen.',
      'isOpen': false,
    },
    {
      'question': 'How do I become an event organizer?',
      'answer':
          'Contact your campus admin to get organizer privileges assigned to your account.',
      'isOpen': false,
    },
    {
      'question': 'How do I join a club?',
      'answer':
          'Go to Community screen, find the club you want to join and tap the "+ Join" button.',
      'isOpen': false,
    },
    {
      'question': 'What are campus points?',
      'answer':
          'Campus points are earned by attending events, joining clubs and participating in activities. They level up your profile.',
      'isOpen': false,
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
        title: const Text('Help & Support',
          style: TextStyle(color: Colors.white,
              fontSize: 18, fontWeight: FontWeight.w600)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2D2A5E), Color(0xFF1A3A5C)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFF2E2E42)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 52, height: 52,
                    decoration: BoxDecoration(
                      color: const Color(0xFF6C63FF)
                          .withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.support_agent_rounded,
                        color: Color(0xFF6C63FF), size: 28),
                  ),
                  const SizedBox(width: 14),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('How can we help?',
                        style: TextStyle(color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700)),
                      SizedBox(height: 4),
                      Text('We\'re here to assist you',
                        style: TextStyle(
                            color: Color(0xFF9898B8),
                            fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // FAQ Section
            const Text('Frequently Asked Questions',
              style: TextStyle(color: Colors.white,
                  fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 14),

            ..._faqs.asMap().entries.map((entry) {
              final index = entry.key;
              final faq = entry.value;
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E2A),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: faq['isOpen'] as bool
                        ? const Color(0xFF6C63FF)
                            .withValues(alpha: 0.4)
                        : const Color(0xFF2E2E42),
                  ),
                ),
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: () => setState(() {
                        faq['isOpen'] = !(faq['isOpen'] as bool);
                      }),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                faq['question'] as String,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Icon(
                              faq['isOpen'] as bool
                                  ? Icons.keyboard_arrow_up_rounded
                                  : Icons
                                      .keyboard_arrow_down_rounded,
                              color: const Color(0xFF6C63FF),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (faq['isOpen'] as bool)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                            14, 0, 14, 14),
                        child: Text(
                          faq['answer'] as String,
                          style: const TextStyle(
                            color: Color(0xFF9898B8),
                            fontSize: 12,
                            height: 1.5,
                          ),
                        ),
                      ),
                  ],
                ),
              );
            }),

            const SizedBox(height: 24),

            // Contact Support
            const Text('Contact Support',
              style: TextStyle(color: Colors.white,
                  fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 14),

            _buildContactCard(
              Icons.email_outlined,
              'Email Support',
              'support@campusconnect.edu',
              const Color(0xFF6C63FF),
            ),
            const SizedBox(height: 10),
            _buildContactCard(
              Icons.bug_report_rounded,
              'Report a Bug',
              'Help us improve the app',
              const Color(0xFFFF6B6B),
            ),
            const SizedBox(height: 10),
            _buildContactCard(
              Icons.star_rounded,
              'Rate the App',
              'Share your feedback',
              const Color(0xFFFFD166),
            ),

            const SizedBox(height: 24),
            const Center(
              child: Text('CampusConnect v2.4.1',
                style: TextStyle(
                    color: Color(0xFF5A5A78), fontSize: 12)),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildContactCard(
      IconData icon, String title, String subtitle, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2A),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF2E2E42)),
      ),
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                  style: const TextStyle(color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600)),
                Text(subtitle,
                  style: const TextStyle(
                      color: Color(0xFF9898B8), fontSize: 12)),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios_rounded,
              color: Color(0xFF5A5A78), size: 14),
        ],
      ),
    );
  }
}