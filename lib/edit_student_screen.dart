import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class EditStudentScreen extends StatefulWidget {
  final String studentCode;
  final String studentName;
  final String gender;

  const EditStudentScreen({
    super.key,
    required this.studentCode,
    required this.studentName,
    required this.gender,
  });

  @override
  State<EditStudentScreen> createState() => _EditStudentScreenState();
}

class _EditStudentScreenState extends State<EditStudentScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late String _gender;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.studentName);
    _gender = widget.gender;
  }

  Future<void> _updateStudent() async {
    if (!_formKey.currentState!.validate()) {
      _showAlert('กรุณากรอกข้อมูลให้ครบก่อนบันทึก');
      return;
    }

    setState(() => _isLoading = true);

    try {
      var url = Uri.parse('http://192.168.0.70/lab7/api/student_edit.php');
      var response = await http.post(url, body: {
        'student_code': widget.studentCode,
        'student_name': _nameController.text,
        'gender': _gender,
      });

      setState(() => _isLoading = false);

      if (response.statusCode == 200) {
        var result = jsonDecode(response.body);
        if (result['status'] == 'ok') {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('✅ แก้ไขข้อมูลสำเร็จ!')),
          );
          Navigator.pop(context, true);
        } else {
          _showAlert('❌ แก้ไขข้อมูลไม่สำเร็จ');
        }
      } else {
        _showAlert('⚠️ การเชื่อมต่อกับเซิร์ฟเวอร์ผิดพลาด');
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
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('แก้ไขข้อมูลนักศึกษา')),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  Text('รหัส: ${widget.studentCode}',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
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
                    onPressed: _updateStudent,
                    label: const Text('บันทึกการแก้ไข'),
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
