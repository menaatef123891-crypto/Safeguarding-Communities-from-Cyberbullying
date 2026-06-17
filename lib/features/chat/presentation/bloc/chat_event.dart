import '../../domain/entities/message.dart';

abstract class ChatEvent {}

class LoadMessagesEvent extends ChatEvent {}

class SendMessageEvent extends ChatEvent {
  final Message message;

  SendMessageEvent(this.message);
}