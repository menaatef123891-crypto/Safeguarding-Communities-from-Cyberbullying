import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'home_for_admin.dart';
import 'custom_header.dart';

class AdminLoginPage extends StatefulWidget {
  const AdminLoginPage({super.key});

  @override
  State<AdminLoginPage> createState() => _AdminLoginPageState();
}

class _AdminLoginPageState extends State<AdminLoginPage> {
  bool isPasswordVisible = false;
  bool isLoading = false;
  bool isPressed = false;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final FocusNode nameFocus = FocusNode();
  final FocusNode emailFocus = FocusNode();
  final FocusNode passwordFocus = FocusNode();

  final String baseUrl = "http://192.168.1.16:8000";

  Future<void> _handleLogin() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("الرجاء ملء البريد وكلمة المرور"),
        ),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        if (!mounted) return;
        final prefs = await SharedPreferences.getInstance();

        await prefs.setString("role", "admin");
        await prefs.setString("token", "admin_logged_in");
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const HomeForAdmin(),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              data['detail'] ?? "فشل تسجيل الدخول",
            ),
          ),
        );
      }
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("خطأ في الاتصال بالسيرفر"),
        ),
      );
    }

    if (mounted) {
      setState(() => isLoading = false);
    }
  }

  InputDecoration fieldStyle({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(
        icon,
        color: const Color(0xFF6AC96F),
      ),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 18,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget buildField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required FocusNode focusNode,
    FocusNode? nextFocus,
    bool obscure = false,
    bool isLast = false,
    Widget? suffix,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 26),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(.08),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        obscureText: obscure,
        textAlign: TextAlign.right,
        textInputAction:
            isLast ? TextInputAction.done : TextInputAction.next,
        onSubmitted: (_) {
          if (isLast) {
            _handleLogin();
          } else {
            FocusScope.of(context).requestFocus(nextFocus);
          }
        },
        decoration: fieldStyle(
          hint: hint,
          icon: icon,
          suffix: suffix,
        ),
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();

    nameFocus.dispose();
    emailFocus.dispose();
    passwordFocus.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xffF4FCF4),
        body: SingleChildScrollView( // 👈 تم التعديل هنا لتدعيم التمرير ومنع الأخطاء
          child: Column(
            children: [
              CustomHeader(
                title: "بيئة تعليمية آمنة 📖🔒",
                showBackButton: true,
                onBack: () => Navigator.pop(context),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.green.withOpacity(.10),
                        blurRadius: 30,
                        offset: const Offset(0, 15),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          "تسجيل الدخول كمسؤول :",
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      const SizedBox(height: 42),
                      buildField(
                        controller: nameController,
                        hint: "الاسم بالكامل",
                        icon: Icons.person_outline,
                        focusNode: nameFocus,
                        nextFocus: emailFocus,
                      ),
                      buildField(
                        controller: emailController,
                        hint: "إيميل المسؤول",
                        icon: Icons.email_outlined,
                        focusNode: emailFocus,
                        nextFocus: passwordFocus,
                      ),
                      buildField(
                        controller: passwordController,
                        hint: "كلمة المرور",
                        icon: Icons.lock_outline,
                        focusNode: passwordFocus,
                        obscure: !isPasswordVisible,
                        isLast: true,
                        suffix: IconButton(
                          icon: Icon(
                            isPasswordVisible
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),
                          onPressed: () {
                            setState(() {
                              isPasswordVisible = !isPasswordVisible;
                            });
                          },
                        ),
                      ),
                      const SizedBox(height: 40), // 👈 استبدال Spacer بـ SizedBox لتفادي مشكلة الـ Overflow تماماً
                      GestureDetector(
                        onTapDown: (_) => setState(() => isPressed = true),
                        onTapUp: (_) => setState(() => isPressed = false),
                        onTapCancel: () => setState(() => isPressed = false),
                        onTap: isLoading ? null : _handleLogin,
                        child: AnimatedScale(
                          duration: const Duration(milliseconds: 120),
                          scale: isPressed ? .96 : 1,
                          child: Container(
                            width: double.infinity,
                            height: 60,
                            decoration: BoxDecoration(
                              color: const Color.fromARGB(255, 104, 162, 106),
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color.fromARGB(255, 104, 162, 106)
                                      .withOpacity(.22),
                                  blurRadius: 22,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Center(
                              child: isLoading
                                  ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2.2,
                                      ),
                                    )
                                  : const Text(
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
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}