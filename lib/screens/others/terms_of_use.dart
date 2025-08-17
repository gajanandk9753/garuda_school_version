import 'package:flutter/material.dart';

class TermsOfUse extends StatelessWidget {
  const TermsOfUse({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Terms of Use"),
        backgroundColor: const Color(0xFFACD4FB),
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Terms of Use",
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _buildNumberedPoint(1, "Purpose:\nThe Garuda Scanner App is designed for QR-based attendance logging and will sync check-in/out data to the cloud (Firestore)."),
              const SizedBox(height: 12),
              _buildNumberedPoint(2, "Data Collected:\nUpon each scan, we collect:\n• QR Code details (Name, DOB, ID)\n• Entry Type (IN/OUT)\n• Timestamp\n"),
              const SizedBox(height: 12),
              _buildNumberedPoint(3, "Consent:\nBy using this app, you acknowledge that all scan actions are recorded and may be reviewed by authorized organization personnel."),
              const SizedBox(height: 12),
              _buildNumberedPoint(4, "Security Compliance:\nIn accordance with the IT Act 2000 and its Reasonable Security Practices Rules (2011), all personal data is encrypted and access-controlled."),
              const SizedBox(height: 12),
              _buildNumberedPoint(5, "Misuse and Termination:\nMisuse of the app (e.g., fake check-ins, sharing QR screenshots) can lead to your access being blocked and reported to management."),
              const SizedBox(height: 12),
              _buildNumberedPoint(6, "No Sharing of Devices:\nKeep the scanner device secured. Do not share app access or login credentials with unauthorized users."),
              const SizedBox(height: 12),
              _buildNumberedPoint(7, "Legal:\nAll data and logs are the property of the institution/organization. Any misuse may lead to disciplinary or legal action."),
              const SizedBox(height: 20),
              const Text(
                "Continued use of the app indicates your acceptance of these terms.",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              const Text("For queries or support, email: global@lursell.com"),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNumberedPoint(int number, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("$number. ", style: const TextStyle(fontSize: 16)),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
