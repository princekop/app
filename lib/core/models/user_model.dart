import 'package:json_annotation/json_annotation.dart';

part 'user_model.g.dart';

@JsonSerializable()
class UserModel {
  @JsonKey(name: '_id')
  final String id;
  final String? phone;
  final String? email;
  final String name;
  final String? avatar;
  final String? about;
  final String? publicKey;
  final String? identityKey;
  final bool? isOnline;
  final DateTime? lastSeen;
  final UserPreferences? preferences;
  final DateTime? createdAt;

  UserModel({
    required this.id,
    this.phone,
    this.email,
    required this.name,
    this.avatar,
    this.about,
    this.publicKey,
    this.identityKey,
    this.isOnline,
    this.lastSeen,
    this.preferences,
    this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserModelToJson(this);

  UserModel copyWith({
    String? id,
    String? phone,
    String? email,
    String? name,
    String? avatar,
    String? about,
    String? publicKey,
    String? identityKey,
    bool? isOnline,
    DateTime? lastSeen,
    UserPreferences? preferences,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      name: name ?? this.name,
      avatar: avatar ?? this.avatar,
      about: about ?? this.about,
      publicKey: publicKey ?? this.publicKey,
      identityKey: identityKey ?? this.identityKey,
      isOnline: isOnline ?? this.isOnline,
      lastSeen: lastSeen ?? this.lastSeen,
      preferences: preferences ?? this.preferences,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

@JsonSerializable()
class UserPreferences {
  final String? theme;
  final String? wallpaper;
  final bool? notifications;

  UserPreferences({
    this.theme,
    this.wallpaper,
    this.notifications,
  });

  factory UserPreferences.fromJson(Map<String, dynamic> json) =>
      _$UserPreferencesFromJson(json);

  Map<String, dynamic> toJson() => _$UserPreferencesToJson(this);
}
