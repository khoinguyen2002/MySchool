import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class TeacherCheckAttended extends StatefulWidget {
  const TeacherCheckAttended({super.key});

  @override
  State<TeacherCheckAttended> createState() => _TeacherCheckAttendedState();
}

class _TeacherCheckAttendedState extends State<TeacherCheckAttended> {
  List<Map<String, dynamic>> schedules = [];
  bool isLoading = true;
  String teacherPhone = "";

  @override
  void initState() {
    super.initState();
    _loadTeacher();
  }

  Future<void> _loadTeacher() async {
    final prefs = await SharedPreferences.getInstance();
    teacherPhone = prefs.getString("phone") ?? "";
    if (teacherPhone.isNotEmpty) {
      _fetchSchedules();
    } else {
      setState(() => isLoading = false);
    }
  }

  Future<void> _fetchSchedules() async {
    setState(() => isLoading = true);

    try {
      final res = await http.get(
        Uri.parse("http://10.0.2.2:9999/schedule/all"),
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as List;
        setState(() {
          // Chỉ hiển thị lịch do chính giáo viên này tạo (tùy chọn lọc)
          schedules = data
              .where((item) => item['teacherPhone'] == teacherPhone)
              .cast<Map<String, dynamic>>()
              .toList();
        });
      } else {
        _showSnackBar("Lỗi tải danh sách: ${res.statusCode}");
      }
    } catch (e) {
      _showSnackBar("Không kết nối được server: $e");
    }

    setState(() => isLoading = false);
  }

  Future<void> _updateAttendance(String scheduleId, String newStatus) async {
    try {
      final res = await http.put(
        Uri.parse("http://10.0.2.2:9999/schedule/$scheduleId/attendance"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "status": newStatus,
          "teacherPhone": teacherPhone,  // ← Thêm dòng này
        }),
      );

      print("Response: ${res.statusCode} - ${res.body}");

      if (res.statusCode == 200) {
        setState(() {
          final index = schedules.indexWhere((s) => s['_id'].toString() == scheduleId);
          if (index != -1) {
            schedules[index]['status'] = newStatus;
          }
        });
        _showSnackBar("Điểm danh thành công");
      } else {
        _showSnackBar("Cập nhật thất bại: ${res.body}");
      }
    } catch (e) {
      _showSnackBar("Lỗi khi cập nhật: $e");
    }
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Điểm danh học sinh"),
        backgroundColor: Colors.orange.shade900,
      ),
      body: RefreshIndicator(
        onRefresh: _fetchSchedules,
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : schedules.isEmpty
            ? const Center(child: Text("Chưa có lịch học nào để điểm danh"))
            : ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: schedules.length,
          itemBuilder: (context, index) {
            final item = schedules[index];
            final currentStatus = item['status'] ?? 'absent';
            final isPresent = currentStatus == 'present';

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Thông tin lịch
                    Row(
                      children: [
                        Icon(Icons.book, color: Colors.orange.shade800),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            item['subject'] ?? 'Không có môn',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text("Học sinh: ${item['studentPhone'] ?? '—'}"),
                    Text("Phòng: ${item['room'] ?? '—'}"),
                    Text("Giờ: ${item['time'] ?? '—'}"),
                    Text("Ngày: ${item['date'] ?? '—'}"),
                    const SizedBox(height: 16),

                    // Phần điểm danh
                    const Text(
                      "Trạng thái điểm danh:",
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceEvenly,
                      children: [
                        // Nút Present
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              if (currentStatus != 'present') {
                                _updateAttendance(
                                    item['_id'], 'present');
                              }
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 12),
                              decoration: BoxDecoration(
                                color: isPresent
                                    ? Colors.green.shade100
                                    : Colors.grey.shade100,
                                borderRadius:
                                BorderRadius.circular(12),
                                border: Border.all(
                                  color: isPresent
                                      ? Colors.green
                                      : Colors.grey,
                                  width: 2,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.check_circle,
                                    color: isPresent
                                        ? Colors.green
                                        : Colors.grey,
                                    size: 36,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "Có mặt",
                                    style: TextStyle(
                                      color: isPresent
                                          ? Colors.green
                                          : Colors.grey[800],
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),

                        // Nút Absent
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              if (currentStatus != 'absent') {
                                _updateAttendance(
                                    item['_id'], 'absent');
                              }
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 12),
                              decoration: BoxDecoration(
                                color: !isPresent
                                    ? Colors.red.shade100
                                    : Colors.grey.shade100,
                                borderRadius:
                                BorderRadius.circular(12),
                                border: Border.all(
                                  color: !isPresent
                                      ? Colors.red
                                      : Colors.grey,
                                  width: 2,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.cancel,
                                    color: !isPresent
                                        ? Colors.red
                                        : Colors.grey,
                                    size: 36,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "Vắng",
                                    style: TextStyle(
                                      color: !isPresent
                                          ? Colors.red
                                          : Colors.grey[800],
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}