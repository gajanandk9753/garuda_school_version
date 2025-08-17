import 'package:flutter/material.dart';

class CommunityGuidelines extends StatelessWidget {
  const CommunityGuidelines({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Community Guidelines"),
        backgroundColor: Color(0xFFACD4FB),
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Welcome to Garuda Scanner App!",
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Text(
                "This application is designed to help authorized personnel scan and record attendance for employees or students using QR codes. To maintain system security, transparency, and compliance with Indian IT laws, please follow these guidelines:",
              ),
              const SizedBox(height: 12),
              _buildBulletPoint("Use this app strictly for official scanning purposes. Personal or unauthorized use is prohibited."),
              _buildBulletPoint("Only authorized security guards or gatekeepers should operate this app."),
              _buildBulletPoint("Ensure accurate check-in/check-out status during scanning. Do not scan fake or tampered QR codes."),
              _buildBulletPoint("Never share or misuse personal data visible through QR codes, such as name, DOB, or ID."),
              _buildBulletPoint("Immediately report any system misuse, fake IDs, or technical issues to your admin or IT authority."),
              const SizedBox(height: 20),
              const Text(
                "Non-compliance may result in revocation of access and possible disciplinary or legal action.",
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red),
              ),
              const SizedBox(height: 20),
              const Text(
                "For any technical support or clarification, contact your supervisor or the IT department.",
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBulletPoint(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("• ", style: TextStyle(fontSize: 20)),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
