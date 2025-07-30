import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:school_guardian/custom/custom_container.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final user = FirebaseAuth.instance.currentUser;

  bool isEditing = false;
  late TextEditingController emailController;
  late TextEditingController passwordController;

  @override
  void initState() {
    super.initState();
    emailController = TextEditingController(text: user?.email ?? "");
    passwordController = TextEditingController();
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

    return SafeArea(
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        body: CustomBgContainer(
          child: Column(
            children: [
              _buildAppBar(screenWidth, 80),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return ConstrainedBox(
                      constraints: BoxConstraints(minHeight: constraints.maxHeight),
                      child: IntrinsicHeight(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(height: screenHeight * 0.04),
                            _buildProfileImage(screenWidth),
                            const SizedBox(height: 16),
                            _buildUserInfoCard(screenWidth),
                            const SizedBox(height: 20),
                            _buildSettingsList(),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(double screenWidth, double screenHeight) {
    return Container(
      width: screenWidth,
      height: 80,
      decoration: BoxDecoration(
        color: const Color(0xFF0C3C60),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(10),
          bottomRight: Radius.circular(10),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                image: const DecorationImage(
                  image: AssetImage("lib/assets/Garuda_logo.png"),
                  fit: BoxFit.contain,
                ),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileImage(double screenWidth) {
    return CircleAvatar(
      radius: 50,
      backgroundColor: Colors.grey.shade300,
      child: Icon(
        Icons.person,
        size: 50,
        color: Colors.blue,
      ),
    );
  }

  Widget _buildUserInfoCard(double screenWidth) {
    return Container(
      width: screenWidth * 0.9,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          isEditing
              ? TextField(
            controller: emailController,
            decoration: InputDecoration(
              labelText: 'Email',
              labelStyle: GoogleFonts.robotoCondensed(color: Colors.blue),
              border: const OutlineInputBorder(),
              focusedBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: Colors.blue),
              ),
            ),
            cursorColor: Colors.blue,
          )
              : Text(
            user?.email ?? 'example@email.com',
            style: GoogleFonts.robotoCondensed(
              fontSize: 18,
              color: Colors.blue.shade700,
            ),
          ),
          const SizedBox(height: 10),
          if (isEditing) ...[
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'New Password',
                labelStyle: GoogleFonts.robotoCondensed(color: Colors.blue),
                border: const OutlineInputBorder(),
                focusedBorder: const OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.blue),
                ),
              ),
              cursorColor: Colors.blue,
            ),
            const SizedBox(height: 10),
            _buildSaveChangesButton(), // Moved here
          ],
        ],
      ),
    );
  }

  Widget _buildSettingsList() {
    return Expanded(
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          _buildTile(
            Icons.edit,
            isEditing ? "Cancel Edit" : "Edit Profile",
                () {
              setState(() {
                isEditing = !isEditing;
              });
            },
          ),
          const SizedBox(height: 12),
          _buildTile(Icons.logout, "Logout", () {
            FirebaseAuth.instance.signOut();
          }),
        ],
      ),
    );
  }

  Widget _buildTile(IconData icon, String title, VoidCallback onTap) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.blue),
        title: Text(
          title,
          style: GoogleFonts.robotoCondensed(
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
        onTap: onTap,
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      ),
    );
  }

  Widget _buildSaveChangesButton() {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
        backgroundColor: const Color(0xFF0C3C60),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      onPressed: () async{
        final currentUser = FirebaseAuth.instance.currentUser;
        final uid = currentUser?.uid;

        String newEmail = emailController.text.trim();
        String newPassword = passwordController.text.trim();
        String oldEmail = currentUser?.email ?? "";

        try {
          // 1. Update email in Firebase Auth
          if (newEmail.isNotEmpty && newEmail != oldEmail) {
            await currentUser!.updateEmail(newEmail);
        }

        // 2. Update password (optional)
        if (newPassword.isNotEmpty && newPassword.length >= 6) {
        await currentUser!.updatePassword(newPassword);
        }

        // 3. Update Firestore document
        await FirebaseFirestore.instance.collection('Teachers').doc(uid).update({
        "email" : newEmail,
          "password": newPassword
        });

        // Optional: Show success dialog/snackbar
        if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Profile updated successfully!')),
        );
        }

        // Reset editing mode
        setState(() {
        isEditing = false;
        passwordController.clear();
        });
        } on FirebaseAuthException catch (e) {
        if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${e.message}")),
        );
        }
        } catch (e) {
        if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Unexpected error occurred.")),
        );
        }
        }
      },
      child: Text(
        "Save Changes",
        style: GoogleFonts.robotoCondensed(
          fontSize: 18,
          color: Colors.white,
        ),
      ),
    );
  }
}
