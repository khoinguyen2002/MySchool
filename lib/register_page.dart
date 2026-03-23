import 'package:flutter/material.dart';
import 'login_page.dart';

class RegisterPage extends StatelessWidget {

  const RegisterPage({super.key});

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

        child: Column(

          children: [

            const SizedBox(height: 80),

            const Padding(

              padding: EdgeInsets.all(20),

              child: Column(

                crossAxisAlignment:
                CrossAxisAlignment.start,

                children: [

                  Text(
                    "Register",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 40,
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),

                  SizedBox(height: 10),

                  Text(
                    "Create Account",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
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

                  borderRadius:
                  BorderRadius.only(

                    topLeft:
                    Radius.circular(70),

                    topRight:
                    Radius.circular(70),

                  ),
                ),

                child: Padding(

                  padding:
                  const EdgeInsets.all(30),

                  child: Column(

                    children: [

                      const SizedBox(height: 40),

                      TextField(

                        decoration:
                        InputDecoration(

                          hintText:
                          "Full Name",

                          border:
                          OutlineInputBorder(

                            borderRadius:
                            BorderRadius
                                .circular(10),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      TextField(

                        decoration:
                        InputDecoration(

                          hintText: "Email",

                          border:
                          OutlineInputBorder(

                            borderRadius:
                            BorderRadius
                                .circular(10),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      TextField(

                        obscureText: true,

                        decoration:
                        InputDecoration(

                          hintText:
                          "Password",

                          border:
                          OutlineInputBorder(

                            borderRadius:
                            BorderRadius
                                .circular(10),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      TextField(

                        obscureText: true,

                        decoration:
                        InputDecoration(

                          hintText:
                          "Confirm Password",

                          border:
                          OutlineInputBorder(

                            borderRadius:
                            BorderRadius
                                .circular(10),
                          ),
                        ),
                      ),

                      const SizedBox(height: 30),

                      SizedBox(

                        width: double.infinity,

                        height: 50,

                        child: MaterialButton(

                          onPressed: () {

                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context)
                                => const LoginPage(),
                              ),
                            );

                          },

                          color: Colors.orange[900],

                          shape:
                          RoundedRectangleBorder(

                            borderRadius:
                            BorderRadius
                                .circular(50),
                          ),

                          child: const Text(

                            "Register",

                            style: TextStyle(

                              color:
                              Colors.white,

                              fontWeight:
                              FontWeight.bold,

                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      GestureDetector(

                        onTap: () {

                          Navigator.pop(
                              context);

                        },

                        child: const Text(

                          "Back to Login",

                          style: TextStyle(

                            color:
                            Colors.orange,

                            fontWeight:
                            FontWeight.bold,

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
      ),
    );
  }
}