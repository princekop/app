import 'package:json_annotation/json_annotation.dart';
import 'user_model.dart';

part 'status_model.g.dart';

enum StatusType {
  text,
  image,
  video,
}

@JsonSerializable()
class StatusModel {
  @JsonKey(name: '_id')
  final String id;
  @JsonKey(name: 'userId')
  final dynamic user; // Can be String or UserModel
  final StatusType type;
  final String? content;
  final String? mediaUrl;
  final String? thumbnailUrl;
  final String? backgroundColor;
  final String? font;
  final List<StatusView>? viewedBy;
  final DateTime expiresAt;
  final DateTime createdAt;

  StatusModel({
    required this.id,
    required this.user,
    required this.type,
    this.content,
    this.mediaUrl,
    this.thumbnailUrl,
    this.backgroundColor,
    this.font,
    this.viewedBy,
    required this.expiresAt,
    required this.createdAt,
  });

  factory StatusModel.fromJson(Map<String, dynamic> json) =>
      _$StatusModelFromJson(json);

  Map<String, dynamic> toJson() => _$StatusModelToJson(this);

  String get userId {
    if (user is String) return user;
    if (user is Map) return user['_id'] ?? user['id'] ?? '';
    return '';
  }

  UserModel? get userModel {
    if (user is Map) {
      try {
        return UserModel.fromJson(user as Map<String, dynamic>);
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  bool isExpired() {
    return DateTime.now().isAfter(expiresAt);
  }

  int get viewCount => viewedBy?.length ?? 0;
}

@JsonSerializable()
class StatusView {
  final String userId;
  final DateTime viewedAt;

  StatusView({
    required this.userId,
    required this.viewedAt,
  });

  factory StatusView.fromJson(Map<String, dynamic> json) =>
      _$StatusViewFromJson(json);

  Map<String, dynamic> toJson() => _$StatusViewToJson(this);
}

@JsonSerializable()
class StatusGroup {
  final UserModel user;
  final List<StatusModel> statuses;

  StatusGroup({
    required this.user,
    required this.statuses,
  });

  factory StatusGroup.fromJson(Map<String, dynamic> json) =>
      _$StatusGroupFromJson(json);

  Map<String, dynamic> toJson() => _$StatusGroupToJson(this);

  bool get hasUnviewed => statuses.any((s) => 
    s.viewedBy?.any((v) => v.userId == 'currentUserId') != true
  );

  StatusModel get latestStatus => statuses.first;
}
