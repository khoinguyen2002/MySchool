import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
//1
class TeacherGradesPage extends StatefulWidget {
  const TeacherGradesPage({super.key});

  @override
  State<TeacherGradesPage> createState() => _TeacherGradesPageState();
}

class _TeacherGradesPageState extends State<TeacherGradesPage> {
  List<dynamic> grades = [];
  bool isLoading = true;
  bool isSubmitting = false;
  String teacherPhone = "";

  // Key riêng cho form THÊM điểm
  final _addFormKey = GlobalKey<FormState>();

  // Key riêng cho form SỬA điểm (trong dialog)
  final _editFormKey = GlobalKey<FormState>();

  final TextEditingController _studentPhoneController = TextEditingController();
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _scoreController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadTeacher();
  }

  Future<void> _loadTeacher() async {
    final prefs = await SharedPreferences.getInstance();
    teacherPhone = prefs.getString("phone") ?? "";
    if (teacherPhone.isNotEmpty) {
      _fetchGrades();
    } else {
      setState(() => isLoading = false);
      _showSnackBar("Vui lòng đăng nhập lại để lấy thông tin giáo viên", backgroundColor: Colors.red);
    }
  }

  Future<void> _fetchGrades() async {
    setState(() => isLoading = true);
    try {
      final res = await http.get(Uri.parse("http://10.0.2.2:9999/grades"));
      if (res.statusCode == 200) {
        setState(() {
          grades = json.decode(res.body);
          isLoading = false;
        });
      } else {
        _showSnackBar("Lỗi tải danh sách điểm: ${res.statusCode} - ${res.body}", backgroundColor: Colors.red);
      }
    } catch (e) {
      _showSnackBar("Không kết nối được server: $e", backgroundColor: Colors.red);
    }
  }

  Future<void> _addGrade() async {
    if (!_addFormKey.currentState!.validate()) return;

    setState(() => isSubmitting = true);

    try {
      final res = await http.post(
        Uri.parse("http://10.0.2.2:9999/grades"),
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "studentPhone": _studentPhoneController.text.trim(),
          "subject": _subjectController.text.trim(),
          "score": double.parse(_scoreController.text.trim()),
          "teacherPhone": teacherPhone, // Đã thêm để backend nhận được
        }),
      );

      if (res.statusCode == 201) {
        _showSnackBar("Thêm điểm thành công!");
        _clearForm();
        _fetchGrades();
      } else {
        final error = json.decode(res.body);
        _showSnackBar("Thêm thất bại: ${error['message'] ?? 'Lỗi server'}", backgroundColor: Colors.red);
      }
    } catch (e) {
      _showSnackBar("Lỗi khi thêm điểm: $e", backgroundColor: Colors.red);
    } finally {
      setState(() => isSubmitting = false);
    }
  }

  Future<void> _updateGrade(String id) async {
    if (!_editFormKey.currentState!.validate()) return;

    setState(() => isSubmitting = true);

    try {
      final res = await http.put(
        Uri.parse("http://10.0.2.2:9999/grades/$id"),
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "subject": _subjectController.text.trim(),
          "score": double.parse(_scoreController.text.trim()),
          "teacherPhone": teacherPhone, // Đã thêm để backend nhận được
        }),
      );

      if (res.statusCode == 200) {
        _showSnackBar("Cập nhật điểm thành công!");
        _clearForm();
        _fetchGrades();
      } else {
        final error = json.decode(res.body);
        _showSnackBar("Cập nhật thất bại: ${error['message'] ?? 'Lỗi server'}", backgroundColor: Colors.red);
      }
    } catch (e) {
      _showSnackBar("Lỗi khi cập nhật: $e", backgroundColor: Colors.red);
    } finally {
      setState(() => isSubmitting = false);
    }
  }

  Future<void> _deleteGrade(String id) async {
    print("Bắt đầu xóa điểm với ID: $id"); // Debug

    try {
      final uri = Uri.parse("http://10.0.2.2:9999/grades/$id");
      print("Gửi DELETE tới: $uri"); // Debug URL

      final res = await http.delete(uri);

      print("DELETE Response - Status: ${res.statusCode}");
      print("DELETE Response - Body: ${res.body}");

      if (res.statusCode == 200) {
        _showSnackBar("Xóa điểm thành công!", backgroundColor: Colors.green);
        _fetchGrades();
      } else {
        String errorMsg = "Xóa thất bại";
        try {
          final error = json.decode(res.body);
          errorMsg += ": ${error['message'] ?? 'Không có thông tin lỗi'}";
        } catch (_) {
          errorMsg += " (Status: ${res.statusCode})";
        }
        _showSnackBar(errorMsg, backgroundColor: Colors.red);
      }
    } catch (e) {
      print("DELETE Exception: $e");
      _showSnackBar("Lỗi kết nối khi xóa: $e", backgroundColor: Colors.red);
    }
  }

  void _clearForm() {
    _studentPhoneController.clear();
    _subjectController.clear();
    _scoreController.clear();
  }

  void _showSnackBar(String message, {Color? backgroundColor}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor ?? Colors.black87,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showEditDialog(dynamic grade) {
    _studentPhoneController.text = grade['studentPhone'] ?? '';
    _subjectController.text = grade['subject'] ?? '';
    _scoreController.text = grade['score']?.toString() ?? '';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Sửa điểm"),
        content: Form(
          key: _editFormKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _studentPhoneController,
                decoration: const InputDecoration(labelText: "SĐT học sinh"),
                enabled: false,
              ),
              TextFormField(
                controller: _subjectController,
                decoration: const InputDecoration(labelText: "Môn học"),
                validator: (v) => v!.trim().isEmpty ? "Nhập tên môn học" : null,
              ),
              TextFormField(
                controller: _scoreController,
                decoration: const InputDecoration(labelText: "Điểm (0-10)"),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (v) {
                  if (v!.trim().isEmpty) return "Nhập điểm";
                  final score = double.tryParse(v.trim());
                  if (score == null || score < 0 || score > 10) {
                    return "Điểm phải từ 0 đến 10";
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Hủy"),
          ),
          TextButton(
            onPressed: () {
              if (_editFormKey.currentState!.validate()) {
                _updateGrade(grade['_id']);
                Navigator.pop(context);
              }
            },
            child: const Text("Cập nhật", style: TextStyle(color: Colors.green)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Quản lý điểm"),
        backgroundColor: Colors.green,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          // Form thêm điểm
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _addFormKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _studentPhoneController,
                    decoration: InputDecoration(
                      labelText: "Số điện thoại học sinh",
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.phone),
                    ),
                    keyboardType: TextInputType.phone,
                    validator: (v) => v!.trim().isEmpty ? "Nhập số điện thoại" : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _subjectController,
                    decoration: InputDecoration(
                      labelText: "Môn học",
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.book),
                    ),
                    validator: (v) => v!.trim().isEmpty ? "Nhập tên môn học" : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _scoreController,
                    decoration: InputDecoration(
                      labelText: "Điểm (0-10)",
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.score),
                    ),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: (v) {
                      if (v!.trim().isEmpty) return "Nhập điểm";
                      final score = double.tryParse(v.trim());
                      if (score == null || score < 0 || score > 10) {
                        return "Điểm phải từ 0 đến 10";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    icon: isSubmitting
                        ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                        : const Icon(Icons.add),
                    label: Text(isSubmitting ? "Đang thêm..." : "Thêm điểm"),
                    onPressed: isSubmitting ? null : _addGrade,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      backgroundColor: Colors.green,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const Divider(height: 1),

          // Danh sách điểm
          Expanded(
            child: RefreshIndicator(
              onRefresh: _fetchGrades,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: grades.length,
                itemBuilder: (context, index) {
                  final g = grades[index];
                  return Card(
                    elevation: 2,
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.green.shade100,
                        child: const Icon(Icons.school, color: Colors.green),
                      ),
                      title: Text(
                        g['subject'] ?? 'Không có môn',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        "Học sinh: ${g['studentPhone'] ?? '—'}\n"
                            "Điểm: ${g['score'] ?? '—'}",
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () => _showEditDialog(g),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text("Xác nhận xóa"),
                                  content: Text("Bạn có chắc muốn xóa điểm môn ${g['subject']} của học sinh ${g['studentPhone']}?"),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: const Text("Hủy"),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        _deleteGrade(g['_id']);
                                        Navigator.pop(context);
                                      },
                                      child: const Text("Xóa", style: TextStyle(color: Colors.red)),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _studentPhoneController.dispose();
    _subjectController.dispose();
    _scoreController.dispose();
    super.dispose();
  }
}