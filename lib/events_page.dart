import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class EventsPage extends StatefulWidget {
  const EventsPage({super.key});

  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {

  List events = [];
  bool isLoading = true;

  Future fetchEvents() async {

    try{

      final response = await http.get(
        Uri.parse("http://10.0.2.2:9999/events"),
      );

      if(response.statusCode == 200){
        setState(() {
          events = json.decode(response.body);
          isLoading = false;
        });
      }

    }catch(e){
      print(e);
      setState(() {
        isLoading = false;
      });
    }

  }

  @override
  void initState() {
    super.initState();
    fetchEvents();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text("Sự kiện"),
        backgroundColor: Colors.orange.shade900,
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())

          : events.isEmpty
          ? const Center(child: Text("Không có sự kiện"))

          : ListView.builder(
        itemCount: events.length,
        itemBuilder: (context,index){

          final e = events[index];

          return Card(
            margin: const EdgeInsets.all(10),
            elevation: 3,
            child: ListTile(

              leading: const Icon(Icons.event, color: Colors.orange),

              title: Text(
                e["title"],
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),

              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("📅 ${e["date"]}"),
                  Text(e["description"]),
                ],
              ),

            ),
          );

        },
      ),
    );
  }
}