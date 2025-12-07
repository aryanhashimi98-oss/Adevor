import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/chat_service.dart';
import '../models/chat_model.dart';
import '../models/message_model.dart';

final chatServiceProvider = Provider<ChatService>((ref) {
  return ChatService();
});

final userChatsProvider = FutureProvider.family<List<ChatModel>, String>((ref, userId) {
  final service = ref.read(chatServiceProvider);
  return service.getUserChats(userId);
});

final chatMessagesProvider = FutureProvider.family<List<MessageModel>, String>((ref, chatId) {
  final service = ref.read(chatServiceProvider);
  return service.getChatMessages(chatId);
});

final chatMessagesStreamProvider = StreamProvider.family<List<MessageModel>, String>((ref, chatId) {
  final service = ref.read(chatServiceProvider);
  return service.streamChatMessages(chatId);
});

