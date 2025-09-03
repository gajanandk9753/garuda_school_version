import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:csv/csv.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:school_guardian/companyName.dart';
import 'package:school_guardian/custom/custom_container.dart';

class ShowVisitors extends StatefulWidget {
  const ShowVisitors({super.key});

  @override
  State<ShowVisitors> createState() => _ShowVisitorsState();
}

class _ShowVisitorsState extends State<ShowVisitors> {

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
    Query query = FirebaseFirestore.instance
        .collection(companyName)
        .doc("Visitors")
        .collection("VisitorInfo")
        .orderBy('timestamp', descending: false);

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

  void _searchVisitor() {
    final input = _searchController.text.trim();

    final base = FirebaseFirestore.instance
        .collection(companyName)
        .doc("Visitors")
        .collection("VisitorInfo");

    if (input.isEmpty) {
      setState(() {
        _filteredQuery = base.orderBy('timestamp', descending: true);
      });
      return;
    }

    final isPhone = RegExp(r'^\d{6,}$').hasMatch(input);
    Query query;

    if (isPhone) {
      // exact phone match
      query = base.where('visitorPhoneNumber', isEqualTo: input);
    } else {
      // prefix search on first name
      final formatted =
          input[0].toUpperCase() + (input.length > 1 ? input.substring(1) : '');
      query = base
          .orderBy('visitorFirstName')
          .startAt([formatted])
          .endAt(['$formatted\uf8ff']);
    }

    setState(() {
      _filteredQuery = query;
    });
  }

  Future<void> _downloadData() async {
    setState(() => _isSaving = true);

    try {
      if (Platform.isAndroid) {
        if (await Permission.manageExternalStorage.isDenied ||
            await Permission.manageExternalStorage.isPermanentlyDenied) {
          await Permission.manageExternalStorage.request();
        }
        if (!await Permission.manageExternalStorage.isGranted) {
          setState(() => _isSaving = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Storage permission denied"), backgroundColor: Colors.red),
          );
          return;
        }
      }

      final snapshot = await FirebaseFirestore.instance
          .collection(companyName)
          .doc("Visitors")
          .collection("VisitorInfo")
          .orderBy("timestamp")
          .get();

      final rows = <List<dynamic>>[
        [
          "Date/Time",
          "First Name",
          "Last Name",
          "Phone",
          "Reason",
          "Meet Whom",
          "Coming From",
          "Entry Type",
          "Marked By"
        ]
      ];

      for (final doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final ts = data["timestamp"] as Timestamp?;
        final dt = ts?.toDate();
        final formatted = dt != null ? DateFormat("dd/MM/yyyy HH:mm").format(dt) : "";

        rows.add([
          formatted,
          data["visitorFirstName"] ?? "",
          data["visitorLastName"] ?? "",
          data["visitorPhoneNumber"] ?? "",
          data["visitorReason"] ?? "",
          data["visitorMeetWhom"] ?? "",
          data["visitorComingFrom"] ?? "",
          data["entryType"] ?? "",
          data["markedBy"] ?? "",
        ]);
      }

      final csv = const ListToCsvConverter().convert(rows);

      final dir = Platform.isAndroid
          ? Directory('/storage/emulated/0/Download')
          : await getApplicationDocumentsDirectory();

      final fileName = "visitors_${DateFormat("yyyy-MM-dd_HH-mm-ss").format(DateTime.now())}.csv";
      final file = File("${dir.path}/$fileName");
      await file.writeAsString(csv);

      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("$fileName saved successfully"), backgroundColor: Colors.green),
      );
    } catch (e) {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error saving file: $e"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _filteredQuery = FirebaseFirestore.instance
        .collection(companyName)
        .doc("Visitors")
        .collection("VisitorInfo")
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
                                  color: Colors.blue,
                                  size: 38,
                                ),
                                SizedBox(width: 10,),
                                Text(
                                  "Filters",
                                  style: GoogleFonts.robotoCondensed(
                                      color: Colors.blue,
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
                              ? CircularProgressIndicator(color: Colors.blue,)
                              : IconButton(
                              onPressed: (){
                                //Download data in .csv
                                _downloadData();
                              },
                              icon: Icon(Icons.download,color: Colors.blue,size: 28,)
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

  Widget _buildSearchbar(double screenWidth, double screenHeight) {
    return Container(
      width:screenWidth*0.9,
      height: 50,
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.blue)
      ),
      child: Padding(
        padding: EdgeInsets.only(left: 20.0),
        child: TextField(
          controller: _searchController,
          decoration: InputDecoration(
              hintText: "Search visitor",
              hintStyle: GoogleFonts.robotoCondensed(
                  color: Colors.blue,
                  fontSize: 22
              ),
              border: InputBorder.none,
              suffixIcon: IconButton(
                onPressed: (){
                  //Search student
                },
                icon: Icon(
                  Icons.search,
                  color: Colors.blue  ,
                  size: 30,
                ),
                color: Colors.blue,
              )
          ),
          cursorColor: Colors.blue  ,
          style: GoogleFonts.robotoCondensed(
              color: Colors.blue
          ),
          onChanged: (value){
            _searchVisitor();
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
          color: Color(0xFFADD5FD),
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
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.blue,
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
                        foregroundColor: Colors.blue,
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
            decoration: BoxDecoration(
                color: Color(0xFFADD5FD),
                borderRadius: BorderRadius.circular(15)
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
                        "Visitor First Name",
                        style: GoogleFonts.robotoCondensed(
                            fontSize: 20,
                            fontWeight: FontWeight.bold
                        ),
                      )
                  ),
                  DataColumn(
                      label: Text(
                        "Visitor Last Name",
                        style: GoogleFonts.robotoCondensed(
                            fontSize: 20,
                            fontWeight: FontWeight.bold
                        ),
                      )
                  ),
                  DataColumn(
                      label: Text(
                        "Phone Number",
                        style: GoogleFonts.robotoCondensed(
                            fontSize: 20,
                            fontWeight: FontWeight.bold
                        ),
                      )
                  ),
                  DataColumn(
                      label: Text(
                        "Reason",
                        style: GoogleFonts.robotoCondensed(
                            fontSize: 20,
                            fontWeight: FontWeight.bold
                        ),
                      )
                  ),
                  DataColumn(
                      label: Text(
                        "Meet whom",
                        style: GoogleFonts.robotoCondensed(
                            fontSize: 20,
                            fontWeight: FontWeight.bold
                        ),
                      )
                  ),
                  DataColumn(
                      label: Text(
                        "Coming From",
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
                        "Marked By",
                        style: GoogleFonts.robotoCondensed(
                            fontSize: 20,
                            fontWeight: FontWeight.bold
                        ),
                      )
                  ),
                ],
                rows:students.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final timestamp = data['timestamp'] as Timestamp?;
                  final firstName = data['visitorFirstName'] ?? 'N/A';
                  final lastName = data['visitorLastName'] ?? 'N/A';
                  final phoneNumber = data['visitorPhoneNumber'] ?? 'N/A';
                  final reason = data['visitorReason'] ?? 'N/A';
                  final meetWhom = data['visitorMeetWhom'] ?? 'N/A';
                  final comingFrom = data['visitorComingFrom'] ?? 'N/A';
                  final entryType = data['entryType'] ?? 'N/A';
                  final markedBy = data['markedBy'] ?? "N/A";
                  final formattedTime = timestamp != null
                      ? DateFormat('M/dd/yy HH:mm').format(timestamp.toDate())
                      : 'Unknown';

                  return DataRow(
                    onLongPress: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: Text("Delete Entry"),
                          content: Text("Are you sure you want to delete this visitor entry?"),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(false),
                              child: Text("Cancel"),
                            ),
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(true),
                              child: Text("Delete", style: TextStyle(color: Colors.red)),
                            ),
                          ],
                        ),
                      );

                      if (confirm == true) {
                        await FirebaseFirestore.instance
                            .collection(companyName)
                            .doc("Visitors")
                            .collection("VisitorInfo")
                            .doc(doc.id)
                            .delete();

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("Visitor entry deleted"),
                            backgroundColor: Colors.green,
                          ),
                        );
                      }
                    },
                    cells: [
                      DataCell(
                          Text(
                            formattedTime,
                            style: GoogleFonts.raleway(
                                fontSize: 17
                            ),
                          )),
                      DataCell(
                        Text(
                          firstName,
                          style: GoogleFonts.raleway(
                              fontSize: 17
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          lastName,
                          style: GoogleFonts.raleway(
                              fontSize: 17
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          phoneNumber,
                          style: GoogleFonts.raleway(
                              fontSize: 17
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          reason,
                          style: GoogleFonts.raleway(
                              fontSize: 17
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          meetWhom,
                          style: GoogleFonts.raleway(
                              fontSize: 17
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          comingFrom,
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
