import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/app_config.dart';
import 'storage_service.dart';

class ApiService {
  late final Dio _dio;
  final StorageService _storage;

  ApiService(this._storage) {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.apiBaseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Add interceptors
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Add auth token
          final token = await _storage.getToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (error, handler) async {
          // Handle 401 Unauthorized
          if (error.response?.statusCode == 401) {
            // Try to refresh token
            final refreshed = await _refreshToken();
            if (refreshed) {
              // Retry the request
              return handler.resolve(await _retry(error.requestOptions));
            }
          }
          return handler.next(error);
        },
      ),
    );
  }

  Future<bool> _refreshToken() async {
    try {
      final refreshToken = await _storage.getRefreshToken();
      if (refreshToken == null) return false;

      final response = await _dio.post(
        '${AppConfig.authEndpoint}/refresh',
        data: {'refreshToken': refreshToken},
      );

      if (response.statusCode == 200) {
        final data = response.data['data'];
        await _storage.saveToken(data['accessToken']);
        await _storage.saveRefreshToken(data['refreshToken']);
        return true;
      }
    } catch (e) {
      return false;
    }
    return false;
  }

  Future<Response<dynamic>> _retry(RequestOptions requestOptions) async {
    final token = await _storage.getToken();
    requestOptions.headers['Authorization'] = 'Bearer $token';
    return await _dio.fetch(requestOptions);
  }

  // Auth APIs
  Future<Map<String, dynamic>> register(Map<String, dynamic> data) async {
    final response = await _dio.post(
      '${AppConfig.authEndpoint}/register',
      data: data,
    );
    return response.data;
  }

  Future<Map<String, dynamic>> login(Map<String, dynamic> data) async {
    final response = await _dio.post(
      '${AppConfig.authEndpoint}/login',
      data: data,
    );
    return response.data;
  }

  Future<Map<String, dynamic>> verifyOTP(Map<String, dynamic> data) async {
    final response = await _dio.post(
      '${AppConfig.authEndpoint}/verify-otp',
      data: data,
    );
    return response.data;
  }

  Future<Map<String, dynamic>> resendOTP(String identifier) async {
    final response = await _dio.post(
      '${AppConfig.authEndpoint}/resend-otp',
      data: {'identifier': identifier},
    );
    return response.data;
  }

  Future<Map<String, dynamic>> getMe() async {
    final response = await _dio.get('${AppConfig.authEndpoint}/me');
    return response.data;
  }

  Future<void> logout() async {
    await _dio.post('${AppConfig.authEndpoint}/logout');
  }

  // User APIs
  Future<Map<String, dynamic>> searchUsers(String query) async {
    final response = await _dio.get(
      '${AppConfig.usersEndpoint}/search',
      queryParameters: {'query': query},
    );
    return response.data;
  }

  Future<Map<String, dynamic>> getUser(String userId) async {
    final response = await _dio.get('${AppConfig.usersEndpoint}/$userId');
    return response.data;
  }

  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
    final response = await _dio.put(
      '${AppConfig.usersEndpoint}/profile',
      data: data,
    );
    return response.data;
  }

  Future<Map<String, dynamic>> updateKeys(Map<String, dynamic> data) async {
    final response = await _dio.put(
      '${AppConfig.usersEndpoint}/keys',
      data: data,
    );
    return response.data;
  }

  Future<Map<String, dynamic>> getUserKeys(String userId) async {
    final response = await _dio.get('${AppConfig.usersEndpoint}/$userId/keys');
    return response.data;
  }

  // Chat APIs
  Future<Map<String, dynamic>> getChats() async {
    final response = await _dio.get(AppConfig.chatsEndpoint);
    return response.data;
  }

  Future<Map<String, dynamic>> getOrCreateChat(String receiverId) async {
    final response = await _dio.post(
      '${AppConfig.chatsEndpoint}/create',
      data: {'receiverId': receiverId},
    );
    return response.data;
  }

  Future<Map<String, dynamic>> getMessages(
    String chatId, {
    int page = 1,
    int limit = 50,
  }) async {
    final response = await _dio.get(
      '${AppConfig.chatsEndpoint}/$chatId/messages',
      queryParameters: {'page': page, 'limit': limit},
    );
    return response.data;
  }

  Future<Map<String, dynamic>> sendMessage(Map<String, dynamic> data) async {
    final response = await _dio.post(
      '${AppConfig.chatsEndpoint}/send',
      data: data,
    );
    return response.data;
  }

  Future<void> updateMessageStatus(
    String messageId,
    String status,
  ) async {
    await _dio.put(
      '${AppConfig.chatsEndpoint}/messages/$messageId/status',
      data: {'status': status},
    );
  }

  Future<void> deleteMessage(String messageId, {bool deleteForEveryone = false}) async {
    await _dio.delete(
      '${AppConfig.chatsEndpoint}/messages/$messageId',
      data: {'deleteForEveryone': deleteForEveryone},
    );
  }

  // Group APIs
  Future<Map<String, dynamic>> createGroup(Map<String, dynamic> data) async {
    final response = await _dio.post(AppConfig.groupsEndpoint, data: data);
    return response.data;
  }

  Future<Map<String, dynamic>> getGroups() async {
    final response = await _dio.get(AppConfig.groupsEndpoint);
    return response.data;
  }

  Future<Map<String, dynamic>> getGroup(String groupId) async {
    final response = await _dio.get('${AppConfig.groupsEndpoint}/$groupId');
    return response.data;
  }

  Future<Map<String, dynamic>> updateGroup(
    String groupId,
    Map<String, dynamic> data,
  ) async {
    final response = await _dio.put(
      '${AppConfig.groupsEndpoint}/$groupId',
      data: data,
    );
    return response.data;
  }

  Future<void> addMembers(String groupId, List<String> members) async {
    await _dio.post(
      '${AppConfig.groupsEndpoint}/$groupId/members',
      data: {'members': members},
    );
  }

  Future<void> removeMember(String groupId, String userId) async {
    await _dio.delete('${AppConfig.groupsEndpoint}/$groupId/members/$userId');
  }

  Future<void> leaveGroup(String groupId) async {
    await _dio.post('${AppConfig.groupsEndpoint}/$groupId/leave');
  }

  // Media APIs
  Future<Map<String, dynamic>> uploadMedia(String filePath) async {
    final fileName = filePath.split('/').last;
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath, filename: fileName),
    });

    final response = await _dio.post(
      '${AppConfig.mediaEndpoint}/upload',
      data: formData,
      onSendProgress: (sent, total) {
        // Progress callback handled by caller
      },
    );
    return response.data;
  }

  String getMediaUrl(String mediaPath) {
    return '${AppConfig.mediaBaseUrl}$mediaPath';
  }

  // Status APIs
  Future<Map<String, dynamic>> postStatus(Map<String, dynamic> data) async {
    final response = await _dio.post(AppConfig.statusEndpoint, data: data);
    return response.data;
  }

  Future<Map<String, dynamic>> getStatuses() async {
    final response = await _dio.get(AppConfig.statusEndpoint);
    return response.data;
  }

  Future<void> viewStatus(String statusId) async {
    await _dio.post('${AppConfig.statusEndpoint}/$statusId/view');
  }

  Future<void> deleteStatus(String statusId) async {
    await _dio.delete('${AppConfig.statusEndpoint}/$statusId');
  }

  // Call APIs
  Future<Map<String, dynamic>> initiateCall(Map<String, dynamic> data) async {
    final response = await _dio.post(
      '${AppConfig.callsEndpoint}/initiate',
      data: data,
    );
    return response.data;
  }

  Future<Map<String, dynamic>> answerCall(String callId) async {
    final response = await _dio.post('${AppConfig.callsEndpoint}/$callId/answer');
    return response.data;
  }

  Future<void> declineCall(String callId) async {
    await _dio.post('${AppConfig.callsEndpoint}/$callId/decline');
  }

  Future<void> endCall(String callId) async {
    await _dio.post('${AppConfig.callsEndpoint}/$callId/end');
  }

  Future<Map<String, dynamic>> getCallHistory() async {
    final response = await _dio.get('${AppConfig.callsEndpoint}/history');
    return response.data;
  }

  // Contact APIs
  Future<Map<String, dynamic>> syncContacts(List<String> phoneNumbers) async {
    final response = await _dio.post(
      '/api/contacts/sync',
      data: {'phones': phoneNumbers},
    );
    return response.data;
  }
}

// Provider
final apiServiceProvider = Provider<ApiService>((ref) {
  final storage = ref.watch(storageServiceProvider);
  return ApiService(storage);
});
