import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:school_guardian/custom/custom_container.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;

class ScanIdCheckin extends StatefulWidget {
  const ScanIdCheckin({super.key});

  @override
  State<ScanIdCheckin> createState() => _ScanIdState();
}

class _ScanIdState extends State<ScanIdCheckin> {
  bool _isScanning = false;
  bool _isCheckingIn= false;

  bool success = false;
  Map<String, dynamic>? _scannedData;

  void _startScan() {
    setState(() {
      _isScanning = true;
      _scannedData = null;
    });
  }

  void _onQRCodeScanned(String rawData) {
    try {
      final decoded = json.decode(rawData);
      if (decoded is Map<String, dynamic>) {
        setState(() {
          _scannedData = decoded;
          _isScanning = false;
        });
      } else {
        _showError("Invalid QR format");
      }
    } catch (e) {
      _showError("Failed to read QR data");
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message),backgroundColor: Colors.red,));
    setState(() {
      _isScanning = false;
    });
  }

  Future<String?> getFcmTokenFromFirestore(String name, String dob) async {
    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('Students')
          .where('name', isEqualTo: name)
          .where('dob', isEqualTo: dob)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        final doc = querySnapshot.docs.first;
        return doc['fcmToken'];
      } else {
        print("No student found with matching name and DOB");
        return null;
      }

    } catch (e) {
      print("Error fetching FCM token: $e");
      return null;
    }
  }

  Future<void> sendNotification(String fcmToken, String studentName, String entryType) async {
    const url = 'https://fcm-school-1.onrender.com/send-notification';

    final response = await http.post(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'fcmToken': fcmToken,
        'studentName': studentName,
        'entryType': entryType, // "In" or "Out"
      }),
    );

    if (response.statusCode == 200) {
      setState(() {
        success = true;
      });
      print("Notification sent");
    } else {
      print("Failed to send: ${response.body}");
    }
  }

  void _checkIn(String name, String dob, String markedBy) async{
    try{
      await FirebaseFirestore.instance.collection("checkedStudents").add({
        "name": name,
        "markedBy": markedBy,
        "dob": dob,
        "entryType": "In",
        "timestamp": DateTime.now(),
      });
      await FirebaseFirestore.instance.collection("notifications").add({
        "message": "$name has been checked in."
      });
    }catch(e){
      print("Error in saving data on firebase");
    }
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    return SafeArea(
      child: Scaffold(
        body: CustomBgContainer(
          child: Column(
            children: [
              _buildAppBar(screenWidth),
              Spacer(),
              _isScanning
                  ? _buildScanner()
                  : _scannedData != null
                  ? (_scannedData!["identity"] == "Visitor")
                  ? _buildVisitorButton(screenWidth)
                  : _buildScannedInfo(screenWidth)
                  : _buildStartButton(screenWidth),
              Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(double screenWidth) {
    return Container(
      width: screenWidth,
      height: 80,
      decoration: const BoxDecoration(
        color: Color(0xFF0C3C60),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(10),
          bottomRight: Radius.circular(10),
        ),
      ),
      child: Row(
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

  Widget _buildStartButton(double screenWidth) {
    return Container(
      width: screenWidth * 0.6,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextButton(
        onPressed: _startScan,
        child: Text(
          "Start Scanning",
          style: GoogleFonts.robotoCondensed(
            fontSize: 24,
            color: Colors.black,
          ),
        ),
      ),
    );
  }

  Widget _buildScanner() {
    return Container(
      height: 400,
      width: 300,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        children: [
          MobileScanner(
            onDetect: (capture) {
              final barcode = capture.barcodes.first;
              final rawValue = barcode.rawValue;
              if (rawValue != null) {
                _onQRCodeScanned(rawValue);
              }
            },
          ),
          Positioned(
            top: 10,
            right: 10,
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: () => setState(() => _isScanning = false),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScannedInfo(double screenWidth) {
    return Column(
      children: [
        Container(
          width: screenWidth*0.9,
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.9),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Name: ${_scannedData!['name'][0].toString().toUpperCase() + _scannedData!["name"].toString().substring(1)}",
                style: GoogleFonts.raleway(
                    fontSize: 21
                ),
              ),
              SizedBox(height: 10),
              Text(
                "DOB : ${_scannedData!['dob'] ?? 'N/A'}",
                style: GoogleFonts.raleway(
                    fontSize: 21
                ),
              ),
              SizedBox(height: 10),
              Text(
                "ID : ${_scannedData!['id'] ?? 'N/A'}",
                style: GoogleFonts.raleway(
                    fontSize: 21
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _buildActionButtons(screenWidth)
      ],
    );
  }

  Widget _buildActionButtons(double screenWidth) {
    return Column(
      children: [
        Container(
          width: screenWidth*0.8,
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: Colors.white
          ),
          child: TextButton(
            onPressed: () async {

              setState(() {
                _isCheckingIn = true;
              });
              final name = _scannedData?['name'];
              final dob = _scannedData?['dob'];
              final markedBy = FirebaseAuth.instance.currentUser!.email.toString();

              if (name != null && dob != null) {
                final fcmToken = await getFcmTokenFromFirestore(name, dob);
                if (fcmToken != null) {
                  await sendNotification(fcmToken, name, 'In');
                  if(success){
                    // Check in
                    _checkIn(name, dob, markedBy);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Check-in notification sent")),
                    );
                  } else{
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Getting some error in sending notifications"),backgroundColor: Colors.red,),
                    );
                  }
                  print("FCM TOKEN IS :${fcmToken}");
                  setState(() {
                    _isCheckingIn = false;
                  });
                } else {
                  setState(() {
                    _isCheckingIn = false;
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Student not found or missing FCM token"),backgroundColor: Colors.red,),
                  );
                }
              }
            }
            ,
            child: _isCheckingIn? CircularProgressIndicator(color: Colors.green,) :Text(
              "Check In",
              style: GoogleFonts.radley(
                  fontSize: 24,
                  color: Colors.green
              ),
            ),
            style: TextButton.styleFrom(
                elevation: 5,
                foregroundColor: Colors.blue
            ),
          ),
        ),
        SizedBox(height: 20),
        // Container(
        //   width: screenWidth*0.65,
        //   decoration: BoxDecoration(
        //       borderRadius: BorderRadius.circular(20),
        //       color: Colors.white
        //   ),
        //   child: TextButton(
        //     onPressed: (){
        //       //Will be stored on checkedStudents and notifications will be sent to the parent
        //     },
        //     child: Text(
        //       "Get Student details",
        //       style: GoogleFonts.robotoCondensed(
        //           fontSize: 20,
        //           color: Colors.black
        //       ),
        //     ),
        //     style: TextButton.styleFrom(
        //         elevation: 5,
        //         foregroundColor: Colors.blue
        //     ),
        //   ),
        // ),
        // SizedBox(height: 20),
        Container(
          width: screenWidth*0.65,
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: Colors.white
          ),
          child: TextButton(
            onPressed: (){
              _startScan();
            },
            child: Text(
              "Scan Another",
              style: GoogleFonts.robotoCondensed(
                  fontSize: 20,
                  color: Colors.black
              ),
            ),
            style: TextButton.styleFrom(
                elevation: 5,
                foregroundColor: Colors.blue
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVisitorButton(double screenWidth){
    return Container(
      width: screenWidth * 0.6,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextButton(
        onPressed: (){
          Navigator.pushNamed(context, "/add_visitor");
        },
        child: Text(
          "Add visitor",
          style: GoogleFonts.robotoCondensed(
            fontSize: 24,
            color: Colors.black,
          ),
        ),
      ),
    );
  }

}
