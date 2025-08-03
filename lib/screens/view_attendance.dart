import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:csv/csv.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:school_guardian/custom/custom_container.dart';
import 'package:intl/intl.dart';


class ViewAttendance extends StatefulWidget {
  ViewAttendance({super.key});

  @override
  State<ViewAttendance> createState() => _ViewAttendanceState();
}

class _ViewAttendanceState extends State<ViewAttendance> {
  final TextEditingController _searchController = TextEditingController();
  bool _showFilter = false;
  bool _isSaving = false;
  String selectedEntryType = 'All';
  DateTime? selectedDate;
  late Query _filteredQuery;


  void _toggleFilter(){
    setState(() {
      _showFilter = !_showFilter;
    });
  }

  Future<void> _applyFilters() async {
    Query query = FirebaseFirestore.instance.collection("checkedStudents");

    query = query.orderBy('timestamp', descending: false);

    if (selectedEntryType != 'All') {
      query = query.where('entryType', isEqualTo: selectedEntryType);
    }

    if (selectedDate != null) {
      final startOfDay = DateTime(selectedDate!.year, selectedDate!.month, selectedDate!.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      query = query
          .where('timestamp', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .where('timestamp', isLessThan: Timestamp.fromDate(endOfDay));
    }

    setState(() {
      _filteredQuery = query;
      _toggleFilter();
    });
  }

  void _searchStudent(){
    String name = _searchController.text.trim();
    String formattedName = "${name[0].toUpperCase() + name.substring(1) }";
    Query query = FirebaseFirestore.instance.collection("checkedStudents");

    query = query
        .orderBy('name')
        .startAt([formattedName])
        .endAt([formattedName + '\uf8ff']);

    setState(() {
      _filteredQuery = query;
    });
  }

  Future<Directory> getExternalStoragePublicDirectory(String type) async {
    const MethodChannel _channel = MethodChannel('plugins.flutter.io/path_provider_android');
    final String? path = await _channel.invokeMethod<String>(
      'getStoragePublicDirectory',
      type,
    );
    return Directory(path!);
  }

  Future<void> _downloadData() async {
    setState(() {
      _isSaving = true;
    });

    try {
      // Android 11+ needs MANAGE_EXTERNAL_STORAGE
      if (Platform.isAndroid) {
        if (await Permission.manageExternalStorage.isDenied ||
            await Permission.manageExternalStorage.isPermanentlyDenied) {
          await Permission.manageExternalStorage.request();
        }

        if (!await Permission.manageExternalStorage.isGranted) {
          setState(() {
            _isSaving = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Storage permission denied"),
              backgroundColor: Colors.red,
            ),
          );
          return;
        }
      }

      QuerySnapshot snapshot = await FirebaseFirestore.instance.collection("checkedStudents").get();

      List<List<dynamic>> rows = [
        ["Date/Time", "Student Name","ID","Entry Type", "Marked by"]
      ];

      for (var doc in snapshot.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        rows.add([
          data["timestamp"],
          data["name"],
          data["id"],
          data["entryType"],
          data["markedBy"],
        ]);
      }

      String csv = ListToCsvConverter().convert(rows);

      // Save to Downloads folder
      Directory? dir;
      if (Platform.isAndroid) {
        dir = Directory('/storage/emulated/0/Download');
      } else {
        dir = await getApplicationDocumentsDirectory();
      }

      final file = File("${dir.path}/attendance_data${DateFormat("dd-MM-yyyy").format(DateTime.timestamp())}.csv");
      await file.writeAsString(csv);

      setState(() {
        _isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("attendance_data${DateFormat("dd-MM-yyyy").format(DateTime.timestamp())}.csv saved in Downloads folder."),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      setState(() {
        _isSaving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error in saving file: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _filteredQuery = FirebaseFirestore.instance
        .collection("checkedStudents")
        .orderBy('timestamp', descending: false);
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    return SafeArea(
      child: Scaffold(
        body: CustomBgContainer(
          child: Stack(
            children: [
              SingleChildScrollView(
                child: Column(
                  children: [
                    _buildAppBar(screenWidth, screenHeight),
                    SizedBox(height: 40,),
                    _buildSearchbar(screenWidth, screenHeight),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        GestureDetector(
                          onTap: () {
                            // Open a setting bar to add search filters
                            _toggleFilter();
                          },
                          child: Padding(
                            padding: const EdgeInsets.only(left: 20.0,top: 20),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.tune,
                                  color: Colors.white,
                                  size: 38,
                                ),
                                SizedBox(width: 10,),
                                Text(
                                  "Filters",
                                  style: GoogleFonts.robotoCondensed(
                                      color: Colors.white,
                                      fontSize: 27
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 20.0,right: 10),
                          child: _isSaving
                              ? CircularProgressIndicator(color: Colors.white,)
                              : IconButton(
                              onPressed: (){
                                //Download data in .csv
                                _downloadData();
                              },
                              icon: Icon(Icons.download,color: Colors.white,size: 28,)
                          ),
                        )
                      ],
                    ),
                    SizedBox(height: 20),
                    _buildAttendanceTable(context,screenWidth,screenHeight)
                  ],
                ),
              ),
              _buildFilterBar(screenWidth),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(double screenWidth, double screenHeight) {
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
        ],
      ),
    );
  }

  Widget _buildSearchbar(double screenWidth, double screenHeight) {
    return Container(
      width:screenWidth*0.9,
      height: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white)
      ),
      child: Padding(
        padding: EdgeInsets.only(left: 20.0),
        child: TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: "Search Student Entry",
            hintStyle: GoogleFonts.robotoCondensed(
              color: Colors.white,
              fontSize: 22
            ),
            border: InputBorder.none,
            suffixIcon: IconButton(
                onPressed: (){
                  //Search student
                },
                icon: Icon(
                  Icons.search,
                  color: Colors.white,
                  size: 30,
                ),
              color: Colors.white,
            )
          ),
          cursorColor: Colors.white,
          style: GoogleFonts.robotoCondensed(
            color: Colors.white
          ),
          onChanged: (value){
            _searchStudent();
          },
        ),
      ),
    );
  }

  Widget _buildFilterBar(double screenWidth) {
    return Positioned(
      top: _showFilter ? 100 : -300,
      left: screenWidth * 0.1,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height: 270,
        width: screenWidth * 0.8,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Filter Options',
                  style: GoogleFonts.raleway(
                    fontWeight: FontWeight.bold,
                    fontSize: 20
                  )
                ),
                IconButton(
                  onPressed: _toggleFilter,
                  icon: const Icon(Icons.cancel_outlined),
                ),
              ],
            ),
            SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: selectedEntryType,
              hint: const Text("Select Entry Type"),
              items: ['All', 'In', 'Out']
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
                  borderRadius: BorderRadius.circular(10)
                ),
                contentPadding: EdgeInsets.symmetric(horizontal: 12),
                
              ),
            ),
            SizedBox(height: 12),
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: selectedDate ?? DateTime.now(),
                  firstDate: DateTime(2024),
                  lastDate: DateTime(2030),
                );
                if (picked != null) {
                  setState(() {
                    selectedDate = picked;
                  });
                }
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  selectedDate == null
                      ? "Select Date"
                      : DateFormat('yMMMd').format(selectedDate!),
                  style: GoogleFonts.raleway(
                    color: Colors.black,
                    fontSize: 16
                  ),
                ),
              ),
            ),
            SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      _applyFilters();
                    },
                    icon:Icon(Icons.filter_alt),
                    label: Text(
                        "Apply",
                      style: GoogleFonts.raleway(
                        fontWeight: FontWeight.bold
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                if(selectedEntryType != "All" || selectedDate != null)
                Align(
                  alignment: Alignment.centerLeft,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        selectedEntryType = "All";
                        selectedDate = null;
                      });
                    },
                    icon:Icon(Icons.cancel),
                    label: Text(
                      "Clear",
                      style: GoogleFonts.raleway(
                          fontWeight: FontWeight.bold
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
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

  Widget _buildAttendanceTable(BuildContext context,double screenWidth, double screenHeight){
    return StreamBuilder<QuerySnapshot>(
        stream: _filteredQuery.snapshots(),
        builder: (context, snapshot){
          if(snapshot.hasError){
            return Text(
              "Error in loading data.",
              style: GoogleFonts.robotoCondensed(
                color: Colors.red,
                fontSize: 20
              ),
            );
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.white,));
          }

          final students = snapshot.data!.docs;
          if(students.isEmpty){
            return Center(
                child: Text(
                    "No entries found",
                  style: GoogleFonts.robotoCondensed(
                    color: Colors.red,
                    fontSize: 24
                  ),
                ));
          }

          return Container(
            width: screenWidth*0.95,
            padding: EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10)
            ),
            child: SingleChildScrollView(
              scrollDirection:  Axis.horizontal,
              child: DataTable(
                columnSpacing: 24,
                  columns:[
                    DataColumn(
                      label: Text(
                        "Date/Time",
                        style: GoogleFonts.robotoCondensed(
                          fontSize: 20,
                          fontWeight: FontWeight.bold
                        ),
                      ),

                    ),
                    DataColumn(
                        label: Text(
                          "Student Name",
                          style: GoogleFonts.robotoCondensed(
                              fontSize: 20,
                              fontWeight: FontWeight.bold
                          ),
                        )
                    ),
                    DataColumn(
                        label: Text(
                          "Entry Type",
                          style: GoogleFonts.robotoCondensed(
                              fontSize: 20,
                              fontWeight: FontWeight.bold
                          ),
                        )
                    ),
                    DataColumn(
                        label: Text(
                          "Marked by",
                          style: GoogleFonts.robotoCondensed(
                              fontSize: 20,
                              fontWeight: FontWeight.bold
                          ),
                        )
                    ),
                  ],
                  rows:students.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    final rawTimestamp = data["timestamp"];
                    String timestamp;

                    if (rawTimestamp is Timestamp) {
                      timestamp = DateFormat('dd MMM yyyy, hh:mm a').format(rawTimestamp.toDate());
                    } else if (rawTimestamp is String) {
                      timestamp = rawTimestamp;
                    } else {
                      timestamp = "N/A";
                    }

                    final name = data['name'] ?? 'N/A';
                    final entryType = data['entryType'] ?? 'N/A';
                    final markedBy = data['markedBy'] ?? "N/A";

                    return DataRow(
                      cells: [
                        DataCell(
                            Text(
                                timestamp,
                              style: GoogleFonts.raleway(
                                fontSize: 17
                              ),
                            )),
                        DataCell(
                          Text(
                            name,
                            style: GoogleFonts.raleway(
                            fontSize: 17
                        ),
                          ),
                        ),
                        DataCell(
                            Text(
                              entryType,
                              style: GoogleFonts.raleway(
                            fontSize: 17
                        ),)),
                        DataCell(
                            Text(
                              markedBy,
                              style: GoogleFonts.raleway(
                                  fontSize: 17
                              ),)),
                      ],
                    );
                  }).toList(),
              ),
            ),
          );
        }
    );
  }
  
}
