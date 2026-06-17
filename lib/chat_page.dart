import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<Map<String, dynamic>> messages = [];
  Timer? timer;

  final String chatUrl = "http://192.168.1.16:8000";
  final String aiUrl = "http://192.168.1.16:8001";

  String token = "";
  String myUid = "";
  String myName = "";
  String chatId = "";

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    initChat();
  }

  @override
  void dispose() {
    timer?.cancel();
    messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> loadAuth() async {
    final prefs = await SharedPreferences.getInstance();
    token = (prefs.getString("token") ?? "").trim();
    myUid = prefs.getString("uid") ?? "";
    myName = prefs.getString("name") ?? "Student";
    chatId = prefs.getString("chatId") ?? "";
  }

  Future<void> initChat() async {
    await loadAuth();
    if (chatId.isEmpty) {
      await getFirstRoom();
    }
    await fetchMessages();
  }

  Future<void> getFirstRoom() async {
    try {
      final res = await http.get(
        Uri.parse("$chatUrl/chatrooms"),
        headers: {"Authorization": "Bearer $token"},
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data.isNotEmpty) {
          chatId = data[0]["id"];
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString("chatId", chatId);
        }
      }
    } catch (e) {
      debugPrint("ROOM ERROR: $e");
    }
  }

  Future<void> fetchMessages() async {
    if (chatId.isEmpty) return;

    try {
      final res = await http.get(
        Uri.parse("$chatUrl/chatrooms/$chatId/messages"),
        headers: {"Authorization": "Bearer $token"},
      );

      if (res.statusCode == 200) {
        print("========== RESPONSE ==========");
        print(utf8.decode(res.bodyBytes));
        final data = jsonDecode(utf8.decode(res.bodyBytes));

        final newMessages = (data as List).map((msg) {
          return {
            "sender": msg["sender_id"] ?? "",
            "name": (msg["sender_name"] ?? msg["name"] ?? "طالب").toString(),
            "text": (msg["content"] ?? "").toString(),
          };
        }).toList();

        if (newMessages.length != messages.length) {
          setState(() {
            messages = newMessages;
          });

          scrollBottom();
        }
      }
    } catch (e) {
      debugPrint("FETCH ERROR: $e");
    }
  }

  void scrollBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;
    if (token.isEmpty || chatId.isEmpty) return;

    setState(() => isLoading = true);

    try {
      final res = await http.post(
        Uri.parse("$chatUrl/chatrooms/$chatId/messages"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode({"content": text}),
      );

      final data = jsonDecode(utf8.decode(res.bodyBytes));

      if (data["status"] == "blocked") {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("🚫 تم منع الرسالة لاحتوائها على تنمر إلكتروني"),
              backgroundColor: Colors.red,
            ),
          );
        }

        messageController.clear();
        setState(() => isLoading = false);
        return;
      }

      messageController.clear();
      await fetchMessages();
      scrollBottom();
    } catch (e) {
      debugPrint("SEND ERROR: $e");
    }

    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Align(
          alignment: Alignment.centerRight,
          child: Text("دردشة الفصل"),
        ),
        backgroundColor: Colors.green,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(10),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final msg = messages[index];

                final isMe = (msg["sender"] ?? "") == myUid;

                return Align(
                  alignment:
                      isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 5),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isMe
                          ? Colors.green[700]
                          : Colors.grey[300],
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          (msg["name"] ?? "طالب").toString(),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            color: isMe
                                ? Colors.white70
                                : Colors.black54,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          (msg["text"] ?? "").toString(),
                          textDirection: TextDirection.rtl,
                          style: TextStyle(
                            color: isMe
                                ? Colors.white
                                : Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          const Divider(height: 1),

          Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: messageController,
                    textDirection: TextDirection.rtl,
                    decoration: InputDecoration(
                      hintText: "اكتب رسالة...",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    onSubmitted: (val) => sendMessage(val),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: Colors.green,
                  child: isLoading
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        )
                      : IconButton(
                          icon: const Icon(Icons.send, color: Colors.white),
                          onPressed: () =>
                              sendMessage(messageController.text),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}