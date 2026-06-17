import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'chat_page.dart';
import 'custom_header.dart';
import 'warning_service.dart'; // 1. استيراد ملف خدمة التحذيرات
import 'home_page.dart';
class StudentDashboardPage extends StatefulWidget {
  const StudentDashboardPage({super.key});

  @override
  State<StudentDashboardPage> createState() => _StudentDashboardPageState();
}

class _StudentDashboardPageState extends State<StudentDashboardPage>
    with SingleTickerProviderStateMixin {
  String studentName = "تحميل...";
  String studentId = ""; // متغير لحفظ معرف الطالب
  bool isPressed = false;

  late AnimationController _controller;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    loadStudentData(); // استدعاء جلب البيانات المحسّن

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _fade = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    );

    _slide = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _controller.forward();
  }

  // دالة جلب بيانات الطالب وعرض التحذير فوراً
  Future<void> loadStudentData() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString("name");
    // جلب معرف الطالب (تأكدي أن الاسم مطابق لما تم حفظه أثناء تسجيل الدخول)
    final id = prefs.getString("id") ?? prefs.getString("userId") ?? ""; 

    setState(() {
      studentName = (name != null && name.isNotEmpty) ? name : "طالب غير معروف";
      studentId = id;
    });

    // 2. إطلاق نافذة التحذير تلقائياً فور فتح الداش بورد إذا وجد تحذير غير مقروء
    if (studentId.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        WarningService.showWarningDialog(
          context: context,
          userId: studentId,
        );
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xffF4FCF4),

        body: FadeTransition(
          opacity: _fade,
          child: SlideTransition(
            position: _slide,
            child: Column(
              children: [
                CustomHeader(
                  title: "بيئة تعليمية آمنة 📖🔒",
                  showBackButton: true,
                  onBack: () async {
                    final prefs = await SharedPreferences.getInstance();

                    await prefs.clear();

                    if (!context.mounted) return;

                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const HomePage(),
                      ),
                      (route) => false,
                    );
                  },
                ),

                const SizedBox(height: 24),

                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Column(
                      children: [

                        // 🎯 HERO CARD
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color.fromARGB(255, 188, 206, 191),
                                Color.fromARGB(255, 188, 206, 191),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(22),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.green.withOpacity(0.30),
                                blurRadius: 30,
                                offset: const Offset(0, 15),
                              ),
                            ],
                            border: Border.all(
                              color: Colors.white.withOpacity(0.15),
                              width: 1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "مرحبًا 👋",
                                style: TextStyle(
                                  fontSize: 22,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                studentName,
                                style: const TextStyle(
                                  fontSize: 20,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                "استمر في التعلم داخل بيئة آمنة ✨",
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 28),

                        // 💬 INFO CARD (Enhanced Border + Shadow)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: const Color(0xffE8F5E9),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: const Color(0xffA5D6A7),
                              width: 1.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.green.withOpacity(0.18),
                                blurRadius: 20,
                                offset: const Offset(0, 12),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              const Icon(Icons.shield,
                                  color: Color(0xff2E7D32), size: 30),
                              const SizedBox(height: 10),
                              Text(
                                "بيئة آمنة",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  color: const Color(0xff2E7D32).withOpacity(0.8),
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                "احرص دائمًا على الاحترام داخل المحادثات\n"
                                "وساهم في بناء بيئة تعليمية إيجابية",
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 32),

                        // ⚡ CHAT BUTTON (FIXED + CLEAN + SHADOW + BORDER)
                        GestureDetector(
                          onTapDown: (_) => setState(() => isPressed = true),
                          onTapUp: (_) => setState(() => isPressed = false),
                          onTapCancel: () =>
                              setState(() => isPressed = false),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const ChatPage(),
                              ),
                            );
                          },
                          child: AnimatedScale(
                            duration: const Duration(milliseconds: 120),
                            scale: isPressed ? 0.96 : 1,
                            child: Container(
                              width: double.infinity,
                              height: 55,
                              decoration: BoxDecoration(
                                color:
                                    const Color.fromARGB(255, 94, 165, 96),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.15),
                                  width: 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.green.withOpacity(0.35),
                                    blurRadius: 28,
                                    offset: const Offset(0, 14),
                                  ),
                                ],
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.chat, color: Colors.white),
                                  const SizedBox(width: 10),
                                  Text(
                                    "الدخول إلى الشات",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}