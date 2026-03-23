import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ApplicationsPage extends StatefulWidget {
  final String phone;

  const ApplicationsPage({super.key, required this.phone});

  @override
  State<ApplicationsPage> createState() => _ApplicationsPageState();
}

class _ApplicationsPageState extends State<ApplicationsPage> {

  List apps = [];
  bool isLoading = true;

  Future loadData() async {
    final res = await http.get(
        Uri.parse("http://10.0.2.2:9999/applications/${widget.phone}")
    );

    setState(() {
      apps = jsonDecode(res.body);
      isLoading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Color getColor(String status){
    if(status == "approved") return Colors.green;
    if(status == "rejected") return Colors.red;
    return Colors.orange;
  }

  void showAddDialog(){
    TextEditingController title = TextEditingController();
    TextEditingController content = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Gửi đơn"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: title, decoration: const InputDecoration(hintText: "Tiêu đề")),
            TextField(controller: content, decoration: const InputDecoration(hintText: "Nội dung")),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await http.post(
                Uri.parse("http://10.0.2.2:9999/applications"),
                headers: {"Content-Type": "application/json"},
                body: jsonEncode({
                  "phone": widget.phone,
                  "title": title.text,
                  "content": content.text
                }),
              );
              Navigator.pop(context);
              loadData();
            },
            child: const Text("Gửi"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text("Đơn từ"),
        backgroundColor: Colors.orange.shade900,
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.orange,
        onPressed: showAddDialog,
        child: const Icon(Icons.add),
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
        itemCount: apps.length,
        itemBuilder: (context,index){

          final a = apps[index];

          return Card(
            margin: const EdgeInsets.all(10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            child: ListTile(
              leading: const Icon(Icons.description, color: Colors.orange),
              title: Text(a["title"]),
              subtitle: Text(a["content"]),
              trailing: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: getColor(a["status"]).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  a["status"],
                  style: TextStyle(
                    color: getColor(a["status"]),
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