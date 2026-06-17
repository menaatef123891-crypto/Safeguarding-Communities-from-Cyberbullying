import 'package:flutter/material.dart';
import 'login_student.dart';
import 'login_for_admin.dart';
import 'custom_header.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String selectedAccount = "student";
  bool isPressed = false;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xffF4F7F6),
        body: SingleChildScrollView(
          child: Column(
            children: [

              const CustomHeader(
                title: "بيئة تعليمية آمنة 📖🔒",
                showBackButton: false,
              ),

              const SizedBox(height: 25),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25),
                child: Column(
                  children: [

                    const Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        "مرحباً بك 👋 اختر نوع الحساب:",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    Row(
                      children: [

                        // ADMIN
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              setState(() => selectedAccount = "admin");
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              height: 90,
                              decoration: BoxDecoration(
                                color: selectedAccount == "admin"
                                    ? const Color(0xffe8f5e9)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(15),
                                border: selectedAccount == "admin"
                                    ? Border.all(color: Colors.green, width: 2)
                                    : null,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.08),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  )
                                ],
                              ),
                              child: const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.admin_panel_settings,
                                      color: Colors.green),
                                  SizedBox(height: 5),
                                  Text("المسؤول"),
                                ],
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 15),

                        // STUDENT
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              setState(() => selectedAccount = "student");
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              height: 90,
                              decoration: BoxDecoration(
                                color: selectedAccount == "student"
                                    ? const Color(0xffe8f5e9)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(15),
                                border: selectedAccount == "student"
                                    ? Border.all(color: Colors.green, width: 2)
                                    : null,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.08),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  )
                                ],
                              ),
                              child: const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.school, color: Colors.green),
                                  SizedBox(height: 5),
                                  Text("الطالب"),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 25),

                    // 🔥 FULL WIDTH WARNING BOX (FIXED)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xffE8F5E9),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xffA5D6A7),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          )
                        ],
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "رسائل توعوية",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: Color(0xff2E7D32),
                            ),
                          ),
                          SizedBox(height: 10),
                          Text("✅ الاحترام أساس التواصل بين الجميع."),
                          SizedBox(height: 6),
                          Text("⚠️ تجنب إرسال أي كلمات قد تسبب أذى لغيرك."),
                          SizedBox(height: 6),
                          Text("🔒 معًا نصنع بيئة تعليمية آمنة خالية من التنمر."),
                        ],
                      ),
                    ),

                    const SizedBox(height: 30),

                    // LOGIN BUTTON
                    GestureDetector(
                      onTapDown: (_) => setState(() => isPressed = true),
                      onTapUp: (_) => setState(() => isPressed = false),
                      onTapCancel: () => setState(() => isPressed = false),
                      onTap: () {
                        if (selectedAccount == "student") {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const StudentLoginPage(),
                            ),
                          );
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const AdminLoginPage(),
                            ),
                          );
                        }
                      },
                      child: AnimatedScale(
                        duration: const Duration(milliseconds: 120),
                        scale: isPressed ? 0.96 : 1,
                        child: Container(
                          width: double.infinity,
                          height: 50,
                          decoration: BoxDecoration(
                            color: Color.fromARGB(255, 104, 162, 106),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.15),
                                blurRadius: 10,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: const Center(
                            child: Text(
                              "تسجيل الدخول",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      "بياناتك ستبقى آمنة ولن يتم مشاركتها مع أي جهة خارجية.",
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}