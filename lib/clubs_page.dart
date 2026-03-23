import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ClubsPage extends StatefulWidget {
  final String phone;

  const ClubsPage({super.key, required this.phone});

  @override
  State<ClubsPage> createState() => _ClubsPageState();
}

class _ClubsPageState extends State<ClubsPage> {

  List clubs = [];

  Future loadData() async {
    final res = await http.get(
        Uri.parse("http://10.0.2.2:9999/clubs")
    );

    setState(() {
      clubs = jsonDecode(res.body);
    });
  }

  @override
  void initState() {
    super.initState();
    loadData();
  }

  bool isJoined(club){
    return club["members"].contains(widget.phone);
  }

  Future join(clubId) async {
    await http.post(
      Uri.parse("http://10.0.2.2:9999/join-club"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "clubId": clubId,
        "phone": widget.phone
      }),
    );
    loadData();
  }

  Future leave(clubId) async {
    await http.post(
      Uri.parse("http://10.0.2.2:9999/leave-club"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "clubId": clubId,
        "phone": widget.phone
      }),
    );
    loadData();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text("Câu lạc bộ"),
        backgroundColor: Colors.orange.shade900,
      ),

      body: ListView.builder(
        itemCount: clubs.length,
        itemBuilder: (context,index){

          final c = clubs[index];
          bool joined = isJoined(c);

          return Card(
            margin: const EdgeInsets.all(10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            child: ListTile(
              leading: const Icon(Icons.groups, color: Colors.orange),
              title: Text(c["name"]),
              subtitle: Text(
                  "${c["description"]}\n👥 ${c["members"].length} thành viên"
              ),
              trailing: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: joined ? Colors.red : Colors.green,
                ),
                onPressed: (){
                  joined ? leave(c["_id"]) : join(c["_id"]);
                },
                child: Text(joined ? "Rời" : "Tham gia"),
              ),
            ),
          );

        },
      ),
    );
  }
}