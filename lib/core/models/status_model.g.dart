// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'status_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StatusModel _$StatusModelFromJson(Map<String, dynamic> json) => StatusModel(
      id: json['_id'] as String,
      user: json['userId'],
      type: $enumDecode(_$StatusTypeEnumMap, json['type']),
      content: json['content'] as String?,
      mediaUrl: json['mediaUrl'] as String?,
      thumbnailUrl: json['thumbnailUrl'] as String?,
      backgroundColor: json['backgroundColor'] as String?,
      font: json['font'] as String?,
      viewedBy: (json['viewedBy'] as List<dynamic>?)
          ?.map((e) => StatusView.fromJson(e as Map<String, dynamic>))
          .toList(),
      expiresAt: DateTime.parse(json['expiresAt'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$StatusModelToJson(StatusModel instance) =>
    <String, dynamic>{
      '_id': instance.id,
      'userId': instance.user,
      'type': _$StatusTypeEnumMap[instance.type]!,
      'content': instance.content,
      'mediaUrl': instance.mediaUrl,
      'thumbnailUrl': instance.thumbnailUrl,
      'backgroundColor': instance.backgroundColor,
      'font': instance.font,
      'viewedBy': instance.viewedBy,
      'expiresAt': instance.expiresAt.toIso8601String(),
      'createdAt': instance.createdAt.toIso8601String(),
    };

const _$StatusTypeEnumMap = {
  StatusType.text: 'text',
  StatusType.image: 'image',
  StatusType.video: 'video',
};

StatusView _$StatusViewFromJson(Map<String, dynamic> json) => StatusView(
      userId: json['userId'] as String,
      viewedAt: DateTime.parse(json['viewedAt'] as String),
    );

Map<String, dynamic> _$StatusViewToJson(StatusView instance) =>
    <String, dynamic>{
      'userId': instance.userId,
      'viewedAt': instance.viewedAt.toIso8601String(),
    };

StatusGroup _$StatusGroupFromJson(Map<String, dynamic> json) => StatusGroup(
      user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
      statuses: (json['statuses'] as List<dynamic>)
          .map((e) => StatusModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$StatusGroupToJson(StatusGroup instance) =>
    <String, dynamic>{
      'user': instance.user,
      'statuses': instance.statuses,
    };
