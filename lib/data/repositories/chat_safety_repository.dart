import 'package:eClassify/data/model/chat/chat_safety.dart';
import 'package:eClassify/data/model/safety_tips_model.dart';
import 'package:eClassify/utils/api.dart';
import 'package:eClassify/utils/json_helper.dart';
import 'package:eClassify/utils/log.dart';

class ChatSafetyRepository {
  ChatSafetyRepository._();

  static final instance = ChatSafetyRepository._();

  ChatSafetySettings? _settings;

  Future<ChatSafetySettings> settings() async {
    if (_settings != null) return _settings!;
    try {
      final response = await Api.get(url: Api.getChatSafetySettingsApi);
      final data = response['data'];
      _settings = data is Json
          ? ChatSafetySettings.fromJson(data)
          : ChatSafetySettings.fallback;
    } on Exception catch (e, stack) {
      Log.error(e.toString(), e, stack);
      _settings = ChatSafetySettings.fallback;
    }
    return _settings!;
  }

  Future<List<String>> safeDealTips() async {
    try {
      final response = await Api.get(url: Api.getSafeDealTipsApi);
      return _tips(response['data']);
    } on Exception catch (e, stack) {
      Log.error(e.toString(), e, stack);
      return const [];
    }
  }

  Future<List<QuickReply>> quickReplies() async {
    try {
      final response = await Api.get(url: Api.getChatQuickRepliesApi);
      return JsonHelper.parseList(
        response['data'] as List?,
        QuickReply.fromJson,
      ).where((reply) => reply.message.isNotEmpty).toList();
    } on Exception catch (e, stack) {
      Log.error(e.toString(), e, stack);
      return const [];
    }
  }

  Future<void> markDelivered({required int itemOfferId}) async {
    try {
      await Api.post(
        url: Api.markMessagesDeliveredApi,
        parameter: {Api.itemOfferId: itemOfferId},
      );
    } on Exception catch (e, stack) {
      Log.error(e.toString(), e, stack);
    }
  }

  Future<void> reportUser({
    required int reportedUserId,
    int? reasonId,
    String? message,
  }) async {
    await Api.post(
      url: Api.addUserReportApi,
      parameter: {
        'reported_user_id': reportedUserId,
        Api.reportReasonId: ?reasonId,
        Api.otherMessage: ?message,
      },
    );
  }

  Future<String?> askChat(String message) async {
    try {
      final response = await Api.post(
        url: Api.geminiChat,
        parameter: {'message': message},
      );
      final data = response['data'];
      if (data is String && data.trim().isNotEmpty) return data.trim();
      if (data is Json) {
        final reply = data['reply'] ?? data['message'] ?? data['response'];
        if (reply is String && reply.trim().isNotEmpty) return reply.trim();
      }
      final top = response['message'];
      if (top is String && top.trim().isNotEmpty) return top.trim();
      return null;
    } on Exception catch (e, stack) {
      Log.error(e.toString(), e, stack);
      return null;
    }
  }

  List<String> _tips(dynamic data) {
    if (data is! List) return const [];
    return data
        .map((item) {
          if (item is! Json) return '';
          return (item['translated_name'] ?? item['description'] ?? '')
              .toString()
              .trim();
        })
        .where((tip) => tip.isNotEmpty)
        .toList();
  }
}
