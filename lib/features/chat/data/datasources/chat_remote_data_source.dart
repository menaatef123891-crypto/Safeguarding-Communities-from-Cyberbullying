import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/constants.dart';
import '../../domain/entities/message.dart';

abstract class ChatRemoteDataSource {
  Future<List<Message>> getMessages();
  Future<void> sendMessage(Message message);
}

class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  final http.Client client;

  ChatRemoteDataSourceImpl({required this.client});

  @override
  Future<List<Message>> getMessages() async {
    final url = Uri.parse('${ApiConstants.baseUrl}/get_messages');
    final response = await client.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as List<dynamic>;
      return data.map((e) => Message.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load messages');
    }
  }

  @override
  Future<void> sendMessage(Message message) async {
    final url = Uri.parse('${ApiConstants.baseUrl}/send_message');
    final response = await client.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(message.toJson()),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to send message');
    }
  }
}