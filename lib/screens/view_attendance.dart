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

import '../../../companyName.dart';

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

  int? selectedMonth;
  int? selectedYear;
  final int _maxWorkingHours = 8; // The overtime variable

  void _searchStudent(){
    String name = _searchController.text.trim();
    String formattedName = "${name[0].toUpperCase() + name.substring(1) }";
    Query query = FirebaseFirestore.instance.collection(companyName).doc("checkedStudents").collection("entries");

    query = query
        .orderBy('name')
        .startAt([formattedName])
        .endAt([formattedName + '\uf8ff']);

    setState(() {
      _filteredQuery = query;
    });
  }

  void _toggleFilter() {
    setState(() {
      _showFilter = !_showFilter;
    });
  }

  Future<void> _pickMonthYear(BuildContext context) async {
    final now = DateTime.now();
    int tempMonth = selectedMonth ?? now.month;
    int tempYear = selectedYear ?? now.year;

    await showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text("Choose Month & Year"),
          content: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              DropdownButton<int>(
                value: tempMonth,
                items: List.generate(12, (index) {
                  return DropdownMenuItem(
                    value: index + 1,
                    child: Text(DateFormat.MMMM().format(DateTime(0, index + 1))),
                  );
                }),
                onChanged: (value) {
                  setState(() {
                    tempMonth = value!;
                  });
                },
              ),
              DropdownButton<int>(
                value: tempYear,
                items: List.generate(6, (index) {
                  final year = now.year - 3 + index;
                  return DropdownMenuItem(
                    value: year,
                    child: Text(year.toString()),
                  );
                }),
                onChanged: (value) {
                  setState(() {
                    tempYear = value!;
                  });
                },
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  selectedMonth = tempMonth;
                  selectedYear = tempYear;
                });
                Navigator.pop(ctx);
                _downloadMonthlyReport();
              },
              child: const Text("OK"),
            ),
          ],
        );
      },
    );
  }

  Future<void> _applyFilters() async {
    Query query = FirebaseFirestore.instance
        .collection(companyName)
        .doc("checkedStudents")
        .collection("entries");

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

  Future<void> _downloadDailyReport() async {
    await _downloadData(isMonthly: false);
  }

  Future<void> _downloadMonthlyReport() async {
    if (selectedMonth == null || selectedYear == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select month & year first")),
      );
      return;
    }
    await _downloadData(isMonthly: true);
  }

  Future<void> _downloadData({bool isMonthly = false}) async {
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
            const SnackBar(
              content: Text("Storage permission denied"),
              backgroundColor: Colors.red,
            ),
          );
          return;
        }
      }

      final now = DateTime.now();
      final int year = selectedYear ?? now.year;
      final int month = selectedMonth ?? now.month;
      final int daysInMonth = DateUtils.getDaysInMonth(year, month);

      int endDay;
      if (!isMonthly && year == now.year && month == now.month) {
        endDay = now.day;
      } else {
        endDay = daysInMonth;
      }

      final DateTime startDate = DateTime(year, month, 1);
      final DateTime endDate = DateTime(year, month, endDay);

      Query query = FirebaseFirestore.instance
          .collection(companyName)
          .doc("checkedStudents")
          .collection("entries")
          .orderBy("timestamp")
          .where("timestamp", isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .where("timestamp", isLessThan: Timestamp.fromDate(endDate.add(const Duration(days: 1))));

      QuerySnapshot snapshot = await query.get();

      Map<String, List<Map<String, dynamic>>> shiftData = {};
      for (var doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final String empId = data["id"]?.toString() ?? "";
        final String empName = data["name"]?.toString() ?? "";
        final DateTime ts = (data["timestamp"] as Timestamp).toDate();
        final String entryType = data["entryType"]?.toString() ?? "";

        if (!shiftData.containsKey(empId)) {
          shiftData[empId] = [];
        }

        shiftData[empId]!.add({
          "timestamp": ts,
          "entryType": entryType,
          "name": empName,
        });
      }

      Map<String, Map<String, dynamic>> groupedData = {};
      Map<String, String> employeeMap = {};

      for (var empId in shiftData.keys) {
        final entries = shiftData[empId]!;
        entries.sort((a, b) => a["timestamp"].compareTo(b["timestamp"]));

        DateTime? lastInTime;
        Map<String, dynamic>? currentShift;

        for (var entry in entries) {
          final DateTime ts = entry["timestamp"];
          final String entryType = entry["entryType"];
          final String empName = entry["name"];

          if (entryType == "In") {
            if (currentShift != null && lastInTime != null) {
              final String shiftKey = "$empId-${lastInTime.millisecondsSinceEpoch}";
              groupedData[shiftKey] = currentShift;
            }
            currentShift = {
              "id": empId,
              "name": empName,
              "inDateTime": ts,
              "inTime": DateFormat.Hm().format(ts),
              "outDateTime": null,
              "outTime": "",
              "shiftDate": DateFormat("yyyy-MM-dd").format(ts),
            };
            lastInTime = ts;
          } else if (entryType == "Out" && currentShift != null && lastInTime != null) {
            final Duration timeSinceIn = ts.difference(lastInTime);
            if (timeSinceIn.inHours <= 24) {
              currentShift["outDateTime"] = ts;
              currentShift["outTime"] = DateFormat.Hm().format(ts);
              final String shiftKey = "$empId-${lastInTime.millisecondsSinceEpoch}";
              groupedData[shiftKey] = currentShift;
              currentShift = null;
              lastInTime = null;
            }
          }
          employeeMap[empId] = empName;
        }

        if (currentShift != null && lastInTime != null) {
          final String shiftKey = "$empId-${lastInTime.millisecondsSinceEpoch}";
          groupedData[shiftKey] = currentShift;
        }
      }

      Map<String, int> daysPresent = { for (var id in employeeMap.keys) id: 0 };
      Map<String, Duration> monthlyOvertime = { for (var id in employeeMap.keys) id: Duration.zero };
      final int totalWorkingDays = DateUtils.getDaysInMonth(year, month);

      List<List<dynamic>> rows = [];
      if (isMonthly) {
        final Duration standardShift = Duration(hours: _maxWorkingHours);
        for (var entry in groupedData.values) {
          final String empId = entry["id"];
          final DateTime? inDt = entry["inDateTime"];
          final DateTime? outDt = entry["outDateTime"];
          if (inDt != null && outDt != null && !outDt.isBefore(inDt)) {
            daysPresent[empId] = (daysPresent[empId] ?? 0) + 1;
            final Duration workDur = outDt.difference(inDt);
            if (workDur > standardShift) {
              monthlyOvertime[empId] = (monthlyOvertime[empId] ?? Duration.zero) + (workDur - standardShift);
            }
          }
        }

        rows.add([]);
        rows.add(["Employee ID", "Employee Name", "Month", "Total Working Days", "Days Present", "Total Overtime(HH:MM)"]);
        for (var entry in employeeMap.entries) {
          final String empId = entry.key;
          final String empName = entry.value;
          final Duration ot = monthlyOvertime[empId] ?? Duration.zero;
          final String overtimeStr = "${ot.inHours.toString().padLeft(2, '0')}:${(ot.inMinutes % 60).toString().padLeft(2, '0')}";
          rows.add([empId, empName, "${DateFormat.MMMM().format(DateTime(year, month))} $year", totalWorkingDays, daysPresent[empId], overtimeStr]);
        }
      } else {
        rows.add(["Employee Daily Attendance Log Summary (From ${DateFormat('dd MMM').format(startDate)} To ${DateFormat('dd MMM').format(endDate)})"]);
        rows.add([]);
        rows.add(["Company Name", companyName]);
        rows.add(["Month/ Year", "${DateFormat.MMMM().format(DateTime(year, month))} $year"]);
        rows.add([]);

        List<dynamic> header = ["Employee Name", "Employee ID"];
        for (int d = 1; d <= endDay; d++) {
          header.add("Day $d In Time");
          header.add("Day $d Out Time");
          header.add("Total working hour(HH:MM)");
          header.add("Total overtime hour(HH:MM)");
        }
        rows.add(header);

        final Duration standardShift = Duration(hours: _maxWorkingHours);
        for (var empEntry in employeeMap.entries) {
          final String empId = empEntry.key;
          final String empName = empEntry.value;
          List<dynamic> row = [empName, empId];

          for (int d = 1; d <= endDay; d++) {
            final DateTime dayDate = DateTime(year, month, d);
            final String dayKey = DateFormat("yyyy-MM-dd").format(dayDate);
            String inTime = "-";
            String outTime = "-";
            String totalWork = "-";
            String overtime = "-";

            final shiftsOnDay = groupedData.entries.where((entry) {
              final shift = entry.value;
              final DateTime? inDt = shift["inDateTime"];
              return inDt != null && DateFormat("yyyy-MM-dd").format(inDt) == dayKey;
            }).toList();

            if (shiftsOnDay.isNotEmpty) {
              final shift = shiftsOnDay.first.value;
              inTime = shift["inTime"] ?? "-";
              outTime = shift["outTime"] ?? "-";
              if (inTime.isNotEmpty && outTime.isNotEmpty) {
                final DateTime inDt = shift["inDateTime"] as DateTime;
                final DateTime outDt = shift["outDateTime"] as DateTime;
                if (!outDt.isBefore(inDt)) {
                  final Duration workDur = outDt.difference(inDt);
                  totalWork = "${workDur.inHours.toString().padLeft(2, '0')}:${(workDur.inMinutes % 60).toString().padLeft(2, '0')}";
                  if (workDur > standardShift) {
                    final Duration ot = workDur - standardShift;
                    overtime = "${ot.inHours.toString().padLeft(2, '0')}:${(ot.inMinutes % 60).toString().padLeft(2, '0')}";
                  }
                }
              }
            }
            row.add(inTime);
            row.add(outTime);
            row.add(totalWork);
            row.add(overtime);
          }
          rows.add(row);
        }
      }

      String csv = const ListToCsvConverter().convert(rows);
      Directory? dir;
      if (Platform.isAndroid) {
        dir = Directory('/storage/emulated/0/Download');
      } else {
        dir = await getApplicationDocumentsDirectory();
      }

      final safeTime = DateFormat("yyyy-MM-dd_HH-mm-ss").format(DateTime.now());
      final fileName = isMonthly
          ? "${companyName} Monthly Attendance Report $safeTime.csv"
          : "${companyName} Daily Attendance Report $safeTime.csv";
      final file = File("${dir.path}/$fileName");
      await file.writeAsString(csv);

      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("$fileName saved successfully"), backgroundColor: Colors.green),
      );
    } catch (e) {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error while saving: $e"), backgroundColor: Colors.red),
      );
    }
  }

  void _showDownloadOptions() {
    String _selectedOption = "Daily";

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text("Choose Report Type",
                  style: GoogleFonts.robotoCondensed(
                      fontWeight: FontWeight.bold, fontSize: 20)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  RadioListTile<String>(
                    title: const Text("Daily Report"),
                    value: "Daily",
                    groupValue: _selectedOption,
                    onChanged: (value) {
                      setState(() => _selectedOption = value!);
                    },
                  ),
                  RadioListTile<String>(
                    title: const Text("Monthly Report"),
                    value: "Monthly",
                    groupValue: _selectedOption,
                    onChanged: (value) {
                      setState(() => _selectedOption = value!);
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    if (_selectedOption == "Daily") {
                      _downloadDailyReport();
                    } else {
                      _pickMonthYear(context);
                    }
                  },
                  child: const Text("OK"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _filteredQuery = FirebaseFirestore.instance
        .collection(companyName)
        .doc("checkedStudents")
        .collection("entries")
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
                              ? CircularProgressIndicator(color: Colors.white,)
                              : IconButton(
                              onPressed: _showDownloadOptions,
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
              hintText: "Search Employee Entry",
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
                  color: Colors.blue,
                  size: 30,
                ),
                color: Colors.white,
              )
          ),
          cursorColor: Colors.white,
          style: GoogleFonts.poppins(
              color: Colors.blue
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
          color: Color(0xFF5481AA),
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

  Widget _buildAttendanceTable(BuildContext context, double screenWidth, double screenHeight) {
    return StreamBuilder<QuerySnapshot>(
      stream: _filteredQuery.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Text(
            "Error in loading data.",
            style: GoogleFonts.robotoCondensed(
              color: Colors.red,
              fontSize: 20,
            ),
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.blue),
          );
        }

        final students = snapshot.data!.docs;
        if (students.isEmpty) {
          return Center(
            child: Text(
              "No entries found",
              style: GoogleFonts.robotoCondensed(
                color: Colors.red,
                fontSize: 24,
              ),
            ),
          );
        }

        Map<String, Map<String, dynamic>> groupedData = {};

        for (var doc in students) {
          final data = doc.data() as Map<String, dynamic>;
          final Timestamp ts = data["timestamp"];
          final dateTime = ts.toDate();
          final date = DateFormat("dd/MM/yyyy").format(dateTime);

          final entryType = data["entryType"];
          final id = data["id"] ?? "N/A";
          final name = data["name"] ?? "N/A";
          final reason = data["reason"] ?? "N/A";

          String key = "$id-${groupedData.length}";

          if (entryType == "In") {
            groupedData[key] = {
              "date": date,
              "name": name,
              "id": id,
              "inTime": DateFormat("HH:mm").format(dateTime),
              "inDateTime": dateTime,
              "outTime": null,
              "outDateTime": null,
              "reason": reason,
            };
          } else if (entryType == "Out") {
            String? openKey = groupedData.keys.lastWhere(
                  (k) => k.startsWith(id) && groupedData[k]!["outTime"] == null,
              orElse: () => '',
            );

            if (openKey.isNotEmpty) {
              groupedData[openKey]!["outTime"] = DateFormat("HH:mm").format(dateTime);
              groupedData[openKey]!["outDateTime"] = dateTime;
            } else {
              groupedData[key] = {
                "date": date,
                "name": name,
                "id": id,
                "inTime": null,
                "inDateTime": null,
                "outTime": DateFormat("HH:mm").format(dateTime),
                "outDateTime": dateTime,
                "reason": reason
              };
            }
          }
        }

        List<DataRow> rows = [];

        groupedData.forEach((_, value) {
          String inTime = value["inTime"] ?? "Not Checked In";
          String outTime = value["outTime"] ?? "Not Checked Out";
          DateTime? inDateTime = value["inDateTime"];
          DateTime? outDateTime = value["outDateTime"];

          int totalHours = 0;
          int totalMinutes = 0;

          if (inDateTime != null && outDateTime != null) {
            try {
              Duration diff = outDateTime.difference(inDateTime);
              totalHours = diff.inHours;
              totalMinutes = diff.inMinutes % 60;
            } catch (e) {
              totalHours = 0;
              totalMinutes = 0;
            }
          }

          rows.add(
            DataRow(
              cells: [
                DataCell(Text(value["date"], style: GoogleFonts.raleway(fontSize: 17))),
                DataCell(Text(value["name"], style: GoogleFonts.raleway(fontSize: 17))),
                DataCell(Text(value["id"], style: GoogleFonts.raleway(fontSize: 17))),
                DataCell(Text(inTime, style: GoogleFonts.raleway(fontSize: 17))),
                DataCell(Text(outTime, style: GoogleFonts.raleway(fontSize: 17))),
                DataCell(Text(totalHours.toString(), style: GoogleFonts.raleway(fontSize: 17))),
                DataCell(Text(totalMinutes.toString(), style: GoogleFonts.raleway(fontSize: 17))),
                DataCell(Text(value["reason"] ?? "N/A", style: GoogleFonts.raleway(fontSize: 17))),
              ],
            ),
          );
        });

        return Container(
          width: screenWidth * 0.95,
          padding: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFADD5FD),
            borderRadius: BorderRadius.circular(10),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columnSpacing: 24,
              columns: [
                DataColumn(label: Text("Date", style: GoogleFonts.robotoCondensed(fontSize: 20, fontWeight: FontWeight.bold))),
                DataColumn(label: Text("Name", style: GoogleFonts.robotoCondensed(fontSize: 20, fontWeight: FontWeight.bold))),
                DataColumn(label: Text("Employee Code", style: GoogleFonts.robotoCondensed(fontSize: 20, fontWeight: FontWeight.bold))),
                DataColumn(label: Text("In Time (HH:MM)", style: GoogleFonts.robotoCondensed(fontSize: 20, fontWeight: FontWeight.bold))),
                DataColumn(label: Text("Out Time (HH:MM)", style: GoogleFonts.robotoCondensed(fontSize: 20, fontWeight: FontWeight.bold))),
                DataColumn(label: Text("Total Hours (HH)", style: GoogleFonts.robotoCondensed(fontSize: 20, fontWeight: FontWeight.bold))),
                DataColumn(label: Text("Total Minutes (MM)", style: GoogleFonts.robotoCondensed(fontSize: 20, fontWeight: FontWeight.bold))),
                DataColumn(label: Text("Reason", style: GoogleFonts.robotoCondensed(fontSize: 20, fontWeight: FontWeight.bold))),
              ],
              rows: rows,
            ),
          ),
        );
      },
    );
  }
}