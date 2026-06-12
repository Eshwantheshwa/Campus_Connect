import 'package:flutter/material.dart';
import 'events/event_detail_screen.dart';

class SearchResultsScreen extends StatefulWidget {
  final String initialQuery;
  const SearchResultsScreen({
    super.key,
    this.initialQuery = '',
  });

  @override
  State<SearchResultsScreen> createState() =>
      _SearchResultsScreenState();
}

class _SearchResultsScreenState
    extends State<SearchResultsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late TextEditingController _searchController;

  final List<Map<String, dynamic>> _events = [
    {
      'icon': Icons.computer_rounded,
      'title': 'Hackathon 2025',
      'date': 'May 15–16',
      'venue': 'CSE Block B',
      'color': Color(0xFF6C63FF),
      'tag': 'Tech',
    },
    {
      'icon': Icons.camera_alt_rounded,
      'title': 'Photography Workshop',
      'date': 'May 18',
      'venue': 'Media Lab',
      'color': Color(0xFFFF6B6B),
      'tag': 'Arts',
    },
    {
      'icon': Icons.music_note_rounded,
      'title': 'Cultural Night 2025',
      'date': 'May 20',
      'venue': 'Main Hall',
      'color': Color(0xFFFFD166),
      'tag': 'Social',
    },
  ];

  final List<Map<String, dynamic>> _clubs = [
    {
      'icon': Icons.computer_rounded,
      'name': 'CS Club',
      'members': 248,
      'color': Color(0xFF6C63FF),
    },
    {
      'icon': Icons.camera_alt_rounded,
      'name': 'Photography Club',
      'members': 132,
      'color': Color(0xFFFFD166),
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _searchController =
        TextEditingController(text: widget.initialQuery);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filteredEvents {
    if (_searchController.text.isEmpty) return _events;
    return _events.where((e) => (e['title'] as String)
        .toLowerCase()
        .contains(_searchController.text.toLowerCase()))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F13),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A24),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded,
              color: Color(0xFF9898B8)),
          onPressed: () => Navigator.pop(context),
        ),
        title: TextField(
          controller: _searchController,
          autofocus: true,
          onChanged: (_) => setState(() {}),
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Search events, clubs, people...',
            hintStyle: TextStyle(color: Color(0xFF5A5A78)),
            border: InputBorder.none,
          ),
        ),
        actions: [
          if (_searchController.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear_rounded,
                  color: Color(0xFF9898B8)),
              onPressed: () {
                setState(() => _searchController.clear());
              },
            ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFF6C63FF),
          labelColor: const Color(0xFF6C63FF),
          unselectedLabelColor: const Color(0xFF9898B8),
          tabs: [
            Tab(text:
                'Events (${_filteredEvents.length})'),
            Tab(text: 'Clubs (${_clubs.length})'),
            const Tab(text: 'People'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Events Tab
          _filteredEvents.isEmpty
              ? const Center(
                  child: Text('No events found',
                    style: TextStyle(
                        color: Color(0xFF5A5A78))))
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: _filteredEvents.length,
                  itemBuilder: (context, index) {
                    final event = _filteredEvents[index];
                    return GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              EventDetailScreen(event: event),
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
                        child: Row(
                          children: [
                            Container(
                              width: 48, height: 48,
                              decoration: BoxDecoration(
                                color: (event['color'] as Color)
                                    .withValues(alpha: 0.15),
                                borderRadius:
                                    BorderRadius.circular(14),
                              ),
                              child: Icon(
                                event['icon'] as IconData,
                                color: event['color'] as Color,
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
                                    event['title'] as String,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                      fontWeight:
                                          FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${event['date']} • ${event['venue']}',
                                    style: const TextStyle(
                                      color: Color(0xFF9898B8),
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
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: (event['color'] as Color)
                                    .withValues(alpha: 0.15),
                                borderRadius:
                                    BorderRadius.circular(20),
                              ),
                              child: Text(
                                event['tag'] as String,
                                style: TextStyle(
                                  color:
                                      event['color'] as Color,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

          // Clubs Tab
          ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: _clubs.length,
            itemBuilder: (context, index) {
              final club = _clubs[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E2A),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: const Color(0xFF2E2E42)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48, height: 48,
                      decoration: BoxDecoration(
                        color: (club['color'] as Color)
                            .withValues(alpha: 0.15),
                        borderRadius:
                            BorderRadius.circular(14),
                      ),
                      child: Icon(
                        club['icon'] as IconData,
                        color: club['color'] as Color,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(club['name'] as String,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            )),
                          Text(
                            '${club['members']} members',
                            style: const TextStyle(
                                color: Color(0xFF9898B8),
                                fontSize: 11)),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6C63FF),
                        borderRadius:
                            BorderRadius.circular(20),
                      ),
                      child: const Text('+ Join',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              );
            },
          ),

          // People Tab
          const Center(
            child: Text('Search for people coming soon',
              style: TextStyle(color: Color(0xFF5A5A78))),
          ),
        ],
      ),
    );
  }
}