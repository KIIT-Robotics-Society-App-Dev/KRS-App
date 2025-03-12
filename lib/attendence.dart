import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class MarkAttendance extends StatefulWidget {
  const MarkAttendance({super.key});

  @override
  State<MarkAttendance> createState() => _MarkAttendanceState();
}

class _MarkAttendanceState extends State<MarkAttendance> {
  final TextEditingController _searchController = TextEditingController();
  String searchQuery = "";

  final List<Map<String, String>> students = [
    {"name": "Saswat Ranjan Behera", "rollNo": "2305408", "domain": "Flutter"},
    {"name": "Shivam", "rollNo": "2305409", "domain": "Web Development"},
    {"name": "Abhrajit", "rollNo": "2305410", "domain": "Android"},
    {"name": "Ashmita", "rollNo": "2305411", "domain": "Data Science"},
    {"name": "Debmalya", "rollNo": "2305412", "domain": "Machine Learning"},
  ];

  List<Map<String, String>> get filteredStudents => students
      .where((student) =>
          student["name"]!.toLowerCase().contains(searchQuery.toLowerCase()) ||
          student["rollNo"]!.contains(searchQuery) ||
          student["domain"]!.toLowerCase().contains(searchQuery.toLowerCase()))
      .toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Attendance',
          style: GoogleFonts.orbitron(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 18, 4, 93),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.fromARGB(255, 18, 4, 93),
              Color.fromARGB(137, 67, 57, 180)
            ],
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 10),
            SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextField(
                  controller: _searchController,
                  style: GoogleFonts.orbitron(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Search by name, roll no. or domain',
                    hintStyle: GoogleFonts.orbitron(color: Colors.grey[400]),
                    prefixIcon:
                        const Icon(Icons.search, color: Colors.amberAccent),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                          color: Colors.amberAccent, width: 1.5),
                    ),
                    focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                            color: Colors.amberAccent, width: 2)),
                  ),
                  onChanged: (val) {
                    setState(() => searchQuery = val);
                  },
                ),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: filteredStudents.length,
                itemBuilder: (context, index) => AttendanceCard(
                    name: filteredStudents[index]["name"]!,
                    rollNo: filteredStudents[index]["rollNo"]!,
                    domain: filteredStudents[index]["domain"]!),
              ),
            ),
            const SizedBox(height: 10),
            GlowingButton(
              onPressed: () {
                // Submit attendance logic here
              },
              text: 'Save Attendance',
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class AttendanceCard extends StatefulWidget {
  final String name;
  final String rollNo;
  final String domain;

  const AttendanceCard({
    super.key,
    required this.name,
    required this.rollNo,
    required this.domain,
  });

  @override
  State<AttendanceCard> createState() => _AttendanceCardState();
}

class _AttendanceCardState extends State<AttendanceCard> {
  bool isPresent = true;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color.fromARGB(255, 166, 3, 3).withOpacity(0.1),
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        leading: const Icon(Icons.account_circle,
            color: Color.fromARGB(255, 255, 184, 52), size: 35),
        title: Text(widget.name,
            style: GoogleFonts.orbitron(fontSize: 16, color: Colors.white)),
        subtitle:
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Roll No.: ${widget.rollNo}',
              style: GoogleFonts.orbitron(color: Colors.grey[300])),
          Text('Domain: ${widget.domain}',
              style: GoogleFonts.orbitron(
                  color: Colors.amberAccent, fontSize: 13)),
        ]),
        trailing: Switch(
            activeColor: const Color.fromARGB(255, 38, 250, 0),
            inactiveThumbColor: const Color.fromARGB(255, 255, 0, 0),
            value: isPresent,
            onChanged: (val) {
              setState(() => isPresent = val);
            }),
      ),
    );
  }
}

class GlowingButton extends StatefulWidget {
  final VoidCallback onPressed;
  final String text;

  const GlowingButton({super.key, required this.onPressed, required this.text});

  @override
  State<GlowingButton> createState() => _GlowingButtonState();
}

class _GlowingButtonState extends State<GlowingButton> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (event) => setState(() => _isHovering = true),
      onExit: (event) => setState(() => _isHovering = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
            boxShadow: _isHovering
                ? [
                    BoxShadow(
                        color: Colors.amberAccent.withOpacity(0.6),
                        blurRadius: 15,
                        spreadRadius: 5)
                  ]
                : []),
        child: ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 237, 170, 0),
                padding:
                    const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10))),
            onPressed: widget.onPressed,
            child: Text(widget.text,
                style: GoogleFonts.orbitron(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white))),
      ),
    );
  }
}
