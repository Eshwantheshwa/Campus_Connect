import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';

class EditProfileScreen extends StatefulWidget {
  final Map<String, dynamic> userData;
  const EditProfileScreen({super.key, required this.userData});

  @override
  State<EditProfileScreen> createState() =>
      _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _nameController;
  late TextEditingController _studentIdController;
  String _selectedDepartment = 'Computer Science';
  final List<String> _selectedInterests = ['Tech'];
  bool _isLoading = false;

  final List<String> _departments = [
    'Computer Science', 'Electronics', 'Mechanical',
    'Civil', 'Information Technology', 'Business Administration',
  ];

  final List<String> _interests = [
    'Tech', 'Sports', 'Music', 'Arts',
    'Social', 'Academic', 'Gaming',
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
        text: widget.userData['name'] as String? ?? '');
    _studentIdController = TextEditingController(
        text: widget.userData['studentId'] as String? ?? '');
    _selectedDepartment =
        widget.userData['department'] as String? ??
            'Computer Science';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _studentIdController.dispose();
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
          icon: const Icon(Icons.arrow_back_ios_rounded,
              color: Color(0xFF9898B8)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Edit Profile',
          style: TextStyle(color: Colors.white,
              fontSize: 18, fontWeight: FontWeight.w600)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar
            Center(
              child: Stack(
                children: [
                  Container(
                    width: 80, height: 80,
                    decoration: BoxDecoration(
                      color: const Color(0xFF6C63FF),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Center(
                      child: Text(
                        _nameController.text.isNotEmpty
                            ? _nameController.text
                                .substring(0, 2)
                                .toUpperCase()
                            : 'U',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0, right: 0,
                    child: Container(
                      width: 28, height: 28,
                      decoration: BoxDecoration(
                        color: const Color(0xFF43E8A0),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.edit_rounded,
                          color: Colors.white, size: 14),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Name
            _buildLabel('Full Name'),
            _buildTextField(
              controller: _nameController,
              hint: 'Enter your full name',
              icon: Icons.person_outline_rounded,
            ),
            const SizedBox(height: 16),

            // Student ID
            _buildLabel('Student ID'),
            _buildTextField(
              controller: _studentIdController,
              hint: 'Enter your student ID',
              icon: Icons.badge_outlined,
            ),
            const SizedBox(height: 16),

            // Department
            _buildLabel('Department'),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E2A),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: const Color(0xFF2E2E42)),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedDepartment,
                  dropdownColor: const Color(0xFF1E1E2A),
                  style: const TextStyle(color: Colors.white),
                  isExpanded: true,
                  items: _departments.map((dept) {
                    return DropdownMenuItem(
                        value: dept, child: Text(dept));
                  }).toList(),
                  onChanged: (val) => setState(
                      () => _selectedDepartment = val!),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Interests
            _buildLabel('Interests'),
            Wrap(
              spacing: 8, runSpacing: 8,
              children: _interests.map((interest) {
                final isSelected =
                    _selectedInterests.contains(interest);
                return GestureDetector(
                  onTap: () => setState(() {
                    isSelected
                        ? _selectedInterests.remove(interest)
                        : _selectedInterests.add(interest);
                  }),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF6C63FF)
                              .withValues(alpha: 0.2)
                          : const Color(0xFF1E1E2A),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF6C63FF)
                            : const Color(0xFF2E2E42),
                      ),
                    ),
                    child: Text(interest,
                      style: TextStyle(
                        color: isSelected
                            ? const Color(0xFF6C63FF)
                            : const Color(0xFF9898B8),
                        fontSize: 12,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w400,
                      )),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 32),

            // Save Button
            SizedBox(
              width: double.infinity, height: 54,
              child: ElevatedButton(
                onPressed: _isLoading
                    ? null
                    : () async {
                        final navigator = Navigator.of(context);
                        final auth = context.read<AuthService>();
                        setState(() => _isLoading = true);
                        await auth.updateUserData(
                          name: _nameController.text,
                          studentId: _studentIdController.text,
                          department: _selectedDepartment,
                        );
                        navigator.pop();
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C63FF),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 24, height: 24,
                        child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2))
                    : const Text('Save Changes',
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

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text,
        style: const TextStyle(
            color: Color(0xFF9898B8),
            fontSize: 13, fontWeight: FontWeight.w500)),
    );
  }

  Widget _buildTextField({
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
}