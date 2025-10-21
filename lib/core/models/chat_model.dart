import 'package:json_annotation/json_annotation.dart';
import 'user_model.dart';
import 'message_model.dart';

part 'chat_model.g.dart';

enum ChatType {
  private,
  group,
}

@JsonSerializable()
class ChatModel {
  @JsonKey(name: '_id')
  final String id;
  final ChatType type;
  final List<dynamic> participants; // Can be String or UserModel
  final String? name; // For groups
  final String? avatar; // For groups
  final String? description;
  final List<String>? admins;
  final String? createdBy;
  @JsonKey(name: 'lastMessage')
  final dynamic lastMsg; // Can be String or MessageModel
  final DateTime? lastMessageAt;
  final Map<String, int>? unreadCount;
  final DateTime? createdAt;

  // Local computed fields
  final int? localUnreadCount;

  ChatModel({
    required this.id,
    required this.type,
    required this.participants,
    this.name,
    this.avatar,
    this.description,
    this.admins,
    this.createdBy,
    this.lastMsg,
    this.lastMessageAt,
    this.unreadCount,
    this.createdAt,
    this.localUnreadCount,
  });

  factory ChatModel.fromJson(Map<String, dynamic> json) =>
      _$ChatModelFromJson(json);

  Map<String, dynamic> toJson() => _$ChatModelToJson(this);

  List<UserModel> get participantUsers {
    return participants
        .where((p) => p is Map)
        .map((p) {
          try {
            return UserModel.fromJson(p as Map<String, dynamic>);
          } catch (e) {
            return null;
          }
        })
        .whereType<UserModel>()
        .toList();
  }

  MessageModel? get lastMessage {
    if (lastMsg is Map) {
      try {
        return MessageModel.fromJson(lastMsg as Map<String, dynamic>);
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  UserModel? getOtherUser(String currentUserId) {
    if (type == ChatType.private) {
      final users = participantUsers;
      return users.firstWhere(
        (user) => user.id != currentUserId,
        orElse: () => users.isNotEmpty ? users.first : null as UserModel,
      );
    }
    return null;
  }

  String getDisplayName(String currentUserId) {
    if (type == ChatType.group) {
      return name ?? 'Unnamed Group';
    }
    final otherUser = getOtherUser(currentUserId);
    return otherUser?.name ?? 'Unknown User';
  }

  String? getDisplayAvatar(String currentUserId) {
    if (type == ChatType.group) {
      return avatar;
    }
    final otherUser = getOtherUser(currentUserId);
    return otherUser?.avatar;
  }

  bool? getOnlineStatus(String currentUserId) {
    if (type == ChatType.private) {
      final otherUser = getOtherUser(currentUserId);
      return otherUser?.isOnline;
    }
    return null;
  }

  ChatModel copyWith({
    String? id,
    ChatType? type,
    List<dynamic>? participants,
    String? name,
    String? avatar,
    String? description,
    List<String>? admins,
    String? createdBy,
    dynamic lastMsg,
    DateTime? lastMessageAt,
    Map<String, int>? unreadCount,
    DateTime? createdAt,
    int? localUnreadCount,
  }) {
    return ChatModel(
      id: id ?? this.id,
      type: type ?? this.type,
      participants: participants ?? this.participants,
      name: name ?? this.name,
      avatar: avatar ?? this.avatar,
      description: description ?? this.description,
      admins: admins ?? this.admins,
      createdBy: createdBy ?? this.createdBy,
      lastMsg: lastMsg ?? this.lastMsg,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      unreadCount: unreadCount ?? this.unreadCount,
      createdAt: createdAt ?? this.createdAt,
      localUnreadCount: localUnreadCount ?? this.localUnreadCount,
    );
  }
}
