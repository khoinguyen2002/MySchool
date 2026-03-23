import 'package:flutter/material.dart';
import 'login_page.dart';
import 'teacher_applications_page.dart';
import 'teacher_grades_page.dart';
import 'teacher_schedule_page.dart';
import 'teacher_checkAttended.dart';
class TeacherHomePage extends StatelessWidget {
  final String phone;

  const TeacherHomePage({super.key, required this.phone});

  Future<void> _logout(BuildContext context) async {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),

      appBar: AppBar(
        title: const Text("Teacher Dashboard"),
        backgroundColor: Colors.deepOrange,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(context),
          ),
        ],
      ),

      body: Column(
        children: [

          // HEADER
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Colors.deepOrange,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 40,
                  child: Icon(Icons.person, size: 40),
                ),
                const SizedBox(height: 10),
                Text(
                  "Giáo viên: $phone",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // MENU
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 20,
                crossAxisSpacing: 20,
                children: [

                  _buildCard(
                    icon: Icons.description,
                    title: "Duyệt đơn",
                    color: Colors.blue,
                    onTap: () => _navigate(context, TeacherApplicationsPage()),
                  ),

                  _buildCard(
                    icon: Icons.school,
                    title: "Quản lý điểm",
                    color: Colors.green,
                    onTap: () => _navigate(context, TeacherGradesPage()),
                  ),

                  _buildCard(
                    icon: Icons.calendar_today,
                    title: "Quản lý lịch",
                    color: Colors.purple,
                    onTap: () => _navigate(context, TeacherSchedulePage()), //teacher
                  ),
                  _buildCard(
                    icon: Icons.school,
                    title: "Điểm Danh",
                    color: Colors.red,
                    onTap: () => _navigate(context, TeacherCheckAttended()),
                  ),

                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 50, color: color),
            const SizedBox(height: 10),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _navigate(BuildContext context, Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }
}