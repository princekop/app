// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserModel _$UserModelFromJson(Map<String, dynamic> json) => UserModel(
      id: json['_id'] as String,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      name: json['name'] as String,
      avatar: json['avatar'] as String?,
      about: json['about'] as String?,
      publicKey: json['publicKey'] as String?,
      identityKey: json['identityKey'] as String?,
      isOnline: json['isOnline'] as bool?,
      lastSeen: json['lastSeen'] == null
          ? null
          : DateTime.parse(json['lastSeen'] as String),
      preferences: json['preferences'] == null
          ? null
          : UserPreferences.fromJson(
              json['preferences'] as Map<String, dynamic>),
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$UserModelToJson(UserModel instance) => <String, dynamic>{
      '_id': instance.id,
      'phone': instance.phone,
      'email': instance.email,
      'name': instance.name,
      'avatar': instance.avatar,
      'about': instance.about,
      'publicKey': instance.publicKey,
      'identityKey': instance.identityKey,
      'isOnline': instance.isOnline,
      'lastSeen': instance.lastSeen?.toIso8601String(),
      'preferences': instance.preferences,
      'createdAt': instance.createdAt?.toIso8601String(),
    };

UserPreferences _$UserPreferencesFromJson(Map<String, dynamic> json) =>
    UserPreferences(
      theme: json['theme'] as String?,
      wallpaper: json['wallpaper'] as String?,
      notifications: json['notifications'] as bool?,
    );

Map<String, dynamic> _$UserPreferencesToJson(UserPreferences instance) =>
    <String, dynamic>{
      'theme': instance.theme,
      'wallpaper': instance.wallpaper,
      'notifications': instance.notifications,
    };
