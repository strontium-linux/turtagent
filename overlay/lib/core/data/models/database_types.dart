import 'package:json_annotation/json_annotation.dart';
part 'database_types.g.dart';

@JsonSerializable()
class ConversationItem {
  String id;
  String title;
  List<ChatMessage> history;
  DateTime lastUpdated;

  ConversationItem({
    required this.id,
    required this.title,
    required this.history,
    required this.lastUpdated,
  });

  factory ConversationItem.fromJson(Map<String, dynamic> json) =>
      _$ConversationItemFromJson(json);

  Map<String, dynamic> toJson() => _$ConversationItemToJson(this);
}

@JsonSerializable()
class ChatMessage {
  final AssistantMessage assistant;
  final String user;

  ChatMessage({required this.assistant, required this.user});

  factory ChatMessage.fromJson(Map<String, dynamic> json) =>
      _$ChatMessageFromJson(json);

  Map<String, dynamic> toJson() => _$ChatMessageToJson(this);
}

@JsonSerializable()
class AssistantMessage {
  bool isThinking;
  String text;

  AssistantMessage({required this.isThinking, required this.text});

  factory AssistantMessage.fromJson(Map<String, dynamic> json) =>
      _$AssistantMessageFromJson(json);

  Map<String, dynamic> toJson() => _$AssistantMessageToJson(this);
}
