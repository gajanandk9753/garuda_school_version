import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:school_guardian/custom/custom_container.dart';

class SignUp extends StatefulWidget {
  SignUp({super.key});

  @override
  State<SignUp> createState() => _SignUpState();
}

class _SignUpState extends State<SignUp> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  bool _isVisible = false;
  bool _isLoading = false;

  void _showAlertDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
            "Error",
          style: GoogleFonts.robotoCondensed(
            color: Colors.red
          ),
        ),
        content: Text(
            message,
          style: GoogleFonts.robotoCondensed(),
        ),
        actions: [
          TextButton(
            child: Text(
                "Ok",
              style: GoogleFonts.robotoCondensed(
                color: Colors.black
              ),
            ),
            onPressed: () => Navigator.pop(context),
          )
        ],
      ),
    );
  }

  // Future<void> _createAccount() async {
  //   final email = _emailController.text.trim();
  //   final password = _passwordController.text;
  //   final confirmPassword = _confirmPasswordController.text;
  //
  //   if (email.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
  //     _showAlertDialog("Please fill all the fields.");
  //     return;
  //   }
  //
  //   if (password != confirmPassword) {
  //     _showAlertDialog("Passwords do not match.");
  //     return;
  //   }
  //
  //   setState(() {
  //     _isLoading = true;
  //   });
  //
  //   try {
  //     // Firebase Auth: Create account
  //     final userCredential = await FirebaseAuth.instance
  //         .createUserWithEmailAndPassword(email: email, password: password);
  //
  //     final uid = userCredential.user?.uid;
  //
  //     // Save additional user data to Firestore
  //     await FirebaseFirestore.instance.collection("Users").doc(uid).set({
  //       "email": email,
  //       "uid": uid,
  //       "createdAt": FieldValue.serverTimestamp(),
  //     });
  //
  //     ScaffoldMessenger.of(context).showSnackBar(SnackBar(
  //       content: Text("Account created successfully"),
  //       backgroundColor: Colors.green,
  //     ));
  //
  //     _emailController.clear();
  //     _passwordController.clear();
  //     _confirmPasswordController.clear();
  //
  //     Navigator.pushReplacementNamed(context, "/home");
  //   } on FirebaseAuthException catch (e) {
  //     if (e.code == 'email-already-in-use') {
  //       _showAlertDialog("This email is already in use.");
  //     } else if (e.code == 'weak-password') {
  //       _showAlertDialog("The password is too weak.");
  //     } else {
  //       _showAlertDialog("Authentication failed. Please try again.");
  //     }
  //   } catch (e) {
  //     _showAlertDialog("Something went wrong. Please try again.");
  //     print("Error: $e");
  //   } finally {
  //     setState(() {
  //       _isLoading = false;
  //     });
  //   }
  // }

  Future<void> _createAccount() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (email.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
      _showAlertDialog("Please fill all the fields.");
      return;
    }

    if (password != confirmPassword) {
      _showAlertDialog("Passwords do not match.");
      return;
    }
    if(password.length <= 3){
      _showAlertDialog("Password is too small.");
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
     UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(email: email, password: password);

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("Account created successfully"),
        backgroundColor: Colors.green,
      ));

     final uid = userCredential.user?.uid;
     await FirebaseFirestore.instance.collection("garudaScannerUsers").doc(uid).set({
       "email": email,
       "uid": uid,
       "password": password
      });

      _emailController.clear();
      _passwordController.clear();
      _confirmPasswordController.clear();

      Navigator.pushReplacementNamed(context, "/home");
    } on FirebaseAuthException catch(e){
      if(e.code == 'email-already-in-use'){
        _showAlertDialog("Email is already in Use. Log in instead or use another email.");
      } else if(e.code == "weak-password"){
        _showAlertDialog("Password is too weak. Try another password");
      } else{
        _showAlertDialog("Something went wrong.");
      }
    } catch (e) {
      _showAlertDialog("Failed to create account. Please try again.");
      print("Error is :$e");
    }

    setState(() {
      _isLoading = false;
    });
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
                              _buildSignUpBar(),
                              SizedBox(height: 30),
                            ],
                          ),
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

  Widget _buildSignUpBar() {
    return Center(
      child: SingleChildScrollView(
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
              Text("Email", style: GoogleFonts.robotoCondensed(fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              TextField(
                controller: _emailController,
                decoration: InputDecoration(
                  hintText: "hello@reallygreatsite.com",
                  hintStyle: GoogleFonts.robotoCondensed(),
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
              TextField(
                controller: _passwordController,
                obscureText: !_isVisible,
                decoration: InputDecoration(
                  hintText: "Password",
                  hintStyle: GoogleFonts.robotoCondensed(),
                  prefixIcon: Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    onPressed: () => setState(() => _isVisible = !_isVisible),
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
              SizedBox(height: 10),
              TextField(
                controller: _confirmPasswordController,
                obscureText: !_isVisible,
                decoration: InputDecoration(
                  hintText: "Confirm Password",
                  hintStyle: GoogleFonts.robotoCondensed(),
                  prefixIcon: Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    onPressed: () => setState(() => _isVisible = !_isVisible),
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
                  onPressed: _isLoading ? null : _createAccount,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: _isLoading
                      ? CircularProgressIndicator(color: Colors.white)
                      : const Text(
                    "Create Account",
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
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Already have account? "),
                  GestureDetector(
                    onTap: () {
                      Navigator.pushReplacementNamed(context, "/login");
                    },
                    child: Text(
                      "Log In",
                      style: GoogleFonts.robotoCondensed(color: Colors.blue),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
