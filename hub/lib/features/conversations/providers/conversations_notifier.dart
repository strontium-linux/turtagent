import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:turtagent_hub/core/data/models/chat_types.dart';
import 'package:turtagent_hub/core/data/models/database_types.dart';
import 'package:http/http.dart' as http;

class _ConversationsNotifier extends AsyncNotifier<Conversations> {
  @override
  Future<Conversations> build() async {
    return await _getConversations(List.empty());
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => getHistory(10));
  }

  Future<Conversations> getHistory(int amountToLoad) async {
    return await _getConversations(state.value ?? List.empty());
  }

  // Function is redundant - part of old legacy codebase but just keep it here
  Future<void> addHistory(ConversationItem item) async {
    final currentHistory = state.valueOrNull ?? [];
    state = await AsyncValue.guard(() async {
      return await _upsertConversation(item, currentHistory);
    });
  }

  Future<void> updateConversation(ConversationItem item) async {
    final currentHistory = state.valueOrNull ?? [];
    state = await AsyncValue.guard(() async {
      return await _upsertConversation(item, currentHistory);
    });
  }

  Future<List<ConversationItem>> _upsertConversation(
    ConversationItem item,
    List<ConversationItem> currentHistory,
  ) async {
    final url = Uri.parse('http://localhost:8080/conversations/add');
    final headers = {'Content-Type': 'application/json'};
    final body = jsonEncode(item.toJson());

    final response = await http.post(url, headers: headers, body: body);

    if (response.statusCode == 200 || response.statusCode == 201) {
      debugPrint('Successfully updated conversation.');
    } else {
      debugPrint('Failed to update conversation: ${response.body}');
      return currentHistory;
    }

    final updatedHistory = (jsonDecode(response.body) as List<dynamic>).map((
      h,
    ) {
      debugPrint('Item: $h');
      return ConversationItem.fromJson(h);
    }).toList();

    return updatedHistory;
  }

  Future<List<ConversationItem>> _getConversations(
    List<ConversationItem> currentHistory,
  ) async {
    final url = Uri.parse('http://localhost:8080/conversations/get');
    final headers = {'Content-Type': 'application/json'};

    final response = await http.get(url, headers: headers);

    if (response.statusCode == 200) {
      debugPrint('Successfully fetched conversations: ${response.body}');
    } else {
      debugPrint('Failed to fetch conversations.');
      return currentHistory;
    }

    final updatedHistory = (jsonDecode(response.body) as List<dynamic>).map((
      h,
    ) {
      debugPrint('Item: $h');
      return ConversationItem.fromJson(h);
    }).toList();

    return updatedHistory;
  }

  Future<List<ConversationItem>> _removeConversation(
    ConversationItem item,
    List<ConversationItem> currentHistory,
  ) async {
    final url = Uri.parse('http://localhost:8080/conversations/delete');
    final headers = {'Content-Type': 'application/json'};
    final body = jsonEncode(item.toJson());

    final response = await http.delete(url, headers: headers, body: body);

    if (response.statusCode == 200) {
      debugPrint('Successfully deleted conversation.');
    } else {
      debugPrint('Failed to delete conversation.');
      return currentHistory;
    }

    final updatedHistory = (jsonDecode(response.body) as List<dynamic>).map((
      h,
    ) {
      return ConversationItem.fromJson(h);
    }).toList();

    return updatedHistory;
  }

  Future<void> deleteConversation(ConversationItem item) async {
    final currentHistory = state.valueOrNull ?? [];
    state = await AsyncValue.guard(() async {
      return await _removeConversation(item, currentHistory);
    });
  }
}

final conversationsProvider =
    AsyncNotifierProvider<_ConversationsNotifier, Conversations>(() {
      return _ConversationsNotifier();
    });
