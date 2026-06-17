import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class WarningService {
  static Future<void> showWarningDialog({
    required BuildContext context,
    required String userId,
  }) async {
    try {
      final query = await FirebaseFirestore.instance
          .collection("reports")
          .where("user_id", isEqualTo: userId)
          .where("status", isEqualTo: "warning")
          .where("read", isEqualTo: false)
          .get();

      if (query.docs.isEmpty) return;

      final targetDoc = query.docs.first;
      final data = targetDoc.data() as Map<String, dynamic>;

      List<dynamic> messagesList = [];

      if (data["content"] != null) {
        messagesList = [data["content"]];
      } else if (data["message"] != null) {
        messagesList = [data["message"]];
      }

      if (messagesList.isEmpty || !context.mounted) return;

      String formatMessage(String msg) {
        return """
إشعار رسمي من إدارة النظام

تم رصد مخالفة تستوجب التنبيه على الطالب/ة.
يرجى الالتزام الفوري بلوائح وتعليمات النظام.

$msg

وعليه، يُطلب من الطالب/ة التوجه إلى إدارة المدرسة غدًا لمراجعة الموقف واتخاذ الإجراءات اللازمة.

في حال تكرار المخالفة، سيتم اتخاذ إجراءات تنظيمية أكثر صرامة وفقًا للوائح المعمول بها.
""";
      }

      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: const [
                Expanded(
                  child: Text(
                    "إشعار رسمي من إدارة النظام",
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                SizedBox(width: 8),
                Icon(
                  Icons.gpp_maybe_rounded,
                  color: Colors.red,
                  size: 28,
                ),
              ],
            ),
            content: SizedBox(
              width: MediaQuery.of(context).size.width * 0.85,
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: messagesList.length,
                itemBuilder: (context, index) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Text(
                      formatMessage(messagesList[index].toString()),
                      textDirection: TextDirection.rtl,
                      style: const TextStyle(
                        height: 1.5,
                        fontSize: 14,
                      ),
                    ),
                  );
                },
              ),
            ),
            actions: [
              TextButton(
                onPressed: () async {
                  Navigator.pop(context);
                  await targetDoc.reference.update({"read": true});
                },
                child: const Text(
                  "تم الاطلاع",
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          );
        },
      );
    } catch (e) {
      debugPrint("Warning Service Error: $e");
    }
  }
}