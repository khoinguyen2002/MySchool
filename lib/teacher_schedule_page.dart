import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class TeacherSchedulePage extends StatefulWidget {
  const TeacherSchedulePage({super.key});

  @override
  State<TeacherSchedulePage> createState() => _TeacherSchedulePageState();
}

class _TeacherSchedulePageState extends State<TeacherSchedulePage> {
  List<Map<String, dynamic>> schedules = [];
  bool isLoading = true;
  bool isSubmitting = false;

  final _formKey = GlobalKey<FormState>();
  final _studentPhoneController = TextEditingController();
  final _subjectController = TextEditingController();
  final _roomController = TextEditingController();
  final _timeController = TextEditingController();

  DateTime selectedDate = DateTime.now();
  String teacherPhone = "";

  @override
  void initState() {
    super.initState();
    loadTeacher();
  }

  Future<void> loadTeacher() async {
    final prefs = await SharedPreferences.getInstance();
    teacherPhone = prefs.getString("phone") ?? "";
    if (teacherPhone.isNotEmpty) {
      fetchSchedules();
    } else {
      setState(() => isLoading = false);
    }
  }

  Future<void> fetchSchedules() async {
    setState(() => isLoading = true);
    try {
      final res = await http.get(
        Uri.parse("http://10.0.2.2:9999/schedule/all"),
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        setState(() {
          schedules = List<Map<String, dynamic>>.from(data);
        });
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Lỗi tải danh sách: ${res.statusCode}")),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Không kết nối được server: $e")),
      );
    }
    setState(() => isLoading = false);
  }

  Future<void> addSchedule() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isSubmitting = true);

    try {
      final res = await http.post(
        Uri.parse("http://10.0.2.2:9999/schedule"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "teacherPhone": teacherPhone,
          "studentPhone": _studentPhoneController.text.trim(),
          "subject": _subjectController.text.trim(),
          "room": _roomController.text.trim(),
          "time": _timeController.text.trim(),
          "date": "${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}",
        }),
      );

      if (!mounted) return;

      if (res.statusCode == 200 || res.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Tạo lịch thành công!")),
        );
        _studentPhoneController.clear();
        _subjectController.clear();
        _roomController.clear();
        _timeController.clear();
        await fetchSchedules();
      } else {
        final errorData = jsonDecode(res.body);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorData['message'] ?? "Lỗi tạo lịch"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Lỗi kết nối: $e")),
      );
    }

    setState(() => isSubmitting = false);
  }

  Future<void> updateAttendance(String id, String status) async {
    try {
      final res = await http.put(
        Uri.parse("http://10.0.2.2:9999/schedule/$id/attendance"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"status": status}),
      );

      if (res.statusCode == 200) {
        await fetchSchedules();
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Cập nhật điểm danh thất bại")),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Lỗi: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Quản lý lịch học"),
        backgroundColor: Colors.orange.shade900,
      ),
      body: Column(
        children: [
          // Form tạo lịch
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _studentPhoneController,
                    decoration: const InputDecoration(
                      labelText: "Số điện thoại học sinh",
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.phone,
                    validator: (v) => v!.trim().isEmpty ? "Nhập số điện thoại" : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _subjectController,
                    decoration: const InputDecoration(
                      labelText: "Môn học",
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => v!.trim().isEmpty ? "Nhập môn học" : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _roomController,
                    decoration: const InputDecoration(
                      labelText: "Phòng học",
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => v!.trim().isEmpty ? "Nhập phòng" : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _timeController,
                    decoration: const InputDecoration(
                      labelText: "Thời gian (VD: 19:00 - 21:00)",
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => v!.trim().isEmpty ? "Nhập thời gian" : null,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Ngày: ${selectedDate.day}/${selectedDate.month}/${selectedDate.year}",
                        style: const TextStyle(fontSize: 16),
                      ),
                      TextButton.icon(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: selectedDate,
                            firstDate: DateTime(2023),
                            lastDate: DateTime(2035),
                          );
                          if (picked != null && picked != selectedDate) {
                            setState(() => selectedDate = picked);
                          }
                        },
                        icon: const Icon(Icons.calendar_today),
                        label: const Text("Chọn ngày"),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: isSubmitting ? null : addSchedule,
                    icon: isSubmitting
                        ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                        : const Icon(Icons.add),
                    label: Text(isSubmitting ? "Đang tạo..." : "Tạo lịch"),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const Divider(height: 1),

          // Danh sách lịch
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : schedules.isEmpty
                ? const Center(child: Text("Chưa có lịch nào"))
                : ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: schedules.length,
              itemBuilder: (context, index) {
                final item = schedules[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  child: ListTile(
                    title: Text(
                      "${item['subject'] ?? 'Không có môn'} - ${item['studentPhone'] ?? 'Không có HS'}",
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      "Phòng: ${item['room'] ?? '-'}\n"
                          "Giờ: ${item['time'] ?? '-'}\n"
                          "Ngày: ${item['date'] ?? '-'}\n"
                          "Trạng thái: ${item['status'] == 'present' ? 'Có mặt' : 'Vắng'}",
                    ),
                    trailing: item['status'] == "absent"
                        ? IconButton(
                      icon: const Icon(Icons.check_circle,
                          color: Colors.green),
                      onPressed: () =>
                          updateAttendance(item['_id'], "present"),
                    )
                        : const Icon(Icons.check_circle,
                        color: Colors.green, size: 32),
                  ),
                );
              },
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
    _roomController.dispose();
    _timeController.dispose();
    super.dispose();
  }
}