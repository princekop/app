import 'package:json_annotation/json_annotation.dart';
import 'user_model.dart';

part 'call_model.g.dart';

enum CallType {
  audio,
  video,
}

enum CallStatus {
  initiated,
  ringing,
  answered,
  declined,
  missed,
  ended,
  failed,
}

@JsonSerializable()
class CallModel {
  @JsonKey(name: '_id')
  final String id;
  @JsonKey(name: 'callerId')
  final dynamic caller; // Can be String or UserModel
  @JsonKey(name: 'receiverId')
  final dynamic receiver; // Can be String or UserModel
  final CallType type;
  final CallStatus status;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final int? duration; // in seconds
  final List<IceServer>? iceServers;
  final DateTime createdAt;

  CallModel({
    required this.id,
    required this.caller,
    required this.receiver,
    required this.type,
    required this.status,
    this.startedAt,
    this.endedAt,
    this.duration,
    this.iceServers,
    required this.createdAt,
  });

  factory CallModel.fromJson(Map<String, dynamic> json) =>
      _$CallModelFromJson(json);

  Map<String, dynamic> toJson() => _$CallModelToJson(this);

  String get callerId {
    if (caller is String) return caller;
    if (caller is Map) return caller['_id'] ?? caller['id'] ?? '';
    return '';
  }

  String get receiverId {
    if (receiver is String) return receiver;
    if (receiver is Map) return receiver['_id'] ?? receiver['id'] ?? '';
    return '';
  }

  UserModel? get callerUser {
    if (caller is Map) {
      try {
        return UserModel.fromJson(caller as Map<String, dynamic>);
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  UserModel? get receiverUser {
    if (receiver is Map) {
      try {
        return UserModel.fromJson(receiver as Map<String, dynamic>);
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  String get formattedDuration {
    if (duration == null) return '00:00';
    final hours = duration! ~/ 3600;
    final minutes = (duration! % 3600) ~/ 60;
    final seconds = duration! % 60;
    
    if (hours > 0) {
      return '$hours:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}

@JsonSerializable()
class IceServer {
  final List<String> urls;
  final String? username;
  final String? credential;

  IceServer({
    required this.urls,
    this.username,
    this.credential,
  });

  factory IceServer.fromJson(Map<String, dynamic> json) =>
      _$IceServerFromJson(json);

  Map<String, dynamic> toJson() => _$IceServerToJson(this);
}
