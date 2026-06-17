import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ActionDetailsPage extends StatelessWidget {
  final String title;
  final String desc;
  final String userId;
  final String studentName;
  final String className;
  final String chatId;
  final Timestamp? messageTime;
  final String notificationId;

  const ActionDetailsPage({
    super.key,
    required this.title,
    required this.desc,
    required this.userId,
    required this.studentName,
    required this.className,
    required this.chatId,
    required this.messageTime,
    required this.notificationId,
  });

  // =========================
  // Save History
  // =========================
  Future<void> saveHistory(String action) async {
    await FirebaseFirestore.instance.collection("reports_history").add({
      "user_id": userId,
      "studentName": studentName,
      "className": className,
      "content": desc,
      "status": "done",
      "actionTaken": action,
      "time": FieldValue.serverTimestamp(),
    });
  }

  // =========================
  // Toast
  // =========================
  void _showAnimatedToast(
    BuildContext context,
    String message,
    Color color,
  ) {
    late OverlayEntry entry;

    entry = OverlayEntry(
      builder: (context) {
        return _AnimatedToast(
          message: message,
          color: color,
          onFinish: () {
            entry.remove();
          },
        );
      },
    );

    Overlay.of(context).insert(entry);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(title),
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Text(
                "اسم الطالب: $studentName",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),

              Text(
                "الفصل: $className",
                style: const TextStyle(color: Colors.grey),
              ),

              const SizedBox(height: 15),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  desc,
                  textAlign: TextAlign.right,
                ),
              ),

              const SizedBox(height: 20),

              // 🔴 تحذير الطالب
              _button(
                text: "تحذير الطالب وإرسال إنذار",
                color: Colors.red,
                icon: Icons.warning,
                onTap: () async {
                  await FirebaseFirestore.instance
                      .collection("reports")
                      .add({
                    "user_id": userId,
                    "studentName": studentName,
                    "className": className,
                    "content": desc,
                    "status": "warning",
                    "read": false,
                    "time": FieldValue.serverTimestamp(),
                  });

                  await saveHistory("تحذير الطالب");

                  await FirebaseFirestore.instance
                      .collection("notifications")
                      .doc(notificationId)
                      .delete();

                  if (context.mounted) {
                    _showAnimatedToast(
                      context,
                      "تم إرسال التحذير وحذف الإشعار معاً بنجاح",
                      Colors.red,
                    );

                    Future.delayed(const Duration(seconds: 1), () {
                      if (context.mounted) {
                        Navigator.pop(context);
                      }
                    });
                  }
                },
              ),

              // 🟢 رسالة آمنة
              _button(
                text: "اعتماد رسالة آمنة (تمرير للشات)",
                color: Colors.green,
                icon: Icons.check_circle,
                onTap: () async {
                  final docRef = FirebaseFirestore.instance
                      .collection("messages")
                      .doc();

                  await docRef.set({
                    "message_id": docRef.id,
                    "chat_id": chatId,
                    "sender_id": userId,
                    "sender_name": studentName,
                    "content": desc,
                    "timestamp": FieldValue.serverTimestamp(),
                    "is_flagged": false,
                    "toxicity_score": 0.0,
                  });

                  await FirebaseFirestore.instance
                      .collection("notifications")
                      .doc(notificationId)
                      .delete();

                  await FirebaseFirestore.instance
                      .collection("reports")
                      .add({
                    "user_id": userId,
                    "studentName": studentName,
                    "className": className,
                    "content": desc,
                    "status": "safe",
                    "read": true,
                    "time": FieldValue.serverTimestamp(),
                  });

                  await saveHistory("رسالة آمنة");

                  if (context.mounted) {
                    _showAnimatedToast(
                      context,
                      "تم إرسال رسالة آمنة بنجاح",
                      Colors.green,
                    );

                    Future.delayed(const Duration(seconds: 1), () {
                      if (context.mounted) {
                        Navigator.pop(context);
                      }
                    });
                  }
                },
              ),             
            ],
          ),
        ),
      ),
    );
  }

  Widget _button({
    required String text,
    required Color color,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 55),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        icon: Icon(icon),
        label: Text(text),
        onPressed: onTap,
      ),
    );
  }
}

// ===============================
// Animated Toast Widget
// ===============================
class _AnimatedToast extends StatefulWidget {
  final String message;
  final Color color;
  final VoidCallback onFinish;

  const _AnimatedToast({
    required this.message,
    required this.color,
    required this.onFinish,
  });

  @override
  State<_AnimatedToast> createState() => _AnimatedToastState();
}

class _AnimatedToastState extends State<_AnimatedToast>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slide;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );

    _slide = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );

    _fade = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _controller.forward();

    Future.delayed(const Duration(seconds: 2), () async {
      if (mounted) {
        await _controller.reverse();
        widget.onFinish();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Stack(
        children: [
          Positioned(
            bottom: 30,
            left: 16,
            right: 16,
            child: SlideTransition(
              position: _slide,
              child: FadeTransition(
                opacity: _fade,
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: widget.color,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 12,
                        offset: Offset(0, 6),
                      )
                    ],
                  ),
                  child: Text(
                    widget.message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}