import 'package:flutter/material.dart';

class CheckInScreen extends StatelessWidget {
  final Map<String, dynamic> event;
  final String teamName;

  const CheckInScreen({
    super.key,
    required this.event,
    required this.teamName,
  });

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
        title: const Text('Event Check-In',
          style: TextStyle(color: Colors.white,
              fontSize: 18, fontWeight: FontWeight.w600)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text(
              'Show this QR at the venue entrance',
              style: TextStyle(
                  color: Color(0xFF9898B8), fontSize: 13),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),

            // QR Card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E2A),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFF2E2E42)),
              ),
              child: Column(
                children: [
                  Text(
                    (event['title'] as String? ?? 'EVENT')
                        .toUpperCase(),
                    style: const TextStyle(
                      color: Color(0xFF6C63FF),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // QR Code
                  Container(
                    width: 200, height: 200,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: GridView.builder(
                      physics:
                          const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 8,
                        crossAxisSpacing: 2,
                        mainAxisSpacing: 2,
                      ),
                      itemCount: 64,
                      itemBuilder: (context, index) {
                        final pattern = [
                          true, true, true, false, true, true, true, false,
                          true, false, true, false, false, false, true, true,
                          true, true, true, false, true, false, true, false,
                          false, false, false, true, false, true, false, true,
                          true, false, true, false, true, false, true, false,
                          false, true, false, true, false, false, true, true,
                          true, true, false, false, true, true, false, true,
                          false, false, true, false, true, false, true, false,
                        ];
                        return Container(
                          decoration: BoxDecoration(
                            color: pattern[index]
                                ? const Color(0xFF0F0F13)
                                : Colors.white,
                            borderRadius:
                                BorderRadius.circular(1),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),

                  Text(teamName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    )),
                  const SizedBox(height: 4),
                  const Text('Ticket ID: EVT-2025-0342',
                    style: TextStyle(
                        color: Color(0xFF5A5A78),
                        fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Event Info
            Row(
              children: [
                _buildInfoCard(Icons.calendar_today_rounded,
                    'Date',
                    event['date'] as String? ?? 'TBA'),
                const SizedBox(width: 10),
                _buildInfoCard(Icons.access_time_rounded,
                    'Time', '9:00 AM'),
                const SizedBox(width: 10),
                _buildInfoCard(Icons.location_on_rounded,
                    'Venue',
                    event['venue'] as String? ?? 'TBA'),
              ],
            ),
            const SizedBox(height: 24),

            // Share Button
            SizedBox(
              width: double.infinity, height: 54,
              child: OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.share_rounded,
                    color: Color(0xFF6C63FF)),
                label: const Text('Share Ticket',
                  style: TextStyle(
                      color: Color(0xFF6C63FF),
                      fontSize: 15,
                      fontWeight: FontWeight.w600)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(
                      color: Color(0xFF6C63FF)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(
      IconData icon, String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
            vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E2A),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF2E2E42)),
        ),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFF6C63FF), size: 18),
            const SizedBox(height: 6),
            Text(label,
              style: const TextStyle(
                  color: Color(0xFF5A5A78), fontSize: 10)),
            const SizedBox(height: 3),
            Text(value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}