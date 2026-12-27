import 'package:eClassify/app_config.dart';
import 'package:eClassify/utils/json_helper.dart';

class PaymentScreenVideo {
  const PaymentScreenVideo({
    required this.enabled,
    required this.videoUrl,
    required this.orientation,
  });

  final bool enabled;
  final String videoUrl;
  final String orientation;

  bool get canShow => enabled && videoUrl.isNotEmpty;

  bool get isPortrait => orientation == 'portrait';

  factory PaymentScreenVideo.fromJson(Json json) {
    return PaymentScreenVideo(
      enabled: _asBool(json['enabled']),
      videoUrl: _resolveUrl(json['video_url']),
      orientation: _asOrientation(json['orientation']),
    );
  }

  static bool _asBool(dynamic value) {
    if (value == true || value == 1) return true;
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      return normalized == '1' || normalized == 'true';
    }
    return false;
  }

  static String _asOrientation(dynamic value) {
    if (value is! String) return 'landscape';
    final normalized = value.trim().toLowerCase();
    return normalized == 'portrait' ? 'portrait' : 'landscape';
  }

  static String _resolveUrl(dynamic value) {
    if (value is! String) return '';
    final url = value.trim();
    if (url.isEmpty) return '';
    if (url.startsWith('http://') || url.startsWith('https://')) return url;
    final host = AppConfig.hostUrl;
    if (url.startsWith('/')) return '$host$url';
    return '$host/$url';
  }
}
