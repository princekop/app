import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/chat_model.dart';
import '../../../core/services/api_service.dart';

final chatProvider = FutureProvider<List<ChatModel>>((ref) async {
  final apiService = ref.watch(apiServiceProvider);
  
  try {
    final response = await apiService.getChats();
    final chats = response['chats'];
    if (chats == null) return [];
    
    return (chats as List)
        .map((json) => ChatModel.fromJson(json))
        .toList();
  } catch (e) {
    print('Error loading chats: $e');
    return [];
  }
});

class ChatNotifier extends StateNotifier<AsyncValue<List<ChatModel>>> {
  final ApiService _apiService;

  ChatNotifier(this._apiService) : super(const AsyncValue.loading()) {
    loadChats();
  }

  Future<void> loadChats() async {
    state = const AsyncValue.loading();
    try {
      final response = await _apiService.getChats();
      final chats = (response['chats'] as List)
          .map((json) => ChatModel.fromJson(json))
          .toList();
      state = AsyncValue.data(chats);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}
