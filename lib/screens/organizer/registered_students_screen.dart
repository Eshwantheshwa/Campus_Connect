import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

class RegisteredStudentsScreen extends StatefulWidget {
  /// If provided, only show registrations for this event.
  final String? filterEventId;
  final String? filterEventTitle;

  const RegisteredStudentsScreen({
    super.key,
    this.filterEventId,
    this.filterEventTitle,
  });

  @override
  State<RegisteredStudentsScreen> createState() =>
      _RegisteredStudentsScreenState();
}

class _RegisteredStudentsScreenState extends State<RegisteredStudentsScreen> {
  final _searchController = TextEditingController();
  String _filterStatus = 'All'; // All | Checked In | Pending
  String? _selectedEventId; // null = all events

  final List<Color> _avatarColors = const [
    Color(0xFF6C63FF),
    Color(0xFFFF6B6B),
    Color(0xFF43E8A0),
    Color(0xFFFFD166),
  ];

  @override
  void initState() {
    super.initState();
    _selectedEventId = widget.filterEventId;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUid = Firebase.apps.isNotEmpty
        ? FirebaseAuth.instance.currentUser?.uid ?? ''
        : '';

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
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Registered Students',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600),
            ),
            if (widget.filterEventTitle != null)
              Text(
                widget.filterEventTitle!,
                style:
                    const TextStyle(color: Color(0xFF9898B8), fontSize: 11),
              ),
          ],
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: Firebase.apps.isNotEmpty
            ? FirebaseFirestore.instance.collection('events').snapshots()
            : const Stream<QuerySnapshot<Map<String, dynamic>>>.empty(),
        builder: (context, eventsSnapshot) {
          final allEventDocs = eventsSnapshot.data?.docs ?? [];

          // Organizer's event IDs
          final myEventIds = widget.filterEventId != null
              ? [widget.filterEventId!]
              : allEventDocs
                  .where((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    final orgId = data['organizerId'] as String? ??
                        data['creatorId'] as String? ??
                        '';
                    return currentUid.isEmpty ||
                        orgId == currentUid ||
                        orgId.isEmpty;
                  })
                  .map((e) => e.id)
                  .toList();

          final myEvents = {
            for (var doc in allEventDocs.where((e) => myEventIds.contains(e.id)))
              doc.id:
                  (doc.data() as Map<String, dynamic>)['title'] ?? 'Untitled'
          };

          return StreamBuilder<QuerySnapshot>(
            stream: Firebase.apps.isNotEmpty
                ? FirebaseFirestore.instance
                    .collection('registrations')
                    .orderBy('registeredAt', descending: true)
                    .snapshots()
                : const Stream<QuerySnapshot<Map<String, dynamic>>>.empty(),
            builder: (context, regSnapshot) {
              if (regSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: Color(0xFF6C63FF),
                  ),
                );
              }

              final allRegs = regSnapshot.data?.docs ?? [];

              // Filter to this organizer's events
              final filteredByEvent = _selectedEventId != null
                  ? allRegs.where((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      return (data['eventId'] as String? ?? '') ==
                          _selectedEventId;
                    }).toList()
                  : allRegs.where((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      final eid = data['eventId'] as String? ?? '';
                      return myEventIds.isEmpty || myEventIds.contains(eid);
                    }).toList();

              // Apply status filter
              final filteredByStatus = _filterStatus == 'All'
                  ? filteredByEvent
                  : filteredByEvent.where((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      final isPresent = data['isPresent'] as bool? ?? false;
                      return _filterStatus == 'Checked In'
                          ? isPresent
                          : !isPresent;
                    }).toList();

              // Apply search
              final query = _searchController.text.toLowerCase();
              final displayList = filteredByStatus.where((doc) {
                final data = doc.data() as Map<String, dynamic>;
                final name = (data['userName'] ?? '').toString().toLowerCase();
                final team = (data['teamName'] ?? '').toString().toLowerCase();
                final dept = (data['userDept'] ?? '').toString().toLowerCase();
                return query.isEmpty ||
                    name.contains(query) ||
                    team.contains(query) ||
                    dept.contains(query);
              }).toList();

              final totalCount = filteredByEvent.length;
              final checkedInCount = filteredByEvent.where((doc) {
                final data = doc.data() as Map<String, dynamic>;
                return data['isPresent'] == true;
              }).length;
              final pendingCount = totalCount - checkedInCount;

              return Column(
                children: [
                  // ── Stats row ──────────────────────────────────────────
                  Padding(
                    padding:
                        const EdgeInsets.fromLTRB(20, 4, 20, 0),
                    child: Row(
                      children: [
                        _statChip(
                            '$totalCount', 'Total', const Color(0xFF6C63FF)),
                        const SizedBox(width: 8),
                        _statChip('$checkedInCount', 'Checked In',
                            const Color(0xFF43E8A0)),
                        const SizedBox(width: 8),
                        _statChip(
                            '$pendingCount', 'Pending', const Color(0xFFFFD166)),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // ── Event filter chips (only if viewing all events) ────
                  if (widget.filterEventId == null && myEvents.isNotEmpty)
                    SizedBox(
                      height: 36,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding:
                            const EdgeInsets.symmetric(horizontal: 20),
                        children: [
                          _eventChip(null, 'All Events', myEvents),
                          ...myEvents.entries.map(
                            (e) => _eventChip(e.key, e.value, myEvents),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 10),

                  // ── Status + Search bar ────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        // Status filter tabs
                        Row(
                          children: ['All', 'Checked In', 'Pending']
                              .map((status) {
                            final selected = _filterStatus == status;
                            return GestureDetector(
                              onTap: () =>
                                  setState(() => _filterStatus = status),
                              child: Container(
                                margin: const EdgeInsets.only(right: 8),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 6),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? const Color(0xFF6C63FF)
                                      : const Color(0xFF1E1E2A),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: selected
                                        ? const Color(0xFF6C63FF)
                                        : const Color(0xFF2E2E42),
                                  ),
                                ),
                                child: Text(
                                  status,
                                  style: TextStyle(
                                    color: selected
                                        ? Colors.white
                                        : const Color(0xFF9898B8),
                                    fontSize: 12,
                                    fontWeight: selected
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 10),

                        // Search
                        Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E1E2A),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                                color: const Color(0xFF2E2E42)),
                          ),
                          child: TextField(
                            controller: _searchController,
                            onChanged: (_) => setState(() {}),
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              hintText: 'Search by name, team, department...',
                              hintStyle:
                                  TextStyle(color: Color(0xFF5A5A78)),
                              prefixIcon: Icon(Icons.search_rounded,
                                  color: Color(0xFF5A5A78)),
                              border: InputBorder.none,
                              contentPadding:
                                  EdgeInsets.symmetric(vertical: 14),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  // ── Student list ───────────────────────────────────────
                  Expanded(
                    child: displayList.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.people_outline_rounded,
                                    size: 52,
                                    color: const Color(0xFF2E2E42)),
                                const SizedBox(height: 12),
                                const Text(
                                  'No students found',
                                  style: TextStyle(
                                      color: Color(0xFF5A5A78),
                                      fontSize: 14),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(
                                20, 4, 20, 20),
                            itemCount: displayList.length,
                            itemBuilder: (context, index) {
                              final doc = displayList[index];
                              final data =
                                  doc.data() as Map<String, dynamic>;
                              final name = data['userName'] ??
                                  data['teamName'] ??
                                  'Student';
                              final dept =
                                  data['userDept'] ?? 'Department';
                              final team = data['teamName'] ?? 'No Team';
                              final isPresent =
                                  data['isPresent'] as bool? ?? false;
                              final teamSize =
                                  data['teamSize'] as int? ?? 1;
                              final diet =
                                  data['dietPreference'] as String? ??
                                      '';
                              final requirements =
                                  data['requirements'] as String? ?? '';
                              final registeredAt =
                                  (data['registeredAt'] as Timestamp?)
                                      ?.toDate();
                              final eventTitle = data['eventTitle'] ??
                                  myEvents[data['eventId']] ??
                                  'Unknown Event';

                              final color =
                                  _avatarColors[name.hashCode.abs() %
                                      _avatarColors.length];
                              final initials = name.length >= 2
                                  ? name.substring(0, 2).toUpperCase()
                                  : name.toUpperCase();

                              return Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1E1E2A),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                      color: const Color(0xFF2E2E42)),
                                ),
                                child: Theme(
                                  data: Theme.of(context).copyWith(
                                    dividerColor: Colors.transparent,
                                  ),
                                  child: ExpansionTile(
                                    tilePadding:
                                        const EdgeInsets.symmetric(
                                            horizontal: 14, vertical: 4),
                                    leading: Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        color:
                                            color.withValues(alpha: 0.2),
                                        borderRadius:
                                            BorderRadius.circular(14),
                                      ),
                                      child: Center(
                                        child: Text(
                                          initials,
                                          style: TextStyle(
                                            color: color,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ),
                                    title: Text(
                                      name as String,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    subtitle: Text(
                                      '$dept • $eventTitle',
                                      style: const TextStyle(
                                          color: Color(0xFF9898B8),
                                          fontSize: 11),
                                    ),
                                    trailing: GestureDetector(
                                      onTap: () async {
                                        await FirebaseFirestore.instance
                                            .collection('registrations')
                                            .doc(doc.id)
                                            .update({
                                          'isPresent': !isPresent,
                                        });
                                      },
                                      child: Container(
                                        padding:
                                            const EdgeInsets.symmetric(
                                                horizontal: 10,
                                                vertical: 5),
                                        decoration: BoxDecoration(
                                          color: (isPresent
                                                  ? const Color(0xFF43E8A0)
                                                  : const Color(
                                                      0xFFFFD166))
                                              .withValues(alpha: 0.15),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                          border: Border.all(
                                            color: (isPresent
                                                    ? const Color(
                                                        0xFF43E8A0)
                                                    : const Color(
                                                        0xFFFFD166))
                                                .withValues(alpha: 0.4),
                                          ),
                                        ),
                                        child: Text(
                                          isPresent
                                              ? 'Checked In'
                                              : 'Pending',
                                          style: TextStyle(
                                            color: isPresent
                                                ? const Color(0xFF43E8A0)
                                                : const Color(0xFFFFD166),
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                            14, 0, 14, 14),
                                        child: Column(
                                          children: [
                                            const Divider(
                                                color: Color(0xFF2E2E42)),
                                            const SizedBox(height: 6),
                                            _detailRow(
                                                Icons.group_rounded,
                                                'Team',
                                                '$team (${teamSize}p)'),
                                            if (diet.isNotEmpty)
                                              _detailRow(
                                                  Icons.restaurant_rounded,
                                                  'Diet',
                                                  diet),
                                            if (requirements.isNotEmpty)
                                              _detailRow(
                                                  Icons.note_rounded,
                                                  'Requirements',
                                                  requirements),
                                            if (registeredAt != null)
                                              _detailRow(
                                                  Icons.schedule_rounded,
                                                  'Registered',
                                                  _formatDate(
                                                      registeredAt)),
                                            const SizedBox(height: 12),
                                            SizedBox(
                                              width: double.infinity,
                                              child: ElevatedButton.icon(
                                                onPressed: () => _awardAchievementDialog(
                                                    context,
                                                    data['userId'] as String? ?? '',
                                                    name as String),
                                                icon: const Icon(Icons.emoji_events_rounded, size: 16),
                                                label: const Text('Award Achievement'),
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: const Color(0xFF6C63FF).withOpacity(0.15),
                                                  foregroundColor: const Color(0xFF6C63FF),
                                                  elevation: 0,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(12),
                                                    side: BorderSide(
                                                      color: const Color(0xFF6C63FF).withOpacity(0.3),
                                                    ),
                                                  ),
                                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _statChip(String value, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Column(
          children: [
            Text(value,
                style: TextStyle(
                    color: color,
                    fontSize: 18,
                    fontWeight: FontWeight.w700)),
            Text(label,
                style: const TextStyle(
                    color: Color(0xFF9898B8), fontSize: 10)),
          ],
        ),
      ),
    );
  }

  Widget _eventChip(
      String? eventId, String title, Map<String, dynamic> myEvents) {
    final selected = _selectedEventId == eventId;
    return GestureDetector(
      onTap: () => setState(() => _selectedEventId = eventId),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFF6C63FF)
              : const Color(0xFF1E1E2A),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? const Color(0xFF6C63FF)
                : const Color(0xFF2E2E42),
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: selected ? Colors.white : const Color(0xFF9898B8),
            fontSize: 12,
            fontWeight:
                selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 14, color: const Color(0xFF5A5A78)),
          const SizedBox(width: 6),
          Text('$label: ',
              style: const TextStyle(
                  color: Color(0xFF5A5A78), fontSize: 12)),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                  color: Color(0xFF9898B8),
                  fontSize: 12,
                  fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final h = dt.hour > 12 ? dt.hour - 12 : dt.hour;
    final amPm = dt.hour >= 12 ? 'PM' : 'AM';
    final m = dt.minute.toString().padLeft(2, '0');
    return '${dt.day} ${months[dt.month - 1]} ${dt.year} · $h:$m $amPm';
  }

  Future<void> _awardAchievementDialog(
      BuildContext context, String studentUserId, String studentName) async {
    if (studentUserId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cannot award achievement: Unknown User ID')),
      );
      return;
    }

    final presetTags = [
      'Top Participant',
      'MVP',
      'Early Bird',
      'Helper',
      'Creative Thinker',
    ];
    String? selectedTag;
    final customTagController = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1E1E2A),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              title: Text(
                'Award to $studentName',
                style: const TextStyle(color: Colors.white, fontSize: 18),
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Select a preset tag:',
                        style: TextStyle(color: Color(0xFF9898B8), fontSize: 13),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: presetTags.map((tag) {
                          final isSelected = selectedTag == tag;
                          return ChoiceChip(
                            label: Text(tag),
                            selected: isSelected,
                            onSelected: (val) {
                              setState(() {
                                selectedTag = val ? tag : null;
                                customTagController.clear();
                              });
                            },
                            backgroundColor: const Color(0xFF0F0F13),
                            selectedColor: const Color(0xFF6C63FF).withOpacity(0.2),
                            labelStyle: TextStyle(
                              color: isSelected
                                  ? const Color(0xFF6C63FF)
                                  : const Color(0xFF9898B8),
                              fontSize: 12,
                            ),
                            side: BorderSide(
                              color: isSelected
                                  ? const Color(0xFF6C63FF)
                                  : const Color(0xFF2E2E42),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Or enter a custom tag:',
                        style: TextStyle(color: Color(0xFF9898B8), fontSize: 13),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: customTagController,
                        style: const TextStyle(color: Colors.white),
                        onChanged: (val) {
                          if (val.isNotEmpty && selectedTag != null) {
                            setState(() => selectedTag = null);
                          }
                        },
                        decoration: InputDecoration(
                          hintText: 'E.g. Code Ninja',
                          hintStyle: const TextStyle(color: Color(0xFF5A5A78)),
                          filled: true,
                          fillColor: const Color(0xFF0F0F13),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel',
                      style: TextStyle(color: Color(0xFF9898B8))),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final tagToAward = selectedTag ?? customTagController.text.trim();
                    if (tagToAward.isEmpty) return;

                    Navigator.pop(ctx);
                    try {
                      await FirebaseFirestore.instance
                          .collection('users')
                          .doc(studentUserId)
                          .update({
                        'achievements': FieldValue.arrayUnion([tagToAward]),
                      });
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content: Text('Awarded "$tagToAward" to $studentName!'),
                            backgroundColor: const Color(0xFF43E8A0),
                            behavior: SnackBarBehavior.floating),
                      );
                    } catch (e) {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content: Text('Failed to award achievement: $e'),
                            backgroundColor: const Color(0xFFFF6B6B),
                            behavior: SnackBarBehavior.floating),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6C63FF),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('Award'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
