import 'package:flutter/material.dart';

class DocumentScreen extends StatelessWidget {
  final String title;
  final String content;

  const DocumentScreen({super.key, required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F13),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Color(0xFF9898B8)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(title,
          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Text(
          content,
          style: const TextStyle(color: Color(0xFF9898B8), fontSize: 14, height: 1.6),
        ),
      ),
    );
  }
}

const String dummyTerms = '''
Terms of Service

1. Acceptance of Terms
By accessing or using CampusConnect, you agree to be bound by these Terms of Service.

2. User Responsibilities
You are responsible for maintaining the confidentiality of your account credentials and for all activities that occur under your account.

3. Acceptable Use
You agree not to use the app to post harmful, abusive, or illegal content. We reserve the right to suspend accounts that violate these guidelines.

4. Intellectual Property
All content on CampusConnect is the property of CampusConnect and its licensors. You may not copy or distribute it without permission.

5. Modifications
We may update these terms occasionally. Continued use of the app constitutes acceptance of the modified terms.
''';

const String dummyPrivacy = '''
Privacy Policy

1. Information We Collect
We collect personal data you provide, such as your name, email, and student ID, to offer campus-related services.

2. How We Use Your Data
Your data is used to personalize your experience, manage events, and communicate updates. 

3. Data Sharing
We do not sell your personal data. We may share information with university administration when required for official events.

4. Security
We implement standard security measures to protect your data, but no system is 100% secure.

5. Your Rights
You can request account deletion or data exports by contacting support.
''';
