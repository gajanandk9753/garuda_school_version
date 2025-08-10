import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../custom/custom_container.dart';

class EditViewPassword extends StatefulWidget {
  const EditViewPassword({super.key});

  @override
  State<EditViewPassword> createState() => _EditViewPasswordState();
}

class _EditViewPasswordState extends State<EditViewPassword> {
  final TextEditingController _passwordController = TextEditingController();
  bool _isVisible = false;
  bool _isSaving = false;

  void _showAlertDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Login Failed", style: GoogleFonts.robotoCondensed(color: Colors.red)),
        content: Text(message, style: GoogleFonts.robotoCondensed()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("OK", style: GoogleFonts.robotoCondensed()),
          )
        ],
      ),
    );
  }

  Future<void> _editPassword() async{
    final password = _passwordController.text.trim();
    if (password.isEmpty) {
      _showAlertDialog("Please enter your password.");
      return;
    }

    if(password.length <= 3 || password == "123" || password == "111"){
      _showAlertDialog("Too weak password");
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try{
      final snapshot = await FirebaseFirestore.instance.collection("viewPassword").get();
      if(snapshot.docs.isNotEmpty){
        final docId = snapshot.docs.first.id;
        await FirebaseFirestore.instance.collection("viewPassword").doc(docId).update({
          "password" :password
        });
      }
      setState(() {
        _isSaving = false;
      });
      Navigator.pushReplacementNamed(context, "/enter_password");
    } catch(e){
      setState(() {
        _isSaving = false;
      });
      _showAlertDialog("Error in editing password");
    } finally{
      setState(() {
        _isSaving = false;
      });
    }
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
                      return SingleChildScrollView(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(minHeight: constraints.maxHeight),
                          child: IntrinsicHeight(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(height: 100),
                                _buildEditPasswordBar(),
                                SizedBox(height: 150),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            )
        ),
      ),
    );
  }

  Widget _buildAppBar(double screenWidth, double screenHeight) {
    return Container(
      width: screenWidth,
      height: 80,
      decoration: BoxDecoration(
        color: Color(0xFF0C3C60),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(10),
          bottomRight: Radius.circular(10),
        ),
      ),
      child: Row(
        children: [
          Padding(
            padding: EdgeInsets.all(10.0),
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                image: DecorationImage(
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

  Widget _buildEditPasswordBar() {
    return Center(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 10),
        padding: EdgeInsets.all(20),
        width: 400,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 20),
            Text(
              "Edit your password",
              style: GoogleFonts.robotoCondensed(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 20),
            TextField(
              controller: _passwordController,
              obscureText: !_isVisible,
              decoration: InputDecoration(
                hintText: "Enter new Password",
                hintStyle: GoogleFonts.robotoCondensed(),
                prefixIcon: Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() {
                      _isVisible = !_isVisible;
                    });
                  },
                  icon: _isVisible ? Icon(Icons.visibility) : Icon(Icons.visibility_off),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.black),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.blue),
                ),
              ),
              cursorColor: Colors.blue,
            ),
            SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _editPassword,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: _isSaving
                    ? CircularProgressIndicator(color: Colors.white,)
                    : Text(
                  "Edit Password",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
