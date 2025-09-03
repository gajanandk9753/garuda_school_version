import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:school_guardian/companyName.dart';
import 'package:school_guardian/custom/custom_container.dart';

class EnterViewPassword extends StatefulWidget {
  const EnterViewPassword({super.key});

  @override
  State<EnterViewPassword> createState() => _EnterViewPasswordState();
}

class _EnterViewPasswordState extends State<EnterViewPassword> {

  final TextEditingController _passwordController = TextEditingController();
  bool _isVisible = false;
  bool _isChecking = false;

  void _showAlertDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Error", style: GoogleFonts.robotoCondensed(color: Colors.red)),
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

  void _showForgotAlertDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(message, style: GoogleFonts.robotoCondensed(fontSize: 20,color: Colors.red)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("OK", style: GoogleFonts.robotoCondensed()),
          )
        ],
      ),
    );
  }

  Future<void> _checkPassword() async {
    final enteredPassword = _passwordController.text.trim();

    if (enteredPassword.isEmpty) {
      _showAlertDialog("Please enter your password.");
      return;
    }

    setState(() {
      _isChecking = true;
    });

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection(companyName)
          .doc("viewPassword")
          .get();

      if (!snapshot.exists) {
        setState(() {
          _isChecking = false;
        });
        _showAlertDialog("No password found in database.");
        return;
      }

      final data = snapshot.data() as Map<String, dynamic>;
      final storedPassword = data['password'];

      if (enteredPassword == storedPassword) {
        setState(() {
          _isChecking = false;
        });
        Navigator.pushReplacementNamed(context, "/categories");
      } else {
        setState(() {
          _isChecking = false;
          _passwordController.clear();
        });
        _showAlertDialog("Wrong Password");
      }
    } catch (e) {
      setState(() {
        _isChecking = false;
        _passwordController.clear();
      });
      _showAlertDialog("Error checking password: $e");
    }
  }


  Future<void> _forgotPassword() async{
    _showForgotAlertDialog("Contact the ZeltaClimb team to get your password");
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
                                _buildEnterPasswordBar(),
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
        color: Color(0xFFADD5FD),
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
              width: 130,
              height: 60,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage("lib/assets/Garuda_basic_logo.png"),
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

  Widget _buildEnterPasswordBar() {
    return Center(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 10),
        padding: EdgeInsets.all(20),
        width: 400,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.blue)
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 20),
            Text(
              "Enter your password to view categories",
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 20),
            TextField(
              controller: _passwordController,
              obscureText: !_isVisible,
              decoration: InputDecoration(
                hintText: "Enter your Password",
                hintStyle: GoogleFonts.robotoCondensed(),
                prefixIcon: Icon(Icons.lock,color: Colors.blue,),
                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() {
                      _isVisible = !_isVisible;
                    });
                  },
                  icon: _isVisible ? Icon(Icons.visibility,color: Colors.blue,) : Icon(Icons.visibility_off,color: Colors.blue,),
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
            SizedBox(height: 5),
            TextButton(
                onPressed: _forgotPassword,
                child: Text(
                    "Forgot Password?"
                )
            ),
            SizedBox(height: 5),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _checkPassword,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: _isChecking
                    ? CircularProgressIndicator(color: Colors.white,)
                    : Text(
                  "Enter",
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
