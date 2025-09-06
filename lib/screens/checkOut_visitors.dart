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

class CheckOutVisitors extends StatefulWidget {
  const CheckOutVisitors({super.key});

  @override
  State<CheckOutVisitors> createState() => _ShowVisitorsState();
}

class _ShowVisitorsState extends State<CheckOutVisitors> {
  final TextEditingController _searchController = TextEditingController();
  bool _showFilter = false;
  String selectedEntryType = 'In';
  DateTime? selectedDate;
  late Query _filteredQuery;
  Set<String> selectedVisitors = {};

  void _toggleFilter() {
    setState(() {
      _showFilter = !_showFilter;
    });
  }

  Future<void> _applyFilters() async {
    Query query = FirebaseFirestore.instance
        .collection(companyName)
        .doc("Visitors")
        .collection("VisitorInfo")
        .where("entryType", isEqualTo: "In")
        .orderBy('timestamp', descending: false);

    if (selectedDate != null) {
      final startOfDay =
      DateTime(selectedDate!.year, selectedDate!.month, selectedDate!.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      query = query
          .where('timestamp',
          isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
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
        .collection("VisitorInfo")
        .where("entryType", isEqualTo: "In");

    if (input.isEmpty) {
      setState(() {
        _filteredQuery = base.orderBy('timestamp', descending: true);
      });
      return;
    }

    final isPhone = RegExp(r'^\d{6,}$').hasMatch(input);
    Query query;

    if (isPhone) {
      query = base.where('visitorPhoneNumber', isEqualTo: input);
    } else {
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

  @override
  void initState() {
    super.initState();
    _filteredQuery = FirebaseFirestore.instance
        .collection(companyName)
        .doc("Visitors")
        .collection("VisitorInfo")
        .where("entryType", isEqualTo: "In")
        .orderBy('timestamp', descending: false);
  }

  Future<void> _markCheckOut() async {
    final batch = FirebaseFirestore.instance.batch();

    for (final id in selectedVisitors) {
      final ref = FirebaseFirestore.instance
          .collection(companyName)
          .doc("Visitors")
          .collection("VisitorInfo")
          .doc(id);

      batch.update(ref, {
        'entryType': 'Out',
        'checkOutTime': Timestamp.now(),
      });
    }

    await batch.commit();

    setState(() {
      selectedVisitors.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Visitors checked out successfully!")),
    );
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
                    const SizedBox(height: 40),
                    _buildSearchbar(screenWidth, screenHeight),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        GestureDetector(
                          onTap: _toggleFilter,
                          child: Padding(
                            padding:
                            const EdgeInsets.only(left: 20.0, top: 20),
                            child: Row(
                              children: [
                                const Icon(Icons.tune,
                                    color: Colors.blue, size: 38),
                                const SizedBox(width: 10),
                                Text(
                                  "Filters",
                                  style: GoogleFonts.robotoCondensed(
                                      color: Colors.blue, fontSize: 27),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _buildAttendanceTable(context, screenWidth, screenHeight),
                    const SizedBox(height: 20),
                    if (selectedVisitors.isNotEmpty)
                      ElevatedButton.icon(
                        onPressed: _markCheckOut,
                        icon: const Icon(Icons.exit_to_app),
                        label: const Text("Check Out Selected"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 12),
                        ),
                      ),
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
      decoration: const BoxDecoration(
        color: Color(0xFFADD5FD),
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
              width: 130,
              height: 60,
              decoration: BoxDecoration(
                image: const DecorationImage(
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
      width: screenWidth * 0.9,
      height: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.blue),
      ),
      child: Padding(
        padding: const EdgeInsets.only(left: 20.0),
        child: TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: "Search Visitor to Check Out",
            hintStyle: GoogleFonts.robotoCondensed(color: Colors.blue, fontSize: 18),
            border: InputBorder.none,
            suffixIcon: IconButton(
              onPressed: _searchVisitor,
              icon: const Icon(Icons.search, color: Colors.blue, size: 30),
            ),
          ),
          cursorColor: Colors.blue,
          style: GoogleFonts.robotoCondensed(color: Colors.blue),
          onChanged: (value) => _searchVisitor(),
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
        height: 220,
        width: screenWidth * 0.8,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFADD5FD),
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
                Text("Filter Options",
                    style: GoogleFonts.raleway(
                        fontWeight: FontWeight.bold, fontSize: 20)),
                IconButton(
                  onPressed: _toggleFilter,
                  icon: const Icon(Icons.cancel_outlined),
                ),
              ],
            ),
            const SizedBox(height: 12),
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
                padding:
                const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  selectedDate == null
                      ? "Select Date"
                      : DateFormat('yMMMd').format(selectedDate!),
                  style: GoogleFonts.raleway(color: Colors.black, fontSize: 16),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                onPressed: _applyFilters,
                icon: const Icon(Icons.filter_alt),
                label: Text("Apply",
                    style:
                    GoogleFonts.raleway(fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.blue,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttendanceTable(BuildContext context, double screenWidth, double screenHeight) {
    return StreamBuilder<QuerySnapshot>(
      stream: _filteredQuery.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Text("Error loading data",
              style: GoogleFonts.robotoCondensed(
                  color: Colors.red, fontSize: 20));
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
              child: CircularProgressIndicator(color: Colors.white));
        }

        final students = snapshot.data!.docs;
        if (students.isEmpty) {
          return Center(
              child: Text("No entries found",
                  style: GoogleFonts.robotoCondensed(
                      color: Colors.red, fontSize: 24)));
        }

        return Container(
          width: screenWidth * 0.95,
          decoration: BoxDecoration(
            color: const Color(0xFFADD5FD),
            borderRadius: BorderRadius.circular(15),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columnSpacing: 24,
              columns: [
                DataColumn(
                  label: Text("Select",
                      style: GoogleFonts.robotoCondensed(
                          fontSize: 20, fontWeight: FontWeight.bold)),
                ),
                DataColumn(
                  label: Text("Check In Time",
                      style: GoogleFonts.robotoCondensed(
                          fontSize: 20, fontWeight: FontWeight.bold)),
                ),
                DataColumn(
                    label: Text("Visitor Name",
                        style: GoogleFonts.robotoCondensed(
                            fontSize: 20, fontWeight: FontWeight.bold))),
                DataColumn(
                    label: Text("Phone Number",
                        style: GoogleFonts.robotoCondensed(
                            fontSize: 20, fontWeight: FontWeight.bold))),
                DataColumn(
                    label: Text("Reason",
                        style: GoogleFonts.robotoCondensed(
                            fontSize: 20, fontWeight: FontWeight.bold))),
                DataColumn(
                    label: Text("Meet whom",
                        style: GoogleFonts.robotoCondensed(
                            fontSize: 20, fontWeight: FontWeight.bold))),
                DataColumn(
                    label: Text("Coming From",
                        style: GoogleFonts.robotoCondensed(
                            fontSize: 20, fontWeight: FontWeight.bold))),
                DataColumn(
                    label: Text("Entry Type",
                        style: GoogleFonts.robotoCondensed(
                            fontSize: 20, fontWeight: FontWeight.bold))),
                DataColumn(
                    label: Text("Marked By",
                        style: GoogleFonts.robotoCondensed(
                            fontSize: 20, fontWeight: FontWeight.bold))),
              ],
              rows: students.map((doc) {
                final data = doc.data() as Map<String, dynamic>;
                final id = doc.id;
                final timestamp = data['timestamp'] as Timestamp?;
                final firstName = data['visitorFirstName'] ?? 'N/A';
                final lastName = data['visitorLastName'] ?? '';
                final visitorName = "$firstName $lastName";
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
                  cells: [
                    DataCell(
                      Checkbox(
                        value: selectedVisitors.contains(id),
                        onChanged: (value) {
                          setState(() {
                            if (value == true) {
                              selectedVisitors.add(id);
                            } else {
                              selectedVisitors.remove(id);
                            }
                          });
                        },
                      ),
                    ),
                    DataCell(Text(formattedTime,
                        style: GoogleFonts.raleway(fontSize: 17))),
                    DataCell(Text(visitorName,
                        style: GoogleFonts.raleway(fontSize: 17))),
                    DataCell(Text(phoneNumber,
                        style: GoogleFonts.raleway(fontSize: 17))),
                    DataCell(Text(reason,
                        style: GoogleFonts.raleway(fontSize: 17))),
                    DataCell(Text(meetWhom,
                        style: GoogleFonts.raleway(fontSize: 17))),
                    DataCell(Text(comingFrom,
                        style: GoogleFonts.raleway(fontSize: 17))),
                    DataCell(Text(entryType,
                        style: GoogleFonts.raleway(fontSize: 17))),
                    DataCell(Text(markedBy,
                        style: GoogleFonts.raleway(fontSize: 17))),
                  ],
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }
}
