import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AddStudentScreen extends StatefulWidget {
  const AddStudentScreen({super.key});

  @override
  State<AddStudentScreen> createState() => _AddStudentScreenState();
}

class _AddStudentScreenState extends State<AddStudentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  final _nameController = TextEditingController();
  String _gender = 'M';
  bool _isLoading = false;

  Future<void> _addStudent() async {
    if (!_formKey.currentState!.validate()) {
      _showAlert('กรุณากรอกข้อมูลให้ครบถ้วน');
      return;
    }

    setState(() => _isLoading = true);

    try {
      var url = Uri.parse('http://192.168.0.70/lab7/api/student_add.php');

      print("POST -> $url");
      print(
        "BODY -> ${{'student_code': _codeController.text, 'student_name': _nameController.text, 'gender': _gender}}",
      );

      var response = await http.post(
        url,
        body: {
          'student_code': _codeController.text,
          'student_name': _nameController.text,
          'gender': _gender,
        },
      );

      print("RESPONSE CODE: ${response.statusCode}");
      print("RESPONSE BODY: ${response.body}");

      setState(() => _isLoading = false);

      if (response.statusCode == 200) {
        try {
          var result = jsonDecode(response.body);

          if (result['status'] == 'ok') {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('เพิ่มข้อมูลสำเร็จ!')));
            Navigator.pop(context, true);
          } else {
            _showAlert(
              'เพิ่มข้อมูลไม่สำเร็จ: ${result['message'] ?? 'unknown'}',
            );
          }
        } catch (e) {
          _showAlert('เซิร์ฟเวอร์ตอบกลับไม่ใช่ JSON:\n${response.body}');
        }
      } else {
        _showAlert(
          'การเชื่อมต่อกับเซิร์ฟเวอร์ผิดพลาด (${response.statusCode})',
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showAlert('เกิดข้อผิดพลาด: $e');
    }
  }

  void _showAlert(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('แจ้งเตือน'),
        content: Text(message),
        actions: [
          TextButton(
            child: const Text('ตกลง'),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('เพิ่มนักศึกษา')),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _codeController,
                    decoration: const InputDecoration(
                      labelText: 'รหัสนักศึกษา',
                      prefixIcon: Icon(Icons.numbers),
                    ),
                    validator: (value) =>
                        value!.isEmpty ? 'กรุณากรอกรหัสนักศึกษา' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'ชื่อนักศึกษา',
                      prefixIcon: Icon(Icons.person),
                    ),
                    validator: (value) =>
                        value!.isEmpty ? 'กรุณากรอกชื่อนักศึกษา' : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _gender,
                    items: const [
                      DropdownMenuItem(value: 'M', child: Text('ชาย')),
                      DropdownMenuItem(value: 'F', child: Text('หญิง')),
                    ],
                    onChanged: (val) => setState(() => _gender = val!),
                    decoration: const InputDecoration(
                      labelText: 'เพศ',
                      prefixIcon: Icon(Icons.wc),
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.save),
                    onPressed: _addStudent,
                    label: const Text('บันทึกข้อมูล'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48),
                      backgroundColor: Colors.indigo,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.3),
              child: const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }
}
