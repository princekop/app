// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'call_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CallModel _$CallModelFromJson(Map<String, dynamic> json) => CallModel(
      id: json['_id'] as String,
      caller: json['callerId'],
      receiver: json['receiverId'],
      type: $enumDecode(_$CallTypeEnumMap, json['type']),
      status: $enumDecode(_$CallStatusEnumMap, json['status']),
      startedAt: json['startedAt'] == null
          ? null
          : DateTime.parse(json['startedAt'] as String),
      endedAt: json['endedAt'] == null
          ? null
          : DateTime.parse(json['endedAt'] as String),
      duration: (json['duration'] as num?)?.toInt(),
      iceServers: (json['iceServers'] as List<dynamic>?)
          ?.map((e) => IceServer.fromJson(e as Map<String, dynamic>))
          .toList(),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$CallModelToJson(CallModel instance) => <String, dynamic>{
      '_id': instance.id,
      'callerId': instance.caller,
      'receiverId': instance.receiver,
      'type': _$CallTypeEnumMap[instance.type]!,
      'status': _$CallStatusEnumMap[instance.status]!,
      'startedAt': instance.startedAt?.toIso8601String(),
      'endedAt': instance.endedAt?.toIso8601String(),
      'duration': instance.duration,
      'iceServers': instance.iceServers,
      'createdAt': instance.createdAt.toIso8601String(),
    };

const _$CallTypeEnumMap = {
  CallType.audio: 'audio',
  CallType.video: 'video',
};

const _$CallStatusEnumMap = {
  CallStatus.initiated: 'initiated',
  CallStatus.ringing: 'ringing',
  CallStatus.answered: 'answered',
  CallStatus.declined: 'declined',
  CallStatus.missed: 'missed',
  CallStatus.ended: 'ended',
  CallStatus.failed: 'failed',
};

IceServer _$IceServerFromJson(Map<String, dynamic> json) => IceServer(
      urls: (json['urls'] as List<dynamic>).map((e) => e as String).toList(),
      username: json['username'] as String?,
      credential: json['credential'] as String?,
    );

Map<String, dynamic> _$IceServerToJson(IceServer instance) => <String, dynamic>{
      'urls': instance.urls,
      'username': instance.username,
      'credential': instance.credential,
    };
