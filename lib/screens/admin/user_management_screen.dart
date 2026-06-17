import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() =>
      _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  final _searchController = TextEditingController();
  String _selectedFilter = 'All';

  final List<String> _filters = [
    'All',
    'Students',
    'Organizers',
    'Suspended',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
          'User Management',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                // Search Bar
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E2A),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF2E2E42)),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      hintText: 'Search users...',
                      hintStyle: TextStyle(color: Color(0xFF5A5A78)),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: Color(0xFF5A5A78),
                      ),
                      border: InputBorder.none,
                      contentPadding:
                          EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _filters.map((filter) {
                      final isActive = _selectedFilter == filter;
                      return GestureDetector(
                        onTap: () =>
                            setState(() => _selectedFilter = filter),
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: isActive
                                ? const Color(0xFF6C63FF)
                                    .withValues(alpha: 0.2)
                                : const Color(0xFF1E1E2A),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isActive
                                  ? const Color(0xFF6C63FF)
                                  : const Color(0xFF2E2E42),
                            ),
                          ),
                          child: Text(
                            filter,
                            style: TextStyle(
                              color: isActive
                                  ? const Color(0xFF6C63FF)
                                  : const Color(0xFF9898B8),
                              fontSize: 12,
                              fontWeight: isActive
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),

          // Users List from Firestore
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF6C63FF),
                    ),
                  );
                }

                if (!snapshot.hasData ||
                    snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Text(
                      'No users found',
                      style: TextStyle(color: Color(0xFF5A5A78)),
                    ),
                  );
                }

                var users = snapshot.data!.docs;

                // Filter by search
                if (_searchController.text.isNotEmpty) {
                  users = users.where((doc) {
                    final data =
                        doc.data() as Map<String, dynamic>;
                    final name = (data['name'] as String? ?? '')
                        .toLowerCase();
                    return name.contains(
                      _searchController.text.toLowerCase(),
                    );
                  }).toList();
                }

                // Filter by role
                if (_selectedFilter != 'All') {
                  users = users.where((doc) {
                    final data =
                        doc.data() as Map<String, dynamic>;
                    final role =
                        data['role'] as String? ?? 'student';
                    final status =
                        data['status'] as String? ?? 'active';
                    if (_selectedFilter == 'Students') {
                      return role == 'student';
                    } else if (_selectedFilter == 'Organizers') {
                      return role == 'organizer';
                    } else if (_selectedFilter == 'Suspended') {
                      return status == 'suspended';
                    }
                    return true;
                  }).toList();
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                  ),
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    final data = users[index].data()
                        as Map<String, dynamic>;
                    final name =
                        data['name'] as String? ?? 'Unknown';
                    final email =
                        data['email'] as String? ?? '';
                    final role =
                        data['role'] as String? ?? 'student';
                    final department =
                        data['department'] as String? ?? '';
                    final status =
                        data['status'] as String? ?? 'active';
                    final initials = name.length >= 2
                        ? name.substring(0, 2).toUpperCase()
                        : name.toUpperCase();

                    Color statusColor;
                    String statusText;
                    if (status == 'suspended') {
                      statusColor = const Color(0xFFFF6B6B);
                      statusText = 'Suspended';
                    } else if (role == 'organizer') {
                      statusColor = const Color(0xFF6C63FF);
                      statusText = 'Organizer';
                    } else if (role == 'admin') {
                      statusColor = const Color(0xFFFF6B6B);
                      statusText = 'Admin';
                    } else {
                      statusColor = const Color(0xFF43E8A0);
                      statusText = 'Active';
                    }

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E1E2A),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFF2E2E42),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: const Color(0xFF6C63FF),
                              borderRadius:
                                  BorderRadius.circular(14),
                            ),
                            child: Center(
                              child: Text(
                                initials,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '$department • $email',
                                  style: const TextStyle(
                                    color: Color(0xFF9898B8),
                                    fontSize: 11,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () =>
                                _showUserActions(context, users[index].id, data),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    statusColor.withValues(alpha: 0.15),
                                borderRadius:
                                    BorderRadius.circular(20),
                                border: Border.all(
                                  color:
                                      statusColor.withValues(alpha: 0.3),
                                ),
                              ),
                              child: Text(
                                statusText,
                                style: TextStyle(
                                  color: statusColor,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showUserActions(
    BuildContext context,
    String userId,
    Map<String, dynamic> userData,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E2A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFF2E2E42),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              userData['name'] as String? ?? 'User',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 20),
            _buildActionButton(
              icon: Icons.admin_panel_settings_rounded,
              label: 'Make Organizer',
              color: const Color(0xFF6C63FF),
              onTap: () async {
                await FirebaseFirestore.instance
                    .collection('users')
                    .doc(userId)
                    .update({'role': 'organizer'});
                if (context.mounted) Navigator.pop(context);
              },
            ),
            const SizedBox(height: 10),
            _buildActionButton(
              icon: Icons.block_rounded,
              label: 'Suspend User',
              color: const Color(0xFFFFD166),
              onTap: () async {
                await FirebaseFirestore.instance
                    .collection('users')
                    .doc(userId)
                    .update({'status': 'suspended'});
                if (context.mounted) Navigator.pop(context);
              },
            ),
            const SizedBox(height: 10),
            _buildActionButton(
              icon: Icons.delete_rounded,
              label: 'Delete User',
              color: const Color(0xFFFF6B6B),
              onTap: () async {
                await FirebaseFirestore.instance
                    .collection('users')
                    .doc(userId)
                    .delete();
                if (context.mounted) Navigator.pop(context);
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}