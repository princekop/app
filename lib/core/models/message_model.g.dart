// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MessageModel _$MessageModelFromJson(Map<String, dynamic> json) => MessageModel(
      id: json['_id'] as String,
      chatId: json['chatId'] as String,
      sender: json['senderId'],
      type: $enumDecode(_$MessageTypeEnumMap, json['type']),
      content: json['content'] as String?,
      mediaUrl: json['mediaUrl'] as String?,
      mediaType: json['mediaType'] as String?,
      mediaSize: (json['mediaSize'] as num?)?.toInt(),
      thumbnailUrl: json['thumbnailUrl'] as String?,
      duration: (json['duration'] as num?)?.toInt(),
      encryptedContent: json['encryptedContent'] as String?,
      status: $enumDecode(_$MessageStatusEnumMap, json['status']),
      deliveredTo: (json['deliveredTo'] as List<dynamic>?)
          ?.map((e) => DeliveryInfo.fromJson(e as Map<String, dynamic>))
          .toList(),
      readBy: (json['readBy'] as List<dynamic>?)
          ?.map((e) => ReadInfo.fromJson(e as Map<String, dynamic>))
          .toList(),
      replyTo: json['replyTo'] as String?,
      forwardedFrom: json['forwardedFrom'] as String?,
      isDeleted: json['isDeleted'] as bool?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
      tempId: json['tempId'] as String?,
      isUploading: json['isUploading'] as bool?,
      uploadProgress: (json['uploadProgress'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$MessageModelToJson(MessageModel instance) =>
    <String, dynamic>{
      '_id': instance.id,
      'chatId': instance.chatId,
      'senderId': instance.sender,
      'type': _$MessageTypeEnumMap[instance.type]!,
      'content': instance.content,
      'mediaUrl': instance.mediaUrl,
      'mediaType': instance.mediaType,
      'mediaSize': instance.mediaSize,
      'thumbnailUrl': instance.thumbnailUrl,
      'duration': instance.duration,
      'encryptedContent': instance.encryptedContent,
      'status': _$MessageStatusEnumMap[instance.status]!,
      'deliveredTo': instance.deliveredTo,
      'readBy': instance.readBy,
      'replyTo': instance.replyTo,
      'forwardedFrom': instance.forwardedFrom,
      'isDeleted': instance.isDeleted,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
      'tempId': instance.tempId,
      'isUploading': instance.isUploading,
      'uploadProgress': instance.uploadProgress,
    };

const _$MessageTypeEnumMap = {
  MessageType.text: 'text',
  MessageType.image: 'image',
  MessageType.video: 'video',
  MessageType.audio: 'audio',
  MessageType.document: 'document',
  MessageType.location: 'location',
  MessageType.contact: 'contact',
};

const _$MessageStatusEnumMap = {
  MessageStatus.sending: 'sending',
  MessageStatus.sent: 'sent',
  MessageStatus.delivered: 'delivered',
  MessageStatus.read: 'read',
};

DeliveryInfo _$DeliveryInfoFromJson(Map<String, dynamic> json) => DeliveryInfo(
      userId: json['userId'] as String,
      deliveredAt: DateTime.parse(json['deliveredAt'] as String),
    );

Map<String, dynamic> _$DeliveryInfoToJson(DeliveryInfo instance) =>
    <String, dynamic>{
      'userId': instance.userId,
      'deliveredAt': instance.deliveredAt.toIso8601String(),
    };

ReadInfo _$ReadInfoFromJson(Map<String, dynamic> json) => ReadInfo(
      userId: json['userId'] as String,
      readAt: DateTime.parse(json['readAt'] as String),
    );

Map<String, dynamic> _$ReadInfoToJson(ReadInfo instance) => <String, dynamic>{
      'userId': instance.userId,
      'readAt': instance.readAt.toIso8601String(),
    };
