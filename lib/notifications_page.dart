import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'action_details_page.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  String formatTime(Timestamp? timestamp) {
    if (timestamp == null) return "الآن";
    DateTime dt = timestamp.toDate();
    String minute = dt.minute < 10 ? "0${dt.minute}" : "${dt.minute}";
    return "${dt.hour}:$minute";
  }

  Color _getColor(String severity) {
    switch (severity) {
      case "high": return Colors.red;
      case "medium": return Colors.orange;
      default: return const Color(0xFF638C46);
    }
  }

  String _translateType(String type) {
    switch (type.toLowerCase()) {
      case "cyberbullying": return "تنمر إلكتروني";
      case "hate speech": return "خطاب كراهية";
      case "harassment": return "مضايقة";
      case "offensive": return "محتوى مسيء";
      default: return type;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xffF4FCF4),
        body: SafeArea(
          child: Column(
            children: [
              // الهيدر يحتوي الآن فقط على زر الرجوع والعنوان
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 12.0),
                child: Row(
                  children: [
                    
                    const SizedBox(width: 10),
                    const Text(
                      "التنبيهات", 
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)
                    ),
                  ],
                ),
              ),
              
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance.collection("notifications").orderBy("time", descending: true).snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text("لا توجد تنبيهات حالياً"));
 final docs = snapshot.data!.docs;
                      return ListView.builder(
                        itemCount: docs.length,
                        itemBuilder: (context, index) {
                          final item = docs[index];
                          final data = item.data() as Map<String, dynamic>;
                          
                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        backgroundColor: _getColor(data["severity"] ?? "low").withOpacity(0.15),
                                        child: Icon(Icons.warning, color: _getColor(data["severity"] ?? "low")),
                                      ),
                                      const SizedBox(width: 10),
                                      Text(data["user_name"] ?? "طالب", style: const TextStyle(fontWeight: FontWeight.bold)),
                                      const Spacer(),
                                      Text(formatTime(data["time"] as Timestamp?), style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Text(data["content"] ?? "رسالة محجوبة"),
                                  Text("نوع المخالفة: ${_translateType(data["type"] ?? "")}", style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                                  const Divider(),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      TextButton(
                                        onPressed: () => FirebaseFirestore.instance.collection("notifications").doc(item.id).delete(),
                                        child: const Text("تجاهل"),
                                      ),
                                      ElevatedButton(
  style: ElevatedButton.styleFrom(
    backgroundColor: Colors.red,
    foregroundColor: Colors.white,
  ),
  onPressed: () => Navigator.push(
    context,
    MaterialPageRoute(
     builder: (context) => ActionDetailsPage(
  title: "تنبيه",
  desc: data["content"] ?? "",
  userId: data["user_id"] ?? "",
  studentName: data["user_name"] ?? "طالب",
  chatId: data["chat_id"] ?? "",
  className: data["className"] ?? "غير محدد",
  messageTime: data["time"] as Timestamp?,
  notificationId: item.id,
),
    ),
  ),
  child: const Text("اتخاذ إجراء"),
),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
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
}