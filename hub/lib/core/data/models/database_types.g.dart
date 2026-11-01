// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database_types.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ConversationItem _$ConversationItemFromJson(Map<String, dynamic> json) =>
    ConversationItem(
      id: json['id'] as String,
      title: json['title'] as String,
      history: (json['history'] as List<dynamic>)
          .map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
          .toList(),
      lastUpdated: DateTime.parse(json['lastUpdated'] as String),
    );

Map<String, dynamic> _$ConversationItemToJson(ConversationItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'history': instance.history,
      'lastUpdated': instance.lastUpdated.toIso8601String(),
    };

ChatMessage _$ChatMessageFromJson(Map<String, dynamic> json) => ChatMessage(
  assistant: AssistantMessage.fromJson(
    json['assistant'] as Map<String, dynamic>,
  ),
  user: json['user'] as String,
);

Map<String, dynamic> _$ChatMessageToJson(ChatMessage instance) =>
    <String, dynamic>{'assistant': instance.assistant, 'user': instance.user};

AssistantMessage _$AssistantMessageFromJson(Map<String, dynamic> json) =>
    AssistantMessage(
      isThinking: json['isThinking'] as bool,
      text: json['text'] as String,
    );

Map<String, dynamic> _$AssistantMessageToJson(AssistantMessage instance) =>
    <String, dynamic>{'isThinking': instance.isThinking, 'text': instance.text};
