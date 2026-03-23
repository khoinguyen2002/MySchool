import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class TeacherApplicationsPage extends StatefulWidget {
  const TeacherApplicationsPage({super.key});

  @override
  State<TeacherApplicationsPage> createState() => _TeacherApplicationsPageState();
}

class _TeacherApplicationsPageState extends State<TeacherApplicationsPage> {

  List apps = [];
  bool isLoading = true;
  String phone = "";

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  // 📥 lấy phone từ local
  Future loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    phone = prefs.getString("phone") ?? "";
    loadData();
  }

  // 📡 load danh sách đơn
  Future loadData() async {
    try {
      final res = await http.get(
          Uri.parse("http://10.0.2.2:9999/applications")
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);

        setState(() {
          apps = data is List ? data : [];
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      print("Load error: $e");
      setState(() => isLoading = false);
    }
  }

  // ✅ duyệt
  Future approve(String id) async {
    await http.put(
      Uri.parse("http://10.0.2.2:9999/applications/$id/approve"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"phone": phone}),
    );

    loadData();
  }

  // ❌ từ chối
  Future reject(String id) async {
    await http.put(
      Uri.parse("http://10.0.2.2:9999/applications/$id/reject"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"phone": phone}),
    );

    loadData();
  }

  Color getColor(String status){
    if(status == "approved") return Colors.green;
    if(status == "rejected") return Colors.red;
    return Colors.orange;
  }

  String getText(String status){
    if(status == "approved") return "Đã duyệt";
    if(status == "rejected") return "Từ chối";
    return "Chờ duyệt";
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text("Duyệt đơn"),
        backgroundColor: Colors.orange.shade900,
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())

          : apps.isEmpty
          ? const Center(child: Text("Không có đơn nào"))

          : ListView.builder(
        itemCount: apps.length,
        itemBuilder: (context, index){

          final a = apps[index];

          // 🛡️ chống null
          String id = a["_id"]?.toString() ?? "";
          String title = a["title"]?.toString() ?? "Không có tiêu đề";
          String content = a["content"]?.toString() ?? "Không có nội dung";
          String userPhone = a["phone"]?.toString() ?? "Unknown";
          String status = a["status"]?.toString() ?? "pending";

          return Card(
            margin: const EdgeInsets.all(10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),

            child: ListTile(
              leading: const Icon(Icons.description, color: Colors.orange),

              title: Text(title),

              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(content),
                  Text(
                    "User: $userPhone",
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),

              trailing: status == "pending"
                  ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.check, color: Colors.green),
                    onPressed: id.isEmpty ? null : () => approve(id),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.red),
                    onPressed: id.isEmpty ? null : () => reject(id),
                  ),
                ],
              )
                  : Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: getColor(status).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  getText(status),
                  style: TextStyle(
                    color: getColor(status),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}