import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SystemReportsScreen extends StatefulWidget {
  const SystemReportsScreen({super.key});

  @override
  State<SystemReportsScreen> createState() =>
      _SystemReportsScreenState();
}

class _SystemReportsScreenState extends State<SystemReportsScreen> {
  int _totalUsers = 0;
  int _totalEvents = 0;
  int _totalRegistrations = 0;
  bool _isLoading = true;

  final List<double> _weeklyData = [
    0.6, 0.8, 0.4, 0.9, 0.7, 1.0, 0.85
  ];
  final List<String> _weekDays = [
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'
  ];

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  Future<void> _loadReports() async {
    try {
      final usersSnap = await FirebaseFirestore.instance
          .collection('users')
          .get();
      final eventsSnap = await FirebaseFirestore.instance
          .collection('events')
          .get();

      int totalReg = 0;
      for (var doc in eventsSnap.docs) {
        final data = doc.data();
        totalReg += (data['registered'] as int? ?? 0);
      }

      if (mounted) {
        setState(() {
          _totalUsers = usersSnap.docs.length;
          _totalEvents = eventsSnap.docs.length;
          _totalRegistrations = totalReg;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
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
          icon: const Icon(
            Icons.arrow_back_ios_rounded,
            color: Color(0xFF9898B8),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'System Reports',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.download_rounded,
              color: Color(0xFF6C63FF),
            ),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Report exported!'),
                  backgroundColor: Color(0xFF43E8A0),
                ),
              );
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF6C63FF),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stats Grid
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.4,
                    children: [
                      _buildStatCard(
                        '$_totalUsers',
                        'Total Users',
                        Icons.people_rounded,
                        const Color(0xFF6C63FF),
                      ),
                      _buildStatCard(
                        '$_totalEvents',
                        'Total Events',
                        Icons.event_rounded,
                        const Color(0xFF43E8A0),
                      ),
                      _buildStatCard(
                        '$_totalRegistrations',
                        'Registrations',
                        Icons.how_to_reg_rounded,
                        const Color(0xFFFFD166),
                      ),
                      _buildStatCard(
                        '89%',
                        'Attendance Rate',
                        Icons.trending_up_rounded,
                        const Color(0xFFFF6B6B),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Weekly Chart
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
                          'Weekly Activity',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Registrations per day',
                          style: TextStyle(
                            color: Color(0xFF5A5A78),
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 100,
                          child: Row(
                            crossAxisAlignment:
                                CrossAxisAlignment.end,
                            children: List.generate(7, (index) {
                              final colors = [
                                const Color(0xFF43E8A0),
                                const Color(0xFF6C63FF),
                                const Color(0xFF43E8A0),
                                const Color(0xFFFF6B6B),
                                const Color(0xFF6C63FF),
                                const Color(0xFFFFD166),
                                const Color(0xFF43E8A0),
                              ];
                              return Expanded(
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(
                                    horizontal: 3,
                                  ),
                                  child: Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.end,
                                    children: [
                                      Text(
                                        '${(_weeklyData[index] * 100).toInt()}',
                                        style: const TextStyle(
                                          color: Color(0xFF5A5A78),
                                          fontSize: 9,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Container(
                                        height: 80 *
                                            _weeklyData[index],
                                        decoration: BoxDecoration(
                                          color: colors[index],
                                          borderRadius:
                                              const BorderRadius
                                                  .vertical(
                                            top: Radius.circular(6),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceAround,
                          children: _weekDays.map((day) {
                            return Text(
                              day,
                              style: const TextStyle(
                                color: Color(0xFF5A5A78),
                                fontSize: 10,
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Detailed Stats
                  const Text(
                    'Detailed Statistics',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 14),

                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E2A),
                      borderRadius: BorderRadius.circular(16),
                      border:
                          Border.all(color: const Color(0xFF2E2E42)),
                    ),
                    child: Column(
                      children: [
                        _buildStatRow(
                          '📅',
                          'Events This Month',
                          '$_totalEvents',
                          const Color(0xFF6C63FF),
                        ),
                        _buildStatRow(
                          '👤',
                          'New Users This Week',
                          '+${(_totalUsers * 0.1).toInt()}',
                          const Color(0xFF43E8A0),
                        ),
                        _buildStatRow(
                          '✅',
                          'Avg Attendance Rate',
                          '89%',
                          const Color(0xFFFFD166),
                        ),
                        _buildStatRow(
                          '⭐',
                          'Avg Event Rating',
                          '4.7',
                          const Color(0xFFFF6B6B),
                        ),
                        _buildStatRow(
                          '🎯',
                          'Total Registrations',
                          '$_totalRegistrations',
                          const Color(0xFF6C63FF),
                          isLast: true,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Department Breakdown
                  const Text(
                    'Department Breakdown',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 14),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E2A),
                      borderRadius: BorderRadius.circular(16),
                      border:
                          Border.all(color: const Color(0xFF2E2E42)),
                    ),
                    child: Column(
                      children: [
                        _buildDeptBar(
                            'Computer Science', 0.38,
                            const Color(0xFF6C63FF)),
                        const SizedBox(height: 12),
                        _buildDeptBar(
                            'Electronics', 0.24,
                            const Color(0xFFFF6B6B)),
                        const SizedBox(height: 12),
                        _buildDeptBar(
                            'Mechanical', 0.18,
                            const Color(0xFF43E8A0)),
                        const SizedBox(height: 12),
                        _buildDeptBar(
                            'Others', 0.20,
                            const Color(0xFFFFD166)),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),
                ],
              ),
            ),
    );
  }

  Widget _buildStatCard(
    String value,
    String label,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2E2E42)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  color: color,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xFF5A5A78),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(
    String emoji,
    String label,
    String value,
    Color color, {
    bool isLast = false,
  }) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          child: Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFF9898B8),
                    fontSize: 13,
                  ),
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  color: color,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        if (!isLast)
          const Divider(color: Color(0xFF2E2E42), height: 1),
      ],
    );
  }

  Widget _buildDeptBar(String dept, double value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              dept,
              style: const TextStyle(
                color: Color(0xFF9898B8),
                fontSize: 12,
              ),
            ),
            Text(
              '${(value * 100).toInt()}%',
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: value,
            backgroundColor: const Color(0xFF2A2A38),
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 6,
          ),
        ),
      ],
    );
  }
}