import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:school_guardian/custom/custom_container.dart';

class LogIn extends StatefulWidget {
  LogIn({super.key});

  @override
  State<LogIn> createState() => _LogInState();
}

class _LogInState extends State<LogIn> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isVisible = false;
  bool _isChecked = false;
  bool _isStoring = false;
  bool _isGettingPassword = false;

  void _showAlertDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Login Failed", style: GoogleFonts.poppins(color: Colors.red)),
        content: Text(message, style: GoogleFonts.poppins()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("OK", style: GoogleFonts.robotoCondensed()),
          )
        ],
      ),
    );
  }

  Future<void> _login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty ) {
      _showAlertDialog("Please enter your email.");
      return;
    }
    if (password.isEmpty) {
      _showAlertDialog("Please enter your password.");
      return;
    }

    setState(() {
      _isStoring = true;
    });

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(email: email, password: password);

      Navigator.pushReplacementNamed(context, '/home');
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        _showAlertDialog("No user found with this email. Create account instead");
      } else if (e.code == 'wrong-password') {
        _showAlertDialog("Incorrect password.");
      } else {
        print("Message ${e.message}");
        _showAlertDialog("${e.message}");
      }
    } catch (e) {
      _showAlertDialog("Something went wrong. Please try again.");
      print("Login error: $e");
    } finally {
      setState(() {
        _isStoring = false;
      });
    }
  }

  Future<void> _getPassword() async{

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty ) {
      _showAlertDialog("Please enter your email.");
      return;
    }
    setState(() {
      _isGettingPassword = true;
    });
    try{
      FirebaseAuth.instance.sendPasswordResetEmail(email: email);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Password reset email sent!",style: GoogleFonts.robotoCondensed(),),backgroundColor: Colors.green,)
      );
    } catch(e){
      _showAlertDialog("Getting some error. Try after some time");
    } finally{
      setState(() {
        _isGettingPassword = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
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
                              _buildLogInBar(),
                              SizedBox(height: 150),
                              Column(
                                children: [
                                  Text(
                                    "By proceeding I accept",
                                    style: TextStyle(color: Colors.black),
                                  ),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      GestureDetector(
                                        onTap: () {
                                          Navigator.pushNamed(context, "/guidelines");
                                        },
                                        child: Text(
                                          "Community Guidelines",
                                          style: GoogleFonts.robotoCondensed(
                                            fontWeight: FontWeight.bold,
                                            color: Colors.black,
                                          ),
                                        ),
                                      ),
                                      Text(" & ", style: TextStyle(color: Colors.black)),
                                      GestureDetector(
                                        onTap: () {
                                          Navigator.pushNamed(context, "/terms");
                                        },
                                        child: Text(
                                          "Terms of Use",
                                          style: GoogleFonts.robotoCondensed(
                                            fontWeight: FontWeight.bold,
                                            color: Colors.black,
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              SizedBox(height: 10),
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

  Widget _buildLogInBar() {
    return Center(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 10),
        padding: EdgeInsets.all(20),
        width: 400,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.blue,
            width: 1
          )
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Email Id",
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            TextField(
              controller: _emailController,
              decoration: InputDecoration(
                hintText: "hello@reallygreatsite.com",
                hintStyle: GoogleFonts.robotoCondensed(),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.blue),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.blue),
                ),
              ),
              cursorColor: Colors.blue,
            ),
            SizedBox(height: 8),
            Text(
              "Password",
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            TextField(
              controller: _passwordController,
              obscureText: !_isVisible,
              decoration: InputDecoration(
                hintText: "Password",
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
                  borderSide: BorderSide(color: Colors.blue),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.blue),
                ),
              ),
              cursorColor: Colors.blue,
            ),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(width: 110,),
                TextButton(
                  onPressed: () {
                    _getPassword();
                  },
                  child: _isGettingPassword
                      ? CircularProgressIndicator(color: Colors.blue,)
                      :Text(
                    "Forgot Password?",
                    style: GoogleFonts.poppins(
                      color: Colors.black,
                      fontSize: 15,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 5),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _login,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  side: BorderSide(
                    color: Colors.blue,
                    width: 3
                  )
                ),
                child: _isStoring ? CircularProgressIndicator(color: Colors.blue,) : Text(
                  "Log In",
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                    color: Colors.blue,
                  )
                ),
              ),
            ),
            SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("Don't have account? ",style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  fontSize: 12
                ),),
                GestureDetector(
                  onTap: () {
                    Navigator.pushReplacementNamed(context, "/signup");
                  },
                  child: Text(
                    "Create a new account",
                    style: GoogleFonts.poppins(
                        color: Colors.blue,
                      fontWeight: FontWeight.bold,
                      fontSize: 12
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
