import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/user_model.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/services/socket_service.dart';

class AuthState {
  final UserModel? user;
  final bool isLoading;
  final String? error;
  final bool isAuthenticated;

  AuthState({
    this.user,
    this.isLoading = false,
    this.error,
    this.isAuthenticated = false,
  });

  AuthState copyWith({
    UserModel? user,
    bool? isLoading,
    String? error,
    bool? isAuthenticated,
  }) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final ApiService _apiService;
  final StorageService _storage;
  final SocketService _socket;

  AuthNotifier(this._apiService, this._storage, this._socket)
      : super(AuthState()) {
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    state = state.copyWith(isLoading: true);

    try {
      final isLoggedIn = await _storage.isLoggedIn();
      if (isLoggedIn) {
        final user = await _storage.getUser();
        if (user != null) {
          state = state.copyWith(
            user: user,
            isAuthenticated: true,
            isLoading: false,
          );
          // Connect socket
          await _socket.connect();
        } else {
          state = state.copyWith(isLoading: false);
        }
      } else {
        state = state.copyWith(isLoading: false);
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<bool> register({
    String? phone,
    String? email,
    required String name,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      print('🔵 Attempting registration: phone=$phone, name=$name, password length=${password.length}');
      final response = await _apiService.register({
        if (phone != null) 'phone': phone,
        if (email != null) 'email': email,
        'name': name,
        'password': password,
      });

      print('🟢 Registration response: $response');
      state = state.copyWith(isLoading: false);
      return response['success'] == true;
    } catch (e) {
      print('🔴 Registration error: $e');
      
      // Try to extract backend error message
      String errorMsg = e.toString();
      if (e.toString().contains('DioException')) {
        try {
          final dioError = e as dynamic;
          if (dioError.response?.data != null) {
            final data = dioError.response.data;
            if (data['message'] != null) {
              errorMsg = data['message'];
            }
            if (data['errors'] != null) {
              errorMsg = data['errors'].join(', ');
            }
            print('🔴 Backend says: $errorMsg');
          }
        } catch (_) {}
      }
      
      state = state.copyWith(
        isLoading: false,
        error: errorMsg,
      );
      return false;
    }
  }

  Future<bool> login({
    required String identifier,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    
    print('🔵 Attempting login: identifier=$identifier');

    try {
      final response = await _apiService.login({
        'identifier': identifier,
        'password': password,
      });

      if (response['success'] == true) {
        final data = response['data'];
        final user = UserModel.fromJson(data['user']);

        // Save tokens and user
        await _storage.saveToken(data['accessToken']);
        await _storage.saveRefreshToken(data['refreshToken']);
        await _storage.saveUser(user);

        state = state.copyWith(
          user: user,
          isAuthenticated: true,
          isLoading: false,
        );

        // Connect socket
        await _socket.connect();

        return true;
      }

      state = state.copyWith(isLoading: false);
      return false;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  Future<bool> verifyOTP({
    required String identifier,
    required String code,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await _apiService.verifyOTP({
        'identifier': identifier,
        'code': code,
      });

      if (response['success'] == true && response['data'] != null) {
        final data = response['data'];
        final user = UserModel.fromJson(data['user']);

        // Save tokens and user
        await _storage.saveToken(data['accessToken']);
        await _storage.saveRefreshToken(data['refreshToken']);
        await _storage.saveUser(user);

        state = state.copyWith(
          user: user,
          isAuthenticated: true,
          isLoading: false,
        );

        // Connect socket
        await _socket.connect();

        return true;
      }

      state = state.copyWith(isLoading: false);
      return false;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  Future<void> resendOTP(String identifier) async {
    try {
      await _apiService.resendOTP(identifier);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> updateProfile(Map<String, dynamic> data) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await _apiService.updateProfile(data);
      if (response['success'] == true) {
        final user = UserModel.fromJson(response['data']['user']);
        await _storage.saveUser(user);
        state = state.copyWith(user: user, isLoading: false);
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> logout() async {
    try {
      await _apiService.logout();
    } catch (e) {
      // Ignore error, logout anyway
    }

    // Disconnect socket
    _socket.disconnect();

    // Clear storage
    await _storage.clearAll();

    state = AuthState();
  }
}

// Provider
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  final storage = ref.watch(storageServiceProvider);
  final socket = ref.watch(socketServiceProvider);

  return AuthNotifier(apiService, storage, socket);
});

// Current user provider
final currentUserProvider = Provider<UserModel?>((ref) {
  return ref.watch(authProvider).user;
});

// Is authenticated provider
final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(authProvider).isAuthenticated;
});
