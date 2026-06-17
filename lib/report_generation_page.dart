import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class ReportGenerationPage extends StatefulWidget {
  const ReportGenerationPage({super.key});

  @override
  State<ReportGenerationPage> createState() => _ReportGenerationPageState();
}

class _ReportGenerationPageState extends State<ReportGenerationPage> {
  Color _getActionColor(String action) {
    if (action.contains("الأخصائي")) return Colors.purple;
    if (action.contains("ولي الأمر") || action.contains("استدعاء")) {
      return Colors.orange[800]!;
    }
    if (action.contains("تحذير") || action.contains("إنذار")) {
      return Colors.red[700]!;
    }
    if (action.contains("مراجعة") ||
        action.contains("قيد") ||
        action.contains("مخالفة")) {
      return Colors.blueGrey;
    }
    return const Color(0xFF638C46);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: ui.TextDirection.rtl, // الصفحة كلها عربي بشكل أساسي
      child: Scaffold(
        backgroundColor: const Color(0xffF4FCF4),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ================= HEADER =================
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16.0, vertical: 12.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start, // يبدأ من اليمين في الـ RTL
                  children: const [
                    Text(
                      "سجل الإجراءات المتخذة",
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),

              // ================= LIST =================
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('reports_history')
                        .orderBy('time', descending: true)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const Center(
                            child: CircularProgressIndicator());
                      }

                      final reports = snapshot.data!.docs;

                      if (reports.isEmpty) {
                        return const Center(
                            child: Text("لا توجد إجراءات مسجلة"));
                      }

                      return ListView.builder(
                        itemCount: reports.length,
                        itemBuilder: (context, index) {
                          final data = reports[index].data()
                              as Map<String, dynamic>;
                          return _buildCard(data);
                        },
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= CARD =================
  Widget _buildCard(Map<String, dynamic> data) {
    Color actionColor =
        _getActionColor(data['actionTaken']?.toString() ?? '');

    String name = data['studentName']?.toString() ?? 'طالب غير معروف';
    String className =
        data['className']?.toString() ??
        data['name']?.toString() ??
        'غير محدد';

    String content = data['content']?.toString() ?? '';
    String action = data['actionTaken']?.toString() ?? 'قيد المراجعة';

    String dateStr = "";
    String timeStr = "";

    if (data['time'] is Timestamp) {
      final dt = data['time'].toDate();
      dateStr = DateFormat('yyyy-MM-dd').format(dt);
      timeStr = DateFormat('hh:mm a').format(dt);
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, // محاذاة كل عناصر الكارد لليمين (بسبب الـ RTL)
          children: [
            // ================= TOP =================
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // 🔥 معلومات الطالب (الاسم والفصل) تظهر في اليمين أولاً
                Row(
                  children: [
                    const CircleAvatar(
                      radius: 20,
                      backgroundColor: Color(0xFF638C46),
                      child: Icon(Icons.person, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start, // لتبدأ النصوص من اليمين
                      children: [
                        Text(name,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15)),
                        Text("الفصل: $className",
                            style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600])),
                      ],
                    ),
                  ],
                ),

                // 🔥 التاريخ والوقت يظهران في اليسار ومكتوبان من اليسار لليمين (LTR)
                Directionality(
                  textDirection: ui.TextDirection.ltr,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end, // لترتيب النصوص بمحاذاة اليسار
                    children: [
                      Text(timeStr,
                          style: const TextStyle(
                              fontSize: 11, color: Colors.grey)),
                      Text(dateStr,
                          style: const TextStyle(
                              fontSize: 11, color: Colors.grey)),
                    ],
                  ),
                ),
              ],
            ),

            const Divider(height: 25),

            // ================= CONTENT =================
            Text(
              "المحتوى المرصود: \"$content\"",
              style: TextStyle(
                color: Colors.red[900],
                fontStyle: FontStyle.italic,
              ),
            ),

            const SizedBox(height: 14),

            // ================= ACTION =================
            Container(
              padding: const EdgeInsets.symmetric(
                  vertical: 10, horizontal: 12),
              decoration: BoxDecoration(
                color: actionColor.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start, // يبدأ من اليمين
                children: [
                  Icon(Icons.gavel_rounded,
                      size: 18, color: actionColor),
                  const SizedBox(width: 8),
                  Text(
                    "الإجراء الإداري: $action",
                    style: TextStyle(
                      color: actionColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}