import 'dart:convert';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:school_guardian/custom/custom_container.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;

import '../../companyName.dart';

class ScanIdCheckout extends StatefulWidget {
  const ScanIdCheckout({super.key});

  @override
  State<ScanIdCheckout> createState() => _ScanIdState();
}

class _ScanIdState extends State<ScanIdCheckout> {
  bool _isScanning = false;
  bool _isCheckingOut = false;
  bool success = false;
  Map<String, dynamic>? _scannedData;
  List<Map<String, dynamic>> scannedEntries = [];
  DateTime _lastScanTime = DateTime.now().subtract(Duration(seconds: 2));
  final TextEditingController _reasonController = TextEditingController();

  String? _decryptData(String encryptedStr) {
    try {
      final key = encrypt.Key.fromUtf8('87699762688769976268876997626887'); // 32
      final iv = encrypt.IV.fromUtf8("9407900542940790"); // 16
      final encrypter = encrypt.Encrypter(encrypt.AES(key));
      return encrypter.decrypt64(encryptedStr, iv: iv);
    } catch (e) {
      _showError("$e in reading qr.");
    }
  }

  void _onQRCodeScanned(String rawData) {
    final now = DateTime.now();
    if (now.difference(_lastScanTime) < Duration(seconds: 2)) return;

    try {
      String? decryptedData = _decryptData(rawData);
      final decoded = json.decode(decryptedData!);
      if (decoded is Map<String, dynamic>) {
        final entry = {
          'timestamp': now,
          'name': decoded['name'],
          'id': decoded['id'],
          'dob': decoded['dob'],
          'identity': decoded['identity'],
        };

        setState(() {
          scannedEntries.add(entry);
          _scannedData = decoded;
          _lastScanTime = now;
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
          .collection(companyName)
          .doc('Students')
          .collection("studentData")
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
    const url = 'https://fcm-school-1.onrender.com/send-notification'; // dev-databse
    // const url = 'https://fcm-school-basicdemo.onrender.com/send-notification'; // Prod-database

    final response = await http.post(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'fcmToken': fcmToken,
        'studentName': studentName,
        'entryType': entryType,
      }),
    );

    if (response.statusCode == 200){
      setState(() {
        success = true;
      });
      print("Notification sent");
    } else {
      print("Failed to send: ${response.body}");
    }
  }

  Future<void> _checkOutAll() async {
    final markedBy = FirebaseAuth.instance.currentUser!.email.toString();
    setState(() {
      _isCheckingOut = true;
    });

    try {
      for (var entry in scannedEntries) {
        final name = entry['name'];
        final id = entry['id'];
        final dob = entry['dob'];
        Timestamp timestamp = Timestamp.fromDate(DateTime.now());
        String reason = _reasonController.text.toString();

        // Before check-out, ensure they are not already checked out today
        final startOfDay = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
        final endOfDay = startOfDay.add(Duration(days: 1));

        final alreadyCheckedOut = await FirebaseFirestore.instance
            .collection(companyName)
            .doc("checkedStudents")
            .collection("entries")
            .where("name", isEqualTo: name)
            .where("dob", isEqualTo: dob)
            .where("entryType", isEqualTo: "Out")
            .where("timestamp", isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
            .where("timestamp", isLessThan: Timestamp.fromDate(endOfDay))
            .get();

        if (alreadyCheckedOut.docs.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                "$name is already checked out today. Skipping.",
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
              backgroundColor: Color(0xFFADD5FD),
            ),
          );
          continue;
        }

        final fcmToken = await getFcmTokenFromFirestore(name, dob);
        if (fcmToken != null) {
          await sendNotification(fcmToken, name, 'Out');
        }

        await FirebaseFirestore.instance
            .collection(companyName)
            .doc("checkedStudents")
            .collection("entries").add({
                "name": name,
                "markedBy": markedBy,
                "dob": dob,
                "id": id,
                "entryType": "Out",
                "timestamp": timestamp,
                "reason": reason
        });
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Check-out successful for all entries",
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              color: Colors.green,
            ),
          ),
          backgroundColor: Color(0xFFADD5FD),
        ),
      );

      setState(() {
        scannedEntries.clear();
        _isCheckingOut = false;
      });
    } catch (e) {
      print("Error during check-out: $e");
      setState(() {
        _isCheckingOut = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error during check-out: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;

    return SafeArea(
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(color: Colors.red),
          child: SingleChildScrollView(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            child: Column(
              children: [
                _buildAppBar(screenWidth), // Custom Top Bar
                const SizedBox(height: 10),
                _buildScanner(), // Scanner
                const SizedBox(height: 10),
                if (scannedEntries.isNotEmpty)
                  _buildScannedTable(screenWidth),
                const SizedBox(height: 20),
                _buildActionButtons(screenWidth), // Check-Out Button
                const SizedBox(height: 20),
                _buildReasonTextfield(screenWidth), // Reason input at bottom
              ],
            ),
          ),
        ),
      ),
    );
  }


  Widget _buildAppBar(double screenWidth,) {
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

  Widget _buildScanner() {
    return Container(
      height: 400,
      width: 300,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
      ),
      child: MobileScanner(
        onDetect: (capture) {
          final barcode = capture.barcodes.first;
          final rawValue = barcode.rawValue;
          if (rawValue != null) {
            _onQRCodeScanned(rawValue);
          }
        },
      ),
    );
  }

  Widget _buildScannedTable(double screenWidth) {
    final uniqueEntries = <String, Map<String, dynamic>>{};
    for (var entry in scannedEntries) {
      final key = "${entry['name']}_${entry['dob']}"; // unique key
      uniqueEntries[key] = entry; // overwrites duplicates
    }
    final displayedEntries = uniqueEntries.values.toList();

    return Container(
      width: screenWidth * 0.99,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Scanned Entries",
            style: GoogleFonts.raleway(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text("Timestamp")),
                DataColumn(label: Text("Name")),
                DataColumn(label: Text("ID")),
                DataColumn(label: Text("DOB")),
              ],
              rows: displayedEntries.map((entry) {
                return DataRow(
                  cells: [
                    DataCell(Text(
                        DateFormat('yyyy-MM-dd HH:mm:ss').format(entry['timestamp']))
                    ),
                    DataCell(Text(entry['name'] ?? 'N/A')),
                    DataCell(Text(entry['id'] ?? 'N/A')),
                    DataCell(Text(entry['dob'] ?? 'N/A')),
                  ],
                  onLongPress: () {
                    _showDeleteDialog(entry);
                  },
                );
              }).toList(),
            ),
          )
        ],
      ),
    );
  }

  void _showDeleteDialog(Map<String, dynamic> entry) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Delete Entry"),
          content: Text(
              "Are you sure you want to delete ${entry['name']} (${entry['dob']}) from the scanned list?"),
          actions: [
            TextButton(
              child: Text("Cancel"),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text("Delete", style: TextStyle(color: Colors.red)),
              onPressed: () {
                setState(() {
                  scannedEntries.removeWhere((e) =>
                  e['name'] == entry['name'] && e['dob'] == entry['dob']);
                });
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildActionButtons(double screenWidth) {
    return Column(
      children: [
        Container(
          width: screenWidth * 0.8,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: Colors.white,
          ),
          child: TextButton(
            onPressed: _isCheckingOut ? null : _checkOutAll,
            child: _isCheckingOut
                ? CircularProgressIndicator(color: Colors.red)
                : Text("Check Out All", style: GoogleFonts.poppins(fontSize: 24, color: Colors.red,fontWeight: FontWeight.bold)),
            style: TextButton.styleFrom(elevation: 5, foregroundColor: Colors.blue),
          ),
        ),
      ],
    );
  }

  Widget _buildReasonTextfield(double screenWidth){
    return Container(
      width: screenWidth*0.85,
      margin: EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8)
      ),
      child: TextField(
        controller: _reasonController,
        decoration: InputDecoration(
          hintText: "Reason(Optional)",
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
    );
  }
}
