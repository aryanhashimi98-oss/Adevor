import '../models/chat_model.dart';
import '../models/message_model.dart';
import 'supabase_service.dart';

/// Service for managing chats and messages
class ChatService {
  /// Get or create a chat between two users
  Future<ChatModel> getOrCreateChat({
    required String user1Id,
    required String user2Id,
  }) async {
    final _supabase = SupabaseService.client;
    if (_supabase == null) throw StateError('Supabase not initialized');
    
    // Check if chat exists - ensure consistent ordering (smaller ID first)
    final orderedUser1Id = user1Id.compareTo(user2Id) < 0 ? user1Id : user2Id;
    final orderedUser2Id = user1Id.compareTo(user2Id) < 0 ? user2Id : user1Id;
    
    try {
      final existing = await _supabase
          .from('chats')
          .select()
          .eq('user1_id', orderedUser1Id)
          .eq('user2_id', orderedUser2Id)
          .maybeSingle();
      
      if (existing != null) {
        return ChatModel.fromJson(existing);
      }
    } catch (e) {
      // Chat doesn't exist, will create below
    }
    
    // Create new chat with ordered user IDs
    final newChat = {
      'user1_id': orderedUser1Id,
      'user2_id': orderedUser2Id,
      'updated_at': DateTime.now().toIso8601String(),
    };

    final response = await _supabase
        .from('chats')
        .insert(newChat)
        .select()
        .single();

    return ChatModel.fromJson(response);
  }

  /// Get all chats for a user
  Future<List<ChatModel>> getUserChats(String userId) async {
    final _supabase = SupabaseService.client;
    if (_supabase == null) return [];
    
    try {
      final response = await _supabase
          .from('chats')
          .select()
          .or('user1_id.eq.$userId,user2_id.eq.$userId')
          .order('updated_at', ascending: false);

      return (response as List)
          .map((json) => ChatModel.fromJson(json))
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Send a message
  Future<MessageModel> sendMessage({
    required String chatId,
    required String senderId,
    required String receiverId,
    required String message,
  }) async {
    final _supabase = SupabaseService.client;
    if (_supabase == null) throw StateError('Supabase not initialized');
    
    final messageData = {
      'chat_id': chatId,
      'sender_id': senderId,
      'receiver_id': receiverId,
      'message': message,
      'created_at': DateTime.now().toIso8601String(),
    };

    final response = await _supabase
        .from('messages')
        .insert(messageData)
        .select()
        .single();

    // Update chat updated_at
    await _supabase
        .from('chats')
        .update({'updated_at': DateTime.now().toIso8601String()})
        .eq('id', chatId);

    return MessageModel.fromJson(response);
  }

  /// Get messages for a chat
  Future<List<MessageModel>> getChatMessages(String chatId) async {
    final _supabase = SupabaseService.client;
    if (_supabase == null) return [];
    
    try {
      final response = await _supabase
          .from('messages')
          .select()
          .eq('chat_id', chatId)
          .order('created_at', ascending: true);

      return (response as List)
          .map((json) => MessageModel.fromJson(json))
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Stream messages for realtime updates
  Stream<List<MessageModel>> streamChatMessages(String chatId) {
    final _supabase = SupabaseService.client;
    if (_supabase == null) return Stream.value([]);
    
    return _supabase
        .from('messages')
        .stream(primaryKey: ['id'])
        .eq('chat_id', chatId)
        .order('created_at', ascending: true)
        .map((data) {
      return (data as List)
          .map((json) => MessageModel.fromJson(json))
          .toList();
    });
  }
}

