import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {

  bool _isSigningOut = false;
  Future<void> _signOut() async{
    setState(() {
      _isSigningOut = true;
    });
    try{
      await FirebaseAuth.instance.signOut();
      Navigator.pushNamedAndRemoveUntil(context, "/auth_gate", (route) => false);
    } catch(e){
      print("Getting some error");
    } finally{
      setState(() {
        _isSigningOut = false;
      });
    }
  }
  
  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    return SafeArea(
      child: Scaffold(
        body: Column(
          children: [
            _buildAppBar(screenWidth, screenHeight),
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
                            _buildCategories(screenWidth, screenHeight),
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
  
  Widget _buildCategories(double screenWidth, double screenHeight){
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: Colors.blue
        ),
        color: Colors.blue[50],
      ),
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Welcome!", // User email
                style: GoogleFonts.raleway(
                    fontSize: 20,
                    color: Colors.blue,
                    fontWeight: FontWeight.bold
                ),
              ),
              Container(
                margin: EdgeInsets.only(top: 10),
                width: screenWidth*0.85,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),

                ),
                child: Center(
                    child: TextButton(
                        onPressed: (){
                          Navigator.pushNamed(context, "/view_attendance");
                        },
                        style: TextButton.styleFrom(
                            overlayColor: Colors.blue[20]
                        ),
                        child: _isSigningOut? CircularProgressIndicator(color: Colors.blue,) : Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.list,
                                  color: Colors.blue,
                                ),
                                SizedBox(width: 15,),
                                Text(
                                  "View Attendance",
                                  style: GoogleFonts.robotoCondensed(
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 17
                                  ),
                                ),
                              ],
                            ),
                            Icon(
                              Icons.navigate_next,
                              color: Colors.blue,
                              size: 25,
                            ),
                          ],
                        )
                    )
                ),
              ),
              Container(
                margin: EdgeInsets.only(top: 10),
                width: screenWidth*0.85,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),

                ),
                child: Center(
                    child: TextButton(
                        onPressed: (){
                          Navigator.pushNamed(context, "/visitors");
                        },
                        style: TextButton.styleFrom(
                            overlayColor: Colors.blue[20]
                        ),
                        child: _isSigningOut? CircularProgressIndicator(color: Colors.blue,) : Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.list,
                                  color: Colors.blue,
                                ),
                                SizedBox(width: 15,),
                                Text(
                                  "See Visitors",
                                  style: GoogleFonts.robotoCondensed(
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 17
                                  ),
                                ),
                              ],
                            ),
                            Icon(
                              Icons.navigate_next,
                              color: Colors.blue,
                              size: 25,
                            ),
                          ],
                        )
                    )
                ),
              ),
              Container(
                margin: EdgeInsets.only(top: 10,),
                width: screenWidth*0.85,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),

                ),
                child: Center(
                    child: TextButton(
                        onPressed: (){
                          // Navigate to profile screen
                          Navigator.pushNamed(context, "/profile");
                        },
                        style: TextButton.styleFrom(
                            overlayColor: Colors.blue[20]
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.settings,
                                  color: Colors.blue,
                                ),
                                SizedBox(width: 15,),
                                Text(
                                  "Profile",
                                  style: GoogleFonts.robotoCondensed(
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 17
                                  ),
                                ),
                              ],
                            ),
                            Icon(
                              Icons.navigate_next,
                              color: Colors.blue,
                              size: 25,
                            ),
                          ],
                        )
                    )
                ),
              ),
              Container(
                margin: EdgeInsets.only(top: 10,bottom: 10),
                width: screenWidth*0.85,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),

                ),
                child: Center(
                    child: TextButton(
                        onPressed: _signOut,
                        style: TextButton.styleFrom(
                            overlayColor: Colors.blue[20]
                        ),
                        child: _isSigningOut? CircularProgressIndicator(color: Colors.blue,) : Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.logout,
                                  color: Colors.blue,
                                ),
                                SizedBox(width: 15,),
                                Text(
                                  "Sign Out",
                                  style: GoogleFonts.robotoCondensed(
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 17
                                  ),
                                ),
                              ],
                            ),
                            Icon(
                              Icons.navigate_next,
                              color: Colors.blue,
                              size: 25,
                            ),
                          ],
                        )
                    )
                ),
              ),
              Text(
                "Communication", // User email
                style: GoogleFonts.raleway(
                    fontSize: 20,
                    color: Colors.blue,
                    fontWeight: FontWeight.bold
                ),
              ),
              Container(
                margin: EdgeInsets.only(top: 10),
                width: screenWidth*0.85,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),

                ),
                child: Center(
                    child: TextButton(
                        onPressed: (){
                          // Navigate to profile screen
                          Navigator.pushNamed(context, "/guidelines");
                        },
                        style: TextButton.styleFrom(
                            overlayColor: Colors.blue[20]
                        ),
                        child: SingleChildScrollView(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.privacy_tip,
                                    color: Colors.blue,
                                  ),
                                  SizedBox(width: 15,),
                                  Text(
                                    "Community guidelines",
                                    style: GoogleFonts.robotoCondensed(
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 17
                                    ),
                                  ),
                                ],
                              ),
                              Icon(
                                Icons.navigate_next,
                                color: Colors.blue,
                                size: 25,
                              ),
                            ],
                          ),
                        )
                    )
                ),
              ),
              Container(
                margin: EdgeInsets.only(top: 10),
                width: screenWidth*0.85,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),

                ),
                child: Center(
                    child: TextButton(
                        onPressed: (){
                          // Terms of use
                          Navigator.pushNamed(context, "/terms");
                        },
                        style: TextButton.styleFrom(
                            overlayColor: Colors.blue[20]
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.note_alt_outlined,
                                  color: Colors.blue,
                                ),
                                SizedBox(width: 15,),
                                Text(
                                  "Terms of use",
                                  style: GoogleFonts.robotoCondensed(
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 17
                                  ),
                                ),
                              ],
                            ),
                            Icon(
                              Icons.navigate_next,
                              color: Colors.blue,
                              size: 25,
                            ),
                          ],
                        )
                    )
                ),
              ),
            ],
          ),
        )
    );
  }
}
