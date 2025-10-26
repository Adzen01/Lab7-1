import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'model/student.dart';
import 'add_student_screen.dart';
import 'edit_student_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Lab 7 - Student List',
      theme: ThemeData(primarySwatch: Colors.indigo, fontFamily: 'Roboto'),
      home: const StudentListScreen(),
    );
  }
}

class StudentListScreen extends StatefulWidget {
  const StudentListScreen({super.key});

  @override
  State<StudentListScreen> createState() => _StudentListScreenState();
}

class _StudentListScreenState extends State<StudentListScreen> {
  late Future<List<Student>> students;
  List<Student> _filtered = [];
  String _searchQuery = '';

  // ✅ เปลี่ยน IP ให้ตรงกับเครื่องของคุณ
  String apiUrl = "http://192.168.0.70/lab7/api/student.php";

  @override
  void initState() {
    super.initState();
    students = fetchStudents();
  }

  Future<List<Student>> fetchStudents() async {
    final response = await http.get(Uri.parse(apiUrl));
    if (response.statusCode == 200) {
      List jsonResponse = json.decode(response.body);
      return jsonResponse.map((data) => Student.fromJson(data)).toList();
    } else {
      throw Exception('Failed to load students');
    }
  }

  void _filterStudents(String query, List<Student> all) {
    setState(() {
      _searchQuery = query;
      _filtered = all
          .where(
            (s) =>
                s.studentName.toLowerCase().contains(query.toLowerCase()) ||
                s.studentCode.contains(query),
          )
          .toList();
    });
  }

  Future<void> _refreshData() async {
    setState(() {
      students = fetchStudents();
    });
  }

  // 🔹 ลบข้อมูลนักศึกษา
  Future<void> _deleteStudent(String studentCode) async {
    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ยืนยันการลบ'),
        content: Text('คุณต้องการลบนักศึกษารหัส $studentCode ใช่หรือไม่?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('ยกเลิก'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('ลบ'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    var url = Uri.parse('http://192.168.0.70/lab7/api/student_delete.php');
    var response = await http.post(url, body: {'student_code': studentCode});

    if (response.statusCode == 200) {
      var result = jsonDecode(response.body);
      if (result['status'] == 'ok') {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ ลบข้อมูลเรียบร้อยแล้ว!')),
        );
        _refreshData();
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('❌ ลบข้อมูลไม่สำเร็จ')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 🌈 พื้นหลัง Gradient
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE3F2FD), Color(0xFFFFFFFF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // 🔹 AppBar
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                width: double.infinity,
                color: Colors.indigo,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '📚 Student List',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      onPressed: _refreshData,
                      icon: const Icon(Icons.refresh, color: Colors.white),
                    ),
                  ],
                ),
              ),

              // 🔍 ช่องค้นหา
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'ค้นหาชื่อหรือรหัสนักศึกษา...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (value) async {
                    final all = await students;
                    _filterStudents(value, all);
                  },
                ),
              ),

              // 📊 แถบสรุปจำนวนเพศ
              FutureBuilder<List<Student>>(
                future: students,
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const SizedBox();
                  int male = snapshot.data!
                      .where((s) => s.gender.toUpperCase() == 'M')
                      .length;
                  int female = snapshot.data!
                      .where((s) => s.gender.toUpperCase() == 'F')
                      .length;
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _summaryCard(Icons.male, 'ชาย', male, Colors.blue),
                        _summaryCard(Icons.female, 'หญิง', female, Colors.pink),
                      ],
                    ),
                  );
                },
              ),

              // 🔹 รายชื่อนักศึกษา
              Expanded(
                child: FutureBuilder<List<Student>>(
                  future: students,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          'Error: ${snapshot.error}',
                          style: const TextStyle(color: Colors.red),
                        ),
                      );
                    } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Center(child: Text('No students found'));
                    } else {
                      final studentList = _searchQuery.isEmpty
                          ? snapshot.data!
                          : _filtered;

                      return ListView.builder(
                        padding: const EdgeInsets.all(10),
                        itemCount: studentList.length,
                        itemBuilder: (context, index) {
                          final student = studentList[index];
                          return Card(
                            elevation: 5,
                            shadowColor: Colors.indigo.withOpacity(0.2),
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ListTile(
                              leading: CircleAvatar(
                                radius: 26,
                                backgroundColor: Colors.indigo.shade100,
                                child: const Icon(
                                  Icons.person,
                                  color: Colors.indigo,
                                ),
                              ),
                              title: Text(
                                student.studentName,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                'รหัส: ${student.studentCode}  |  เพศ: ${student.gender}',
                                style: const TextStyle(fontSize: 14),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(
                                      Icons.edit,
                                      color: Colors.blueAccent,
                                    ),
                                    onPressed: () async {
                                      bool? updated = await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              EditStudentScreen(
                                                studentCode:
                                                    student.studentCode,
                                                studentName:
                                                    student.studentName,
                                                gender: student.gender,
                                              ),
                                        ),
                                      );
                                      if (updated == true) _refreshData();
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.redAccent,
                                    ),
                                    onPressed: () =>
                                        _deleteStudent(student.studentCode),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),

      // ➕ ปุ่มเพิ่มข้อมูล
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.indigo,
        icon: const Icon(Icons.add),
        label: const Text('Add Student'),
        onPressed: () async {
          bool? added = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddStudentScreen()),
          );
          if (added == true) _refreshData();
        },
      ),
    );
  }

  // 🔹 Widget ย่อย: การ์ดสรุปเพศ
  Widget _summaryCard(IconData icon, String label, int count, Color color) {
    return Container(
      width: 140,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.2),
            offset: const Offset(0, 2),
            blurRadius: 6,
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            '$count คน',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
