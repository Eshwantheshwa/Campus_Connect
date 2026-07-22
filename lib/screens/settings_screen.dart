import 'package:flutter/material.dart';
import 'settings/privacy_settings_screen.dart';
import 'settings/storage_data_screen.dart';
import 'settings/document_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _pushNotifications = true;
  bool _emailAlerts = true;
  bool _darkMode = true;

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
        title: const Text('Settings',
          style: TextStyle(color: Colors.white,
              fontSize: 18, fontWeight: FontWeight.w600)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Preferences
            _buildSectionTitle('Preferences'),
            _buildToggleCard('Push Notifications',
                'Get notified about events',
                Icons.notifications_rounded,
                const Color(0xFF6C63FF),
                _pushNotifications,
                (val) => setState(
                    () => _pushNotifications = val)),
            _buildToggleCard('Email Alerts',
                'Receive event updates via email',
                Icons.email_outlined,
                const Color(0xFF43E8A0),
                _emailAlerts,
                (val) => setState(
                    () => _emailAlerts = val)),
            _buildToggleCard('Dark Mode',
                'Use dark theme',
                Icons.dark_mode_outlined,
                const Color(0xFFFFD166),
                _darkMode,
                (val) => setState(
                    () => _darkMode = val)),
            const SizedBox(height: 20),

            // Account
            _buildSectionTitle('Account'),
            _buildNavCard('Privacy Settings',
                Icons.privacy_tip_outlined,
                const Color(0xFF6C63FF),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivacySettingsScreen())),
            ),
            _buildNavCard('Language',
                Icons.language_rounded,
                const Color(0xFF43E8A0),
                trailing: 'English',
                onTap: () => _showLanguagePicker(context),
            ),
            _buildNavCard('Storage & Data',
                Icons.storage_rounded,
                const Color(0xFFFFD166),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StorageDataScreen())),
            ),
            const SizedBox(height: 20),

            // About
            _buildSectionTitle('About'),
            _buildNavCard('Terms of Service',
                Icons.description_outlined,
                const Color(0xFF9898B8),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DocumentScreen(title: 'Terms of Service', content: dummyTerms))),
            ),
            _buildNavCard('Privacy Policy',
                Icons.policy_outlined,
                const Color(0xFF9898B8),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DocumentScreen(title: 'Privacy Policy', content: dummyPrivacy))),
            ),
            _buildNavCard('Licenses',
                Icons.info_outline_rounded,
                const Color(0xFF9898B8),
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: 'CampusConnect',
                  applicationVersion: '2.4.1',
                  applicationIcon: const Icon(Icons.school_rounded, size: 48, color: Color(0xFF6C63FF)),
                ),
            ),
            const SizedBox(height: 20),

            // Version
            Center(
              child: Column(
                children: [
                  const Text('CampusConnect',
                    style: TextStyle(
                        color: Color(0xFF9898B8),
                        fontSize: 13,
                        fontWeight: FontWeight.w500)),
                  const Text('Version 2.4.1',
                    style: TextStyle(
                        color: Color(0xFF5A5A78),
                        fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  void _showLanguagePicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E2A),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Select Language', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 16),
              ListTile(
                title: const Text('English', style: TextStyle(color: Colors.white)),
                trailing: const Icon(Icons.check_circle_rounded, color: Color(0xFF6C63FF)),
                onTap: () => Navigator.pop(context),
              ),
              ListTile(
                title: const Text('Spanish', style: TextStyle(color: Color(0xFF9898B8))),
                onTap: () => Navigator.pop(context),
              ),
              ListTile(
                title: const Text('French', style: TextStyle(color: Color(0xFF9898B8))),
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(title,
        style: const TextStyle(
            color: Color(0xFF6C63FF),
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 1)),
    );
  }

  Widget _buildToggleCard(
    String title,
    String subtitle,
    IconData icon,
    Color color,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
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
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w500)),
                Text(subtitle,
                  style: const TextStyle(
                      color: Color(0xFF9898B8),
                      fontSize: 11)),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: const Color(0xFF6C63FF),
          ),
        ],
      ),
    );
  }

  Widget _buildNavCard(
    String title,
    IconData icon,
    Color color, {
    String? trailing,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2A),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF2E2E42)),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap ?? () {},
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w500)),
                ),
                if (trailing != null)
                  Text(trailing,
                    style: const TextStyle(
                        color: Color(0xFF9898B8), fontSize: 12)),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward_ios_rounded,
                    color: Color(0xFF5A5A78), size: 14),
              ],
            ),
          ),
        ),
      ),
    );
  }
}