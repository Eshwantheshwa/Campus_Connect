import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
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

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _searchController =
        TextEditingController(text: widget.initialQuery);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  IconData _getIconForString(String? iconName) {
    switch (iconName) {
      case 'computer': return Icons.computer_rounded;
      case 'theater': return Icons.theater_comedy_rounded;
      case 'sports': return Icons.sports_soccer_rounded;
      case 'camera': return Icons.camera_alt_rounded;
      case 'music': return Icons.music_note_rounded;
      case 'rocket': return Icons.rocket_launch_rounded;
      default: return Icons.event_rounded;
    }
  }

  Color _getColorForString(String? colorString) {
    try {
      if (colorString != null && colorString.isNotEmpty) {
        return Color(int.parse(colorString.replaceFirst('#', '0xFF')));
      }
    } catch (_) {}
    return const Color(0xFF6C63FF);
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
          tabs: const [
            Tab(text: 'Events'),
            Tab(text: 'Clubs'),
          ],
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: TabBarView(
            controller: _tabController,
        children: [
          // Events Tab
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('events').snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator(color: Color(0xFF6C63FF)));
              }
              final query = _searchController.text.toLowerCase();
              final allDocs = snapshot.data?.docs ?? [];
              final filteredEvents = allDocs.where((doc) {
                final data = doc.data() as Map<String, dynamic>;
                final title = (data['title'] ?? '').toString().toLowerCase();
                final tag = (data['tag'] ?? '').toString().toLowerCase();
                return query.isEmpty || title.contains(query) || tag.contains(query);
              }).toList();

              if (filteredEvents.isEmpty) {
                return const Center(
                    child: Text('No events found', style: TextStyle(color: Color(0xFF5A5A78))));
              }

              return ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: filteredEvents.length,
                itemBuilder: (context, index) {
                  final doc = filteredEvents[index];
                  final event = doc.data() as Map<String, dynamic>;
                  event['id'] = doc.id; // required for detail screen updates
                  
                  final title = event['title'] ?? 'Untitled';
                  final date = event['date'] ?? 'TBA';
                  final venue = event['venue'] ?? 'TBA';
                  final tag = event['tag'] ?? 'Event';
                  final color = _getColorForString(event['color']);
                  final icon = _getIconForString(event['icon']);

                  return GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EventDetailScreen(event: event),
                      ),
                    ),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E1E2A),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFF2E2E42)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(icon, color: color, size: 24),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '$date • $venue',
                                  style: const TextStyle(
                                    color: Color(0xFF9898B8),
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              tag,
                              style: TextStyle(
                                color: color,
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
              );
            },
          ),

          // Clubs Tab
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('clubs').snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator(color: Color(0xFF6C63FF)));
              }
              final query = _searchController.text.toLowerCase();
              final allDocs = snapshot.data?.docs ?? [];
              final filteredClubs = allDocs.where((doc) {
                final data = doc.data() as Map<String, dynamic>;
                final name = (data['name'] ?? '').toString().toLowerCase();
                return query.isEmpty || name.contains(query);
              }).toList();

              if (filteredClubs.isEmpty) {
                return const Center(
                    child: Text('No clubs found', style: TextStyle(color: Color(0xFF5A5A78))));
              }

              return ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: filteredClubs.length,
                itemBuilder: (context, index) {
                  final doc = filteredClubs[index];
                  final club = doc.data() as Map<String, dynamic>;
                  final name = club['name'] ?? 'Club';
                  final members = club['members'] ?? 0;
                  final color = _getColorForString(club['color']);
                  final icon = _getIconForString(club['icon']);

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E2A),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFF2E2E42)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(icon, color: color, size: 24),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(name,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  )),
                              Text(
                                  '$members members',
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
                            borderRadius: BorderRadius.circular(20),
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
              );
            },
          ),
        ],
      ),
        ),
      ),
    );
  }
}