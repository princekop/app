// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChatModel _$ChatModelFromJson(Map<String, dynamic> json) => ChatModel(
      id: json['_id'] as String,
      type: $enumDecode(_$ChatTypeEnumMap, json['type']),
      participants: json['participants'] as List<dynamic>,
      name: json['name'] as String?,
      avatar: json['avatar'] as String?,
      description: json['description'] as String?,
      admins:
          (json['admins'] as List<dynamic>?)?.map((e) => e as String).toList(),
      createdBy: json['createdBy'] as String?,
      lastMsg: json['lastMessage'],
      lastMessageAt: json['lastMessageAt'] == null
          ? null
          : DateTime.parse(json['lastMessageAt'] as String),
      unreadCount: (json['unreadCount'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, (e as num).toInt()),
      ),
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
      localUnreadCount: (json['localUnreadCount'] as num?)?.toInt(),
    );

Map<String, dynamic> _$ChatModelToJson(ChatModel instance) => <String, dynamic>{
      '_id': instance.id,
      'type': _$ChatTypeEnumMap[instance.type]!,
      'participants': instance.participants,
      'name': instance.name,
      'avatar': instance.avatar,
      'description': instance.description,
      'admins': instance.admins,
      'createdBy': instance.createdBy,
      'lastMessage': instance.lastMsg,
      'lastMessageAt': instance.lastMessageAt?.toIso8601String(),
      'unreadCount': instance.unreadCount,
      'createdAt': instance.createdAt?.toIso8601String(),
      'localUnreadCount': instance.localUnreadCount,
    };

const _$ChatTypeEnumMap = {
  ChatType.private: 'private',
  ChatType.group: 'group',
};
