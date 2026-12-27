import 'package:eClassify/utils/constant.dart';
import 'package:eClassify/utils/hive_keys.dart';
import 'package:hive/hive.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:url_launcher/url_launcher.dart';

/// Optional Play Store rating prompt. Existing Rate Us flow stays available.
class AppReviewPrompt {
  AppReviewPrompt._();

  static const _cooldown = Duration(days: 7);

  static Box get _box => Hive.box(HiveKeys.reviewBox);

  static bool shouldShow() {
    try {
      if (_box.get(HiveKeys.reviewCompleted) == true) return false;
      final lastPrompt = _box.get(HiveKeys.reviewLastPromptAt) as String?;
      if (lastPrompt == null || lastPrompt.isEmpty) return true;
      final last = DateTime.tryParse(lastPrompt);
      if (last == null) return true;
      return DateTime.now().difference(last) >= _cooldown;
    } catch (_) {
      return false;
    }
  }

  static Future<void> markPrompted() async {
    try {
      await _box.put(
        HiveKeys.reviewLastPromptAt,
        DateTime.now().toIso8601String(),
      );
    } catch (_) {}
  }

  static Future<void> markRated() async {
    try {
      await _box.put(HiveKeys.reviewCompleted, true);
      await markPrompted();
    } catch (_) {}
  }

  static Future<void> openStoreListing() async {
    try {
      final storeLink = Constant.systemSettings.storeLink?.trim();
      if (storeLink != null && storeLink.isNotEmpty) {
        final uri = Uri.tryParse(storeLink);
        if (uri != null && await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
          return;
        }
      }

      final appStoreId = storeLink?.split('/').lastOrNull;
      await InAppReview.instance.openStoreListing(appStoreId: appStoreId);
    } catch (_) {}
  }
}
