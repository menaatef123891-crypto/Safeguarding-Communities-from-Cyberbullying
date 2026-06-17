import 'package:flutter/material.dart';

class CustomHeader extends StatelessWidget {
  final String title;
  final bool showBackButton;
  final VoidCallback? onBack;
  final String logoPath; // مسار اللوجو
  final bool isBackRight; // لو عايزة السهم يمين

  const CustomHeader({
    Key? key,
    required this.title,
    this.showBackButton = false,
    this.onBack,
    this.logoPath = "assets/logo.png", // استخدم "/" بدل "\"
    this.isBackRight = true, // افتراضي السهم يمين
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          height: 230,
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xff66BB6A),
                Color(0xff4CAF50),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(60),
              bottomRight: Radius.circular(60),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ClipOval(
                child: Image.asset(
                  logoPath,
                  width: 100,
                  height: 100,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        if (showBackButton)
          Positioned(
            top: 40,
            left: isBackRight ? null : 15,
            right: isBackRight ? 15 : null,
            child: IconButton(
              icon: const Icon(
                Icons.arrow_back,
                color: Colors.white,
                size: 28,
              ),
              onPressed: onBack ?? () => Navigator.pop(context),
            ),
          ),
      ],
    );
  }
}