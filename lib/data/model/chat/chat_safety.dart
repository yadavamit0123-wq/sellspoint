import 'package:eClassify/utils/json_helper.dart';

class ChatSafetySettings {
  const ChatSafetySettings({
    required this.chatEnabled,
    required this.callEnabled,
    required this.disclaimer,
  });

  final bool chatEnabled;
  final bool callEnabled;
  final String disclaimer;

  static const fallback = ChatSafetySettings(
    chatEnabled: true,
    callEnabled: true,
    disclaimer: '',
  );

  factory ChatSafetySettings.fromJson(Json json) {
    return ChatSafetySettings(
      chatEnabled: _enabled(json['chat_enabled']),
      callEnabled: _enabled(json['call_enabled']),
      disclaimer: (json['ad_disclaimer'] as String?)?.trim() ?? '',
    );
  }

  static bool _enabled(dynamic value) {
    if (value == null) return true;
    if (value is bool) return value;
    if (value is num) return value != 0;
    final text = value.toString().trim().toLowerCase();
    if (text.isEmpty) return true;
    return text != '0' && text != 'false';
  }
}

class QuickReply {
  const QuickReply({required this.id, required this.message});

  final int id;
  final String message;

  factory QuickReply.fromJson(Json json) {
    return QuickReply(
      id: json['id'] is int ? json['id'] as int : int.tryParse('${json['id']}') ?? 0,
      message: (json['message'] as String?)?.trim() ?? '',
    );
  }
}
