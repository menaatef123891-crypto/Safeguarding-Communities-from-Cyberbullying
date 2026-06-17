import '../../domain/entities/message.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_remote_data_source.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatRemoteDataSource remoteDataSource;

  ChatRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<Message>> getMessages() async {
    try {
      return await remoteDataSource.getMessages();
    } catch (e) {
      throw Exception('Failed to get messages: $e');
    }
  }

  @override
  Future<void> sendMessage(Message message) async {
    try {
      await remoteDataSource.sendMessage(message);
    } catch (e) {
      throw Exception('Failed to send message: $e');
    }
  }
}