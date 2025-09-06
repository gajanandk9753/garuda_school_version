import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:school_guardian/companyName.dart';
import 'package:school_guardian/custom/custom_container.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class HomeScreen extends StatefulWidget {
  HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isSigningOut = false;
  bool _isNavigating = false;
  final PageController _controller = PageController();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _phoneNumberController = TextEditingController();
  final TextEditingController _reasonController = TextEditingController();
  final TextEditingController _meetWhomController = TextEditingController();
  final TextEditingController _comingFromController = TextEditingController();
  bool _isLoading = false;
  String selectedEntryType = 'In';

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
      final snapshot = await FirebaseFirestore.instance
          .collection(companyName)
          .doc("viewPassword")
          .get();

      setState(() {
        _isNavigating = false;
      });

      if (snapshot.exists && snapshot.data() != null) {
        final data = snapshot.data() as Map<String, dynamic>;
        if (data.containsKey("password")) {
          // Password exists
          Navigator.pushNamed(context, "/enter_password");
        } else {
          // No password field found
          Navigator.pushNamed(context, "/create_password");
        }
      } else {
        // No viewPassword document found
        Navigator.pushNamed(context, "/create_password");
      }
    } catch (e) {
      setState(() {
        _isNavigating = false;
      });
      print("Error fetching password: $e");
    }
  }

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

  Future<void> _saveVisitor() async{
    String visitorFirstName = _firstNameController.text.trim().toString();
    String visitorLastName = _lastNameController.text.trim().toString();
    String visitorPhoneNumber = _phoneNumberController.text.trim().toString();
    String visitorReason = _reasonController.text.trim().toString();
    String visitorMeetWhom = _meetWhomController.text.trim().toString();
    String visitorComingFrom = _comingFromController.text.trim().toString();

    final now = DateTime.now();
    final timestamp = Timestamp.fromDate(now);
    final markedBy = FirebaseAuth.instance.currentUser!.email.toString();

    if(visitorFirstName.isEmpty || visitorComingFrom.isEmpty || visitorMeetWhom.isEmpty || visitorReason.isEmpty|| visitorPhoneNumber.isEmpty || visitorLastName.isEmpty){
      _showAlertDialog("Please add the required fields");
      return;
    }

    if(visitorPhoneNumber.length != 10){
      _showAlertDialog("Please enter a valid phone number");
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try{
      await FirebaseFirestore
          .instance
          .collection(companyName)
          .doc("Visitors")
          .collection("VisitorInfo")
          .add({
        "visitorFirstName": visitorFirstName,
        "visitorLastName": visitorLastName,
        "visitorPhoneNumber": visitorPhoneNumber,
        "visitorReason": visitorReason,
        "visitorMeetWhom" : visitorMeetWhom,
        "visitorComingFrom" : visitorComingFrom,
        "entryType": selectedEntryType,
        "timestamp": timestamp,
        "markedBy": markedBy,
      });

      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Visitor added successfully",style: GoogleFonts.robotoCondensed(),),
            backgroundColor: Colors.green,
          )
      );
    }catch(e){
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error in adding visitor.Please try after some time",style: GoogleFonts.robotoCondensed(),),
            backgroundColor: Colors.red,
          )
      );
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
                SizedBox(height: screenHeight*0.02,),
                SizedBox(
                  height: screenHeight*0.8,
                  child: PageView(
                    controller: _controller,
                    children: [
                      _scanIDWidget(screenWidth, screenHeight),
                      _buildVisitorBar(screenWidth, screenHeight)
                    ],
                  ),
                ),
                SizedBox(height: 16,),
                SmoothPageIndicator(
                    controller: _controller, 
                    count: 2,
                  effect: WormEffect(
                    dotHeight: 8,
                    dotWidth: 8,
                    activeDotColor: Colors.blue
                  ),
                )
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
        color: Color(0xFFADD5FD),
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
          Builder(
            builder: (context) => IconButton(
                onPressed: (){
                  // Open menu tray
                  // Scaffold.of(context).openEndDrawer();
                  _navigateToPasswordScreen();
                },
                icon: _isNavigating
                    ? CircularProgressIndicator(color: Colors.grey,)
                    : Icon(
                  Icons.sunny,
                  color: Colors.grey,
                  size: 50,
                )
            ),
          )
        ],
      ),
    );
  }

  Widget _scanIDWidget(double screenWidth, double screenHeight){
    return Container(
      margin: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Color(0xFFEDF5FD),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey,width: 2)
      ),
      child: Column(
        children: [
          SizedBox(height: 30,),
          Text(
            "SCAN ID CARD",
            style: GoogleFonts.poppins(
              fontSize: 30,
              color: Color(0xFFA5C9E9),
              fontWeight: FontWeight.bold
            ),
          ),
          Container(
            width: screenWidth*0.7,
            height: screenHeight*0.37,
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage("lib/assets/Phone_vector.png"),
                fit: BoxFit.contain
              )
            ),
          ),
          SizedBox(height: 30,),
          Container(
            width: screenWidth*0.7,
            margin: EdgeInsets.only(top: 10,bottom: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.blue
              )
            ),
            child: TextButton(
                onPressed: (){
                  //Navigate to check in scanner screen
                  Navigator.pushNamed(context, "/checkIn");
                },
                child: Text(
                  "Check-In",
                  style: GoogleFonts.poppins(
                    color: Colors.blue,
                    fontWeight: FontWeight.bold,
                    fontSize: 28
                  ),
                )
            ),
          ),
          Container(
            width: screenWidth*0.7,
            margin: EdgeInsets.only(top: 10,bottom: 10),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: Colors.blue
                )
            ),
            child: TextButton(
                onPressed: (){
                  //Navigate to check out scanner screen
                  Navigator.pushNamed(context, "/checkOut");
                },
                child: Text(
                  "Check-Out",
                  style: GoogleFonts.poppins(
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                      fontSize: 28
                  ),
                )
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVisitorBar(double screenWidth, double screenHeight){
    return Container(
      margin: EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: Color(0xFFEDF5FD),
          borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey,width: 2)
      ),
      child: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: 15,),
            Text(
              "VISITOR ENTRY",
              style: GoogleFonts.poppins(
                  fontSize: 30,
                  color: Color(0xFFA5C9E9),
                fontWeight: FontWeight.bold
              ),
            ),
            Container(
              width: screenWidth*0.5,
              height: screenHeight*0.2,
              decoration: BoxDecoration(
                  image: DecorationImage(
                      image: AssetImage("lib/assets/visitor_vector.png"),
                      fit: BoxFit.contain
                  )
              ),
            ),
            _buildVisitorInfoBar(screenWidth, screenHeight)
          ],
        ),
      ),
    );
  }

  Widget _buildVisitorInfoBar(double screenWidth, double screenHeight) {
    return Container(
      margin: EdgeInsets.all(8),
      padding: EdgeInsets.all(7),
      decoration: BoxDecoration(
        color: Color(0xFFEDF5FD),
        border: Border.all(color: Colors.blue, width: 1.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: _buildTextField("First Name", "First Name",_firstNameController),
              ),
              SizedBox(width: 6),
              Expanded(
                child: _buildTextField("Last Name", "Last Name",_lastNameController),
              ),
            ],
          ),
          SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: _buildTextField("Phone Number", "+91-XXXXX-XXXXX",_phoneNumberController),
              ),
              SizedBox(width: 6),
              Expanded(
                child: _buildTextField("Reason of Visit", "Personal / Official",_reasonController),
              ),
            ],
          ),
          SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: _buildTextField("To Meet Whom?", "Mr. / Mrs. XYZ",_meetWhomController),
              ),
              SizedBox(width: 6),
              Expanded(
                child: _buildTextField("Coming From", "Coming From",_comingFromController),
              ),
            ],
          ),
          SizedBox(height: 6),
          Text(
            "Entry Type",
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          SizedBox(height: 6),
          DropdownButtonFormField<String>(
            value: selectedEntryType,
            hint: Text("Select Entry Type"),
            items: ['In', 'Out']
                .map((type) => DropdownMenuItem(
              value: type,
              child: Text(
                type,
                style: GoogleFonts.raleway(),
              ),
            )).toList(),
            onChanged: (value) {
              setState(() {
                selectedEntryType = value!;
              });
            },
            decoration: InputDecoration(
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.blue)
              ),
              contentPadding: EdgeInsets.symmetric(horizontal: 12),
            ),
          ),
          SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.blue,
                side: const BorderSide(color: Colors.blue, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: _saveVisitor,
              child: _isLoading
                  ? CircularProgressIndicator(color: Colors.blue,)
                  : Text(
                "LOG ENTRY",
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                  color: Colors.blue,
                ),
              ),
            ),
          ),
          SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.blue,
                side: const BorderSide(color: Colors.blue, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: (){
                Navigator.pushNamed(context, "/checkOutVisitors");
              },
              child: Text(
                "CHECK OUT VISITORS",
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                  color: Colors.blue,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(String label, String hint, TextEditingController _controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: _controller,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.poppins(
              fontSize: 13,
              color: Colors.black54,
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.blue),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.blue, width: 2),
            ),
          ),
          cursorColor: Colors.blue,
        ),
      ],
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
