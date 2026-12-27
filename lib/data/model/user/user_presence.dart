import 'package:eClassify/utils/json_helper.dart';

class UserPresence {
  const UserPresence({this.isOnline, this.lastSeen, this.lastSeenAt});

  final bool? isOnline;
  final String? lastSeen;
  final String? lastSeenAt;

  bool get showOnline => isOnline == true;

  String? get lastSeenLabel {
    if (showOnline) return null;
    final value = lastSeen?.trim();
    if (value != null && value.isNotEmpty) return value;
    final at = lastSeenAt?.trim();
    if (at != null && at.isNotEmpty) return at;
    return null;
  }

  bool get hasStatus => showOnline || lastSeenLabel != null;

  factory UserPresence.fromJson(Json? json) {
    if (json == null) return const UserPresence();
    try {
      return UserPresence(
        isOnline: _asBool(json['is_online']),
        lastSeen: _asNonEmptyString(json['last_seen']),
        lastSeenAt: _asNonEmptyString(json['last_seen_at']),
      );
    } catch (_) {
      return const UserPresence();
    }
  }

  static bool? _asBool(dynamic value) {
    if (value == null) return null;
    if (value is bool) return value;
    if (value is num) return value == 1;
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      if (normalized == '1' || normalized == 'true') return true;
      if (normalized == '0' || normalized == 'false') return false;
    }
    return null;
  }

  static String? _asNonEmptyString(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    if (text.isEmpty || text.toLowerCase() == 'null') return null;
    return text;
  }
}
