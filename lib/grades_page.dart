import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class GradesPage extends StatefulWidget {
  final String phone;

  const GradesPage({super.key, required this.phone});

  @override
  State<GradesPage> createState() => _GradesPageState();
}

class _GradesPageState extends State<GradesPage> {

  List grades = [];
  bool isLoading = true;
  double average = 0;

  Future fetchGrades() async {

    try {

      final response = await http.get(
          Uri.parse("http://10.0.2.2:9999/grades/${widget.phone}")
      );

      if(response.statusCode == 200){

        List data = json.decode(response.body);

        double total = 0;

        for(var g in data){
          total += g["score"];
        }

        setState(() {

          grades = data;

          if(grades.isNotEmpty){
            average = total / grades.length;
          }

          isLoading = false;

        });

      }

    } catch(e){
      print(e);
      setState(() {
        isLoading = false;
      });
    }

  }

  Color getColor(score){

    double s = score.toDouble();

    if(s >= 8) return Colors.green;
    if(s >= 5) return Colors.orange;
    return Colors.red;

  }

  String getRank(){

    if(average >= 8) return "GIỎI";
    if(average >= 6.5) return "KHÁ";
    if(average >= 5) return "TRUNG BÌNH";
    return "YẾU";

  }

  @override
  void initState() {
    super.initState();
    fetchGrades();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Điểm học kỳ"),
        backgroundColor: Colors.orange.shade900,
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())

          : SingleChildScrollView(

        child: Column(

          children: [

            // HEADER

            Container(

              width: double.infinity,

              padding: const EdgeInsets.all(20),

              decoration: BoxDecoration(
                color: Colors.orange.shade900,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(25),
                  bottomRight: Radius.circular(25),
                ),
              ),

              child: Column(

                children: [

                  const Icon(Icons.school,
                      color: Colors.white,
                      size: 40),

                  const SizedBox(height: 10),

                  Text(
                    "Học sinh: ${widget.phone}",
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    "Trung bình: ${average.toStringAsFixed(2)}",
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold
                    ),
                  ),

                  const SizedBox(height: 10),

                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 6
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      getRank(),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange.shade900,
                      ),
                    ),
                  ),

                ],
              ),
            ),

            const SizedBox(height: 20),

            // TABLE

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),

              child: Column(

                crossAxisAlignment: CrossAxisAlignment.start,

                children: [

                  const Text(
                    "Bảng điểm",
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold
                    ),
                  ),

                  const SizedBox(height: 10),

                  Container(

                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(10),
                    ),

                    child: Column(

                      children: [

                        Container(

                          padding: const EdgeInsets.all(12),

                          color: Colors.grey.shade200,

                          child: const Row(

                            children: [

                              Expanded(
                                child: Text(
                                  "Môn học",
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold
                                  ),
                                ),
                              ),

                              Text(
                                "Điểm",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold
                                ),
                              ),

                            ],

                          ),

                        ),

                        ...grades.map((g){

                          return Container(

                            padding: const EdgeInsets.all(12),

                            decoration: BoxDecoration(
                              border: Border(
                                top: BorderSide(
                                    color: Colors.grey.shade200
                                ),
                              ),
                            ),

                            child: Row(

                              children: [

                                Expanded(
                                  child: Text(
                                    g["subject"],
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                ),

                                Text(
                                  g["score"].toString(),
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: getColor(g["score"])
                                  ),
                                ),

                              ],

                            ),

                          );

                        }).toList()

                      ],

                    ),

                  ),

                ],

              ),

            ),

            const SizedBox(height: 30),

            // CHART

            Padding(

              padding: const EdgeInsets.symmetric(horizontal: 16),

              child: Column(

                crossAxisAlignment: CrossAxisAlignment.start,

                children: [

                  const Text(
                    "Biểu đồ điểm",
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold
                    ),
                  ),

                  const SizedBox(height: 10),

                ...grades.map((g){

      String subject = g["subject"]?.toString() ?? "N/A";
      double score = (g["score"] ?? 0).toDouble();

      return Container(
      padding: const EdgeInsets.all(12),
      child: Row(
      children: [
      Expanded(child: Text(subject)),
      Text(
      score.toString(),
      style: TextStyle(
      fontWeight: FontWeight.bold,
      color: getColor(score),
      ),
      )
      ],
      ),
      );

      }).toList(),

                ],

              ),

            ),

            const SizedBox(height: 40),

          ]

        ),

      ),

    );

  }
}