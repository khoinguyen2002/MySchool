import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key});

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  List<Map<String, dynamic>> schedule = [];
  bool isLoading = true;
  String phone = "";

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  Future<void> loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    phone = prefs.getString("phone") ?? "";
    if (phone.isNotEmpty) {
      fetchSchedule();
    } else {
      setState(() => isLoading = false);
    }
  }

  Future<void> fetchSchedule() async {
    setState(() => isLoading = true);
    try {
      final res = await http.get(
        Uri.parse("http://10.0.2.2:9999/schedule/student/$phone"),
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        setState(() {
          schedule = List<Map<String, dynamic>>.from(data);
        });
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Lỗi tải lịch: ${res.statusCode}")),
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

  Color statusColor(String? status) {
    switch (status) {
      case "present":
        return Colors.green;
      case "absent":
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  String statusText(String? status) {
    switch (status) {
      case "present":
        return "Có mặt";
      case "absent":
        return "Vắng";
      default:
        return "Chưa điểm danh";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Lịch học"),
        backgroundColor: Colors.orange.shade900,
      ),
      body: RefreshIndicator(
        onRefresh: fetchSchedule,
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : schedule.isEmpty
            ? const Center(child: Text("Chưa có lịch học nào"))
            : ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: schedule.length,
          itemBuilder: (context, index) {
            final item = schedule[index];
            return Card(
              elevation: 2,
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: statusColor(item["status"]),
                  child: Icon(
                    item["status"] == "present"
                        ? Icons.check
                        : Icons.close,
                    color: Colors.white,
                  ),
                ),
                title: Text(
                  item["subject"] ?? "Không có môn",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Phòng: ${item["room"] ?? "-"}"),
                    Text("Giờ: ${item["time"] ?? "-"}"),
                    Text("Ngày: ${item["date"] ?? "-"}"),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor(item["status"])
                            .withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        statusText(item["status"]),
                        style: TextStyle(
                          color: statusColor(item["status"]),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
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