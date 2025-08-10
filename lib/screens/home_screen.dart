import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:school_guardian/custom/custom_container.dart';

class HomeScreen extends StatefulWidget {
  HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isSigningOut = false;
  bool _isNavigating = false;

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

  Future<void> _navigateToPasswordScreen() async {
    setState(() {
      _isNavigating = true;
    });

    try {
      final snapshot = await FirebaseFirestore.instance.collection("viewPassword").get();

      setState(() {
        _isNavigating = false;
      });

      if (snapshot.docs.isNotEmpty) {
        print("snapshot.docs == ${snapshot.docs}");
        // Password exists
        Navigator.pushNamed(context, "/enter_password");
      } else {
        // No password found
        Navigator.pushNamed(context, "/create_password");
      }
    } catch (e) {
      setState(() {
        _isNavigating = false;
      });
      print("Error fetching password: $e");
    }
  }


  @override
  void didChangeDependencies() {
    // TODO: implement didChangeDependencies
    super.didChangeDependencies();
    precacheImage(AssetImage("lib/assets/id_card.png"), context);
    precacheImage(AssetImage("lib/assets/attendance.png"), context);
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    return SafeArea(
      child: Scaffold(
        body: CustomBgContainer(
          child: SingleChildScrollView(
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topCenter,
                    child: _buildAppBar(screenWidth, screenHeight,context)
                ),
                SizedBox(height: screenHeight*0.05,),
                GestureDetector(
                  onTap: () {
                    Navigator.pushNamed(context, "/check");
                  },
                  child: Container(
                    width:200,
                    height: 200,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      image: DecorationImage(
                        image: AssetImage("lib/assets/id_card.png"),
                        fit: BoxFit.contain
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.white,
                          blurRadius: 7,
                          spreadRadius: 3,
                          offset: Offset(0, 1)
                        )
                      ]
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Text(
                    "Scan ID Card",
                    style: GoogleFonts.robotoCondensed(
                      fontWeight: FontWeight.bold,
                      fontSize: 24,
                      color: Colors.white
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                SizedBox(height: screenHeight*0.1,),
                GestureDetector(
                  onTap: _navigateToPasswordScreen,
                  child: _isNavigating
                      ? Container(
                      width:200,
                      height: 200,
                      child: Container(height: 50, width: 50, child:  CircularProgressIndicator(color: Colors.white,)))
                      : Container(
                    width:200,
                    height: 200,
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        image: DecorationImage(
                            image: AssetImage("lib/assets/attendance.png"),
                            fit: BoxFit.contain
                        ),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.white,
                              blurRadius: 7,
                              spreadRadius: 3,
                              offset: Offset(0, 3)
                          )
                        ]
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Text(
                    "View Past Attendance",
                    style: GoogleFonts.robotoCondensed(
                        fontWeight: FontWeight.bold,
                        fontSize: 24,
                        color: Colors.white
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
        endDrawer: _buildDrawer(screenWidth, screenHeight)
      ),
    );
  }

  Widget _buildAppBar(double screenWidth, double screenHeight,BuildContext context) {
    return Container(
      width: screenWidth,
      height: 80, // You can increase height as needed
      decoration: BoxDecoration(
        color: Color(0xFF0C3C60),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(10),
          bottomRight: Radius.circular(10),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Padding(
            padding:EdgeInsets.all(10.0),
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
          Builder(
            builder: (context) => IconButton(
                onPressed: (){
                  // Open menu tray
                  Scaffold.of(context).openEndDrawer();
                },
                icon: Icon(
                  Icons.menu,
                  color: Colors.white,
                  size: 38,
                )
            ),
          )
        ],
      ),
    );
  }
  
  Widget _buildDrawer(double screenWidth, double screenHeight){
    return Drawer(
        width: screenWidth*0.75,
        backgroundColor: Colors.blue[50],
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
                width: screenWidth*0.7,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),

                ),
                child: Center(
                    child: TextButton(
                        onPressed: (){
                          Navigator.pushNamed(context, "/add_visitor");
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
                                  "Add Visitors",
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
                width: screenWidth*0.7,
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
                width: screenWidth*0.7,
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
                width: screenWidth*0.7,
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
                width: screenWidth*0.7,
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
                width: screenWidth*0.7,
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
