import 'package:json_annotation/json_annotation.dart';
import 'user_model.dart';

part 'message_model.g.dart';

enum MessageType {
  text,
  image,
  video,
  audio,
  document,
  location,
  contact,
}

enum MessageStatus {
  sending,
  sent,
  delivered,
  read,
}

@JsonSerializable()
class MessageModel {
  @JsonKey(name: '_id')
  final String id;
  final String chatId;
  @JsonKey(name: 'senderId')
  final dynamic sender; // Can be String (ID) or UserModel (populated)
  final MessageType type;
  final String? content;
  final String? mediaUrl;
  final String? mediaType;
  final int? mediaSize;
  final String? thumbnailUrl;
  final int? duration;
  final String? encryptedContent;
  final MessageStatus status;
  final List<DeliveryInfo>? deliveredTo;
  final List<ReadInfo>? readBy;
  final String? replyTo;
  final String? forwardedFrom;
  final bool? isDeleted;
  final DateTime createdAt;
  final DateTime? updatedAt;

  // Local only fields
  final String? tempId;
  final bool? isUploading;
  final double? uploadProgress;

  MessageModel({
    required this.id,
    required this.chatId,
    required this.sender,
    required this.type,
    this.content,
    this.mediaUrl,
    this.mediaType,
    this.mediaSize,
    this.thumbnailUrl,
    this.duration,
    this.encryptedContent,
    required this.status,
    this.deliveredTo,
    this.readBy,
    this.replyTo,
    this.forwardedFrom,
    this.isDeleted,
    required this.createdAt,
    this.updatedAt,
    this.tempId,
    this.isUploading,
    this.uploadProgress,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) =>
      _$MessageModelFromJson(json);

  Map<String, dynamic> toJson() => _$MessageModelToJson(this);

  String get senderId {
    if (sender is String) return sender;
    if (sender is Map) return sender['_id'] ?? sender['id'] ?? '';
    return '';
  }

  UserModel? get senderUser {
    if (sender is Map) {
      try {
        return UserModel.fromJson(sender as Map<String, dynamic>);
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  MessageModel copyWith({
    String? id,
    String? chatId,
    dynamic sender,
    MessageType? type,
    String? content,
    String? mediaUrl,
    String? mediaType,
    int? mediaSize,
    String? thumbnailUrl,
    int? duration,
    String? encryptedContent,
    MessageStatus? status,
    List<DeliveryInfo>? deliveredTo,
    List<ReadInfo>? readBy,
    String? replyTo,
    String? forwardedFrom,
    bool? isDeleted,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? tempId,
    bool? isUploading,
    double? uploadProgress,
  }) {
    return MessageModel(
      id: id ?? this.id,
      chatId: chatId ?? this.chatId,
      sender: sender ?? this.sender,
      type: type ?? this.type,
      content: content ?? this.content,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      mediaType: mediaType ?? this.mediaType,
      mediaSize: mediaSize ?? this.mediaSize,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      duration: duration ?? this.duration,
      encryptedContent: encryptedContent ?? this.encryptedContent,
      status: status ?? this.status,
      deliveredTo: deliveredTo ?? this.deliveredTo,
      readBy: readBy ?? this.readBy,
      replyTo: replyTo ?? this.replyTo,
      forwardedFrom: forwardedFrom ?? this.forwardedFrom,
      isDeleted: isDeleted ?? this.isDeleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      tempId: tempId ?? this.tempId,
      isUploading: isUploading ?? this.isUploading,
      uploadProgress: uploadProgress ?? this.uploadProgress,
    );
  }
}

@JsonSerializable()
class DeliveryInfo {
  final String userId;
  final DateTime deliveredAt;

  DeliveryInfo({
    required this.userId,
    required this.deliveredAt,
  });

  factory DeliveryInfo.fromJson(Map<String, dynamic> json) =>
      _$DeliveryInfoFromJson(json);

  Map<String, dynamic> toJson() => _$DeliveryInfoToJson(this);
}

@JsonSerializable()
class ReadInfo {
  final String userId;
  final DateTime readAt;

  ReadInfo({
    required this.userId,
    required this.readAt,
  });

  factory ReadInfo.fromJson(Map<String, dynamic> json) =>
      _$ReadInfoFromJson(json);

  Map<String, dynamic> toJson() => _$ReadInfoToJson(this);
}
