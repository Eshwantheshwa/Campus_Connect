import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  int _selectedDay = 15;
  final int _currentYear = 2025;

  final List<String> _monthDays = [
    'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'
  ];

  Color _getColorForString(String? colorString) {
    try {
      if (colorString != null && colorString.isNotEmpty) {
        return Color(int.parse(colorString.replaceFirst('#', '0xFF')));
      }
    } catch (_) {}
    return const Color(0xFF6C63FF);
  }

  int? _extractDay(String dateStr) {
    final regExp = RegExp(r'\d+');
    final match = regExp.firstMatch(dateStr);
    if (match != null) {
      return int.tryParse(match.group(0)!);
    }
    return null;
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
        title: const Text('Event Calendar',
            style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600)),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('events').snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator(color: Color(0xFF6C63FF)));
              }

              // Process events from Firestore
              final Map<int, List<Map<String, dynamic>>> eventsByDay = {};
              if (snapshot.hasData) {
                for (var doc in snapshot.data!.docs) {
                  final data = doc.data() as Map<String, dynamic>;
                  final dateStr = data['date']?.toString() ?? '';
                  final day = _extractDay(dateStr);
                  
                  if (day != null) {
                    if (!eventsByDay.containsKey(day)) {
                      eventsByDay[day] = [];
                    }
                    eventsByDay[day]!.add({
                      'title': data['title'] ?? 'Event',
                      'color': _getColorForString(data['color']),
                      'fullDate': dateStr,
                    });
                  }
                }
              }

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.chevron_left_rounded,
                              color: Color(0xFF9898B8)),
                          onPressed: () {},
                        ),
                        Text('May $_currentYear',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600)),
                        IconButton(
                          icon: const Icon(Icons.chevron_right_rounded,
                              color: Color(0xFF9898B8)),
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: _monthDays
                          .map((day) => SizedBox(
                                width: 36,
                                child: Text(day,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                        color: Color(0xFF5A5A78),
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500)),
                              ))
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 7,
                        childAspectRatio: 1,
                      ),
                      itemCount: 35,
                      itemBuilder: (context, index) {
                        final day = index - 2;
                        if (day <= 0 || day > 31) {
                          return const SizedBox();
                        }
                        final isToday = day == 15;
                        final isSelected = day == _selectedDay;
                        final hasEvent = eventsByDay.containsKey(day);

                        return GestureDetector(
                          onTap: () => setState(() => _selectedDay = day),
                          child: Container(
                            margin: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFF6C63FF)
                                  : isToday
                                      ? const Color(0xFF6C63FF).withValues(alpha: 0.2)
                                      : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              border: isToday && !isSelected
                                  ? Border.all(color: const Color(0xFF6C63FF))
                                  : null,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text('$day',
                                    style: TextStyle(
                                      color: isSelected
                                          ? Colors.white
                                          : hasEvent
                                              ? const Color(0xFF43E8A0)
                                              : const Color(0xFF9898B8),
                                      fontSize: 12,
                                      fontWeight: isSelected || isToday
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                    )),
                                if (hasEvent)
                                  Container(
                                    width: 4,
                                    height: 4,
                                    margin: const EdgeInsets.only(top: 2),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? Colors.white
                                          : const Color(0xFF43E8A0),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const Divider(color: Color(0xFF2E2E42), height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        Text('Events on May $_selectedDay',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: eventsByDay.containsKey(_selectedDay) && eventsByDay[_selectedDay]!.isNotEmpty
                        ? ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            itemCount: eventsByDay[_selectedDay]!.length,
                            itemBuilder: (context, index) {
                              final event = eventsByDay[_selectedDay]![index];
                              return Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1E1E2A),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: const Color(0xFF2E2E42)),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 4,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: event['color'] as Color,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            event['title'] as String,
                                            style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            event['fullDate'] as String,
                                            style: const TextStyle(
                                                color: Color(0xFF9898B8),
                                                fontSize: 11),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          )
                        : const Center(
                            child: Text('No events on this day',
                                style: TextStyle(
                                    color: Color(0xFF5A5A78), fontSize: 14)),
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
