import 'dart:convert';
import 'package:http/http.dart' as http;

import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:test_flutter/teacher_homegage.dart';
import 'home_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {

  TextEditingController phoneController = TextEditingController();
  TextEditingController passController = TextEditingController();

  Future loginAPI() async {

    String phone = phoneController.text.trim();
    String pass = passController.text.trim();

    if(phone.isEmpty || pass.isEmpty){
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Vui lòng nhập đầy đủ thông tin"))
      );
      return;
    }

    try{

      final response = await http.post(
        Uri.parse("http://10.0.2.2:9999/login"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "phone": phone,
          "password": pass
        }),
      );

      if(response.statusCode == 200){

        final data = jsonDecode(response.body);
        String role = data["user"]?["role"] ?? "student";

        // 💾 Lưu local
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString("phone", phone);
        await prefs.setString("role", role);

        // 🚦 Điều hướng
        if (role == "teacher") {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => TeacherHomePage(phone: phone),
            ),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => HomePage(
                phone: phone,
                password: pass, // ✅ FIX Ở ĐÂY
              ),
            ),
          );
        }

      }else{

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Sai tài khoản hoặc mật khẩu"),
          ),
        );

      }

    }catch(e){
      print("Login error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Lỗi kết nối server: $e")),
      );
    }

  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      body: Container(

        width: double.infinity,

        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            colors: [
              Colors.orange.shade900,
              Colors.orange.shade800,
              Colors.orange.shade400,
            ],
          ),
        ),

        child: Stack(

          children: [

            Column(

              crossAxisAlignment: CrossAxisAlignment.start,

              children: [

                const SizedBox(height: 80),

                Padding(

                  padding: const EdgeInsets.all(20),

                  child: Column(

                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [

                      FadeInUp(
                        duration: const Duration(milliseconds: 1000),
                        child: const Text(
                          "Login",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      FadeInUp(
                        duration: const Duration(milliseconds: 1300),
                        child: const Text(
                          "Welcome Back",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                          ),
                        ),
                      ),

                    ],

                  ),

                ),

                const SizedBox(height: 20),

                Expanded(

                  child: Container(

                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(70),
                        topRight: Radius.circular(70),
                      ),
                    ),

                    child: Padding(

                      padding: const EdgeInsets.all(30),

                      child: Column(

                        children: [

                          const SizedBox(height: 60),

                          FadeInUp(

                            duration: const Duration(milliseconds: 1400),

                            child: Container(

                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color.fromRGBO(225,95,27,.3),
                                    blurRadius: 20,
                                    offset: Offset(0,10),
                                  ),
                                ],
                              ),

                              child: Column(

                                children: [

                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      border: Border(
                                        bottom: BorderSide(
                                          color: Colors.grey.shade200,
                                        ),
                                      ),
                                    ),
                                    child: TextField(
                                      controller: phoneController,
                                      decoration: const InputDecoration(
                                        hintText: "Phone number",
                                        border: InputBorder.none,
                                      ),
                                    ),
                                  ),

                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    child: TextField(
                                      controller: passController,
                                      obscureText: true,
                                      decoration: const InputDecoration(
                                        hintText: "Password",
                                        border: InputBorder.none,
                                      ),
                                    ),
                                  ),

                                ],

                              ),

                            ),

                          ),

                          const SizedBox(height: 40),

                          FadeInUp(

                            duration: const Duration(milliseconds: 1600),

                            child: SizedBox(

                              width: double.infinity,
                              height: 50,

                              child: MaterialButton(

                                color: Colors.orange[900],

                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(50),
                                ),

                                onPressed: loginAPI,

                                child: const Text(
                                  "Login",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                              ),

                            ),

                          ),

                        ],

                      ),

                    ),

                  ),

                ),

              ],

            ),

            Positioned(

              top: 60,
              right: 20,

              child: FadeInDown(

                duration: const Duration(milliseconds: 1200),

                child: const CircleAvatar(
                  radius: 36,
                  backgroundColor: Colors.white,
                  backgroundImage: AssetImage('assets/images/logo.png'),
                ),

              ),

            ),

          ],

        ),

      ),

    );

  }
}