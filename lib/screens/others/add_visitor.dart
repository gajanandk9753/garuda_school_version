import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:school_guardian/companyName.dart';
import 'package:school_guardian/custom/custom_container.dart';

class AddVisitor extends StatefulWidget {
  AddVisitor({super.key});

  @override
  State<AddVisitor> createState() => _AddVisitorState();
}

class _AddVisitorState extends State<AddVisitor> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _purposeController = TextEditingController();
  bool _isLoading = false;
  String? _entryType;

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
    String visitorName = _nameController.text.trim().toString();
    String purpose = _purposeController.text.trim().toString();
    final now = DateTime.now();
    final timestamp = "${DateFormat.Hms().format(now)} ${DateFormat('dd-MM-yyyy').format(now)}";
    final markedBy = FirebaseAuth.instance.currentUser!.email.toString();
    if(visitorName.isEmpty || purpose.isEmpty){
      _showAlertDialog("Please add the requires fields");
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try{
      await FirebaseFirestore.instance.collection(companyName).doc("Visitors").collection("visitorRecords").add({
        "visitorName": visitorName,
        "purpose" : purpose,
        "entryType": _entryType,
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
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    return SafeArea(
      child: Scaffold(
        body: CustomBgContainer(
          child: Column(
            children: [
              _buildAppBar(screenWidth),
               Expanded(child: SingleChildScrollView(
                 child: Column(
                   children: [
                     SizedBox(height: 200,),
                     _buildAddVisitorBar(),
                     SizedBox(height: 10,),
                   ],
                 ),
               ))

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

  Widget _buildAddVisitorBar() {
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
              Text("Add visitor informations", style: GoogleFonts.robotoCondensed(fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  hintText: "Name of visitor",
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
                controller: _purposeController,
                decoration: InputDecoration(
                  hintText: "Purpose of visit",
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
              DropdownButtonFormField<String>(
                value: _entryType,
                decoration: InputDecoration(
                  hintText: "Select In/Out",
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
                items: ['In', 'Out'].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value, style: GoogleFonts.robotoCondensed()),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _entryType = newValue;
                  });
                },
                validator: (value) => value == null ? 'Please select In/Out' : null,
              ),
              SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveVisitor,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: _isLoading
                      ? CircularProgressIndicator(color: Colors.white)
                      : const Text(
                    "Save",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
