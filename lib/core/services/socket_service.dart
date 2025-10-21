import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import '../config/app_config.dart';
import '../models/message_model.dart';
import 'storage_service.dart';

class SocketService {
  io.Socket? _socket;
  final StorageService _storage;
  bool _isConnected = false;

  // Stream controllers for real-time events
  final _messageController = StreamController<MessageModel>.broadcast();
  final _messageStatusController = StreamController<Map<String, dynamic>>.broadcast();
  final _typingController = StreamController<Map<String, dynamic>>.broadcast();
  final _presenceController = StreamController<Map<String, dynamic>>.broadcast();
  final _callController = StreamController<Map<String, dynamic>>.broadcast();
  final _connectionController = StreamController<bool>.broadcast();

  // Getters for streams
  Stream<MessageModel> get messageStream => _messageController.stream;
  Stream<Map<String, dynamic>> get messageStatusStream => _messageStatusController.stream;
  Stream<Map<String, dynamic>> get typingStream => _typingController.stream;
  Stream<Map<String, dynamic>> get presenceStream => _presenceController.stream;
  Stream<Map<String, dynamic>> get callStream => _callController.stream;
  Stream<bool> get connectionStream => _connectionController.stream;

  bool get isConnected => _isConnected;

  SocketService(this._storage);

  Future<void> connect() async {
    if (_socket != null && _isConnected) return;

    final token = await _storage.getToken();
    if (token == null) return;

    _socket = io.io(
      AppConfig.websocketUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .enableAutoConnect()
          .enableReconnection()
          .setReconnectionDelay(1000)
          .setReconnectionAttempts(5)
          .setAuth({'token': token})
          .build(),
    );

    _setupListeners();
    _socket!.connect();
  }

  void _setupListeners() {
    // Connection events
    _socket!.onConnect((_) {
      print('🟢 Socket connected');
      _isConnected = true;
      _connectionController.add(true);
    });

    _socket!.onDisconnect((_) {
      print('🔴 Socket disconnected');
      _isConnected = false;
      _connectionController.add(false);
    });

    _socket!.onConnectError((error) {
      print('⚠️ Connection error: $error');
      _isConnected = false;
      _connectionController.add(false);
    });

    _socket!.onError((error) {
      print('❌ Socket error: $error');
    });

    // Message events
    _socket!.on('message:receive', (data) {
      try {
        final message = MessageModel.fromJson(data);
        _messageController.add(message);
      } catch (e) {
        print('Error parsing message: $e');
      }
    });

    _socket!.on('message:sent', (data) {
      // Message successfully sent confirmation
      _messageStatusController.add({
        'type': 'sent',
        'data': data,
      });
    });

    _socket!.on('message:error', (data) {
      // Message failed to send
      _messageStatusController.add({
        'type': 'error',
        'data': data,
      });
    });

    _socket!.on('message:status:update', (data) {
      _messageStatusController.add({
        'type': 'status_update',
        'data': data,
      });
    });

    // Typing events
    _socket!.on('typing:indicator', (data) {
      _typingController.add(data);
    });

    // Presence events
    _socket!.on('presence:change', (data) {
      _presenceController.add(data);
    });

    // Call events
    _socket!.on('call:incoming', (data) {
      _callController.add({
        'type': 'incoming',
        'data': data,
      });
    });

    _socket!.on('call:answered', (data) {
      _callController.add({
        'type': 'answered',
        'data': data,
      });
    });

    _socket!.on('call:ice-candidate', (data) {
      _callController.add({
        'type': 'ice-candidate',
        'data': data,
      });
    });

    _socket!.on('call:ended', (data) {
      _callController.add({
        'type': 'ended',
        'data': data,
      });
    });
  }

  // Join chat room
  void joinChat(String chatId) {
    if (_socket != null && _isConnected) {
      _socket!.emit('chat:join', chatId);
    }
  }

  // Leave chat room
  void leaveChat(String chatId) {
    if (_socket != null && _isConnected) {
      _socket!.emit('chat:leave', chatId);
    }
  }

  // Send message
  void sendMessage({
    required String chatId,
    required String type,
    String? content,
    String? mediaUrl,
    String? replyTo,
    String? encryptedContent,
    String? tempId,
  }) {
    if (_socket != null && _isConnected) {
      _socket!.emit('message:send', {
        'chatId': chatId,
        'type': type,
        'content': content,
        'mediaUrl': mediaUrl,
        'replyTo': replyTo,
        'encryptedContent': encryptedContent,
        'tempId': tempId,
      });
    }
  }

  // Update message status
  void updateMessageStatus({
    required String messageId,
    required String chatId,
    required String status,
  }) {
    if (_socket != null && _isConnected) {
      _socket!.emit('message:status', {
        'messageId': messageId,
        'chatId': chatId,
        'status': status,
      });
    }
  }

  // Start typing
  void startTyping(String chatId) {
    if (_socket != null && _isConnected) {
      _socket!.emit('typing:start', {'chatId': chatId});
    }
  }

  // Stop typing
  void stopTyping(String chatId) {
    if (_socket != null && _isConnected) {
      _socket!.emit('typing:stop', {'chatId': chatId});
    }
  }

  // WebRTC call signaling
  void sendCallOffer({
    required String receiverId,
    required Map<String, dynamic> offer,
    required String callId,
  }) {
    if (_socket != null && _isConnected) {
      _socket!.emit('call:offer', {
        'receiverId': receiverId,
        'offer': offer,
        'callId': callId,
      });
    }
  }

  void sendCallAnswer({
    required String callerId,
    required Map<String, dynamic> answer,
    required String callId,
  }) {
    if (_socket != null && _isConnected) {
      _socket!.emit('call:answer', {
        'callerId': callerId,
        'answer': answer,
        'callId': callId,
      });
    }
  }

  void sendIceCandidate({
    required String targetUserId,
    required Map<String, dynamic> candidate,
    required String callId,
  }) {
    if (_socket != null && _isConnected) {
      _socket!.emit('call:ice-candidate', {
        'targetUserId': targetUserId,
        'candidate': candidate,
        'callId': callId,
      });
    }
  }

  void endCall({
    required String targetUserId,
    required String callId,
  }) {
    if (_socket != null && _isConnected) {
      _socket!.emit('call:end', {
        'targetUserId': targetUserId,
        'callId': callId,
      });
    }
  }

  // Disconnect
  void disconnect() {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
    _isConnected = false;
    _connectionController.add(false);
  }

  // Dispose
  void dispose() {
    disconnect();
    _messageController.close();
    _messageStatusController.close();
    _typingController.close();
    _presenceController.close();
    _callController.close();
    _connectionController.close();
  }
}

// Provider
final socketServiceProvider = Provider<SocketService>((ref) {
  final storage = ref.watch(storageServiceProvider);
  final socket = SocketService(storage);
  
  ref.onDispose(() {
    socket.dispose();
  });
  
  return socket;
});

// Connection status provider
final socketConnectionProvider = StreamProvider<bool>((ref) {
  final socket = ref.watch(socketServiceProvider);
  return socket.connectionStream;
});
