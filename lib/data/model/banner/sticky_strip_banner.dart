import 'package:eClassify/app_config.dart';
import 'package:eClassify/data/model/core/category.dart';
import 'package:eClassify/utils/json_helper.dart';

class StickyStripBanner {
  const StickyStripBanner({
    required this.enabled,
    required this.image,
    required this.adType,
    this.link,
    this.categoryId,
    this.categorySlug,
    this.category,
    this.advertisementId,
    this.advertisementSlug,
  });

  final bool enabled;
  final String image;
  final String adType;
  final String? link;
  final int? categoryId;
  final String? categorySlug;
  final Category? category;
  final int? advertisementId;
  final String? advertisementSlug;

  bool get canShow => enabled && image.isNotEmpty;

  factory StickyStripBanner.fromJson(Json json) {
    final categoryJson = json['category'];
    final advertisementJson = json['advertisement'];
    Category? category;
    if (categoryJson is Json) {
      try {
        category = Category.fromJson(categoryJson);
      } catch (_) {
        category = null;
      }
    }

    return StickyStripBanner(
      enabled: _asBool(json['enabled']),
      image: _resolveImage(json['image']),
      adType: (json['ad_type'] as String?)?.trim() ?? 'only_banner',
      link: _asNonEmptyString(json['link']),
      categoryId: category?.id ?? _asInt(json['category_id']),
      categorySlug:
          _asNonEmptyString(categoryJson is Json ? categoryJson['slug'] : null) ??
          _asNonEmptyString(json['category_slug']),
      category: category,
      advertisementId:
          _asInt(json['advertisement_id']) ??
          (advertisementJson is Json ? _asInt(advertisementJson['id']) : null),
      advertisementSlug:
          _asNonEmptyString(
            advertisementJson is Json ? advertisementJson['slug'] : null,
          ) ??
          _asNonEmptyString(json['advertisement_slug']),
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

  static int? _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value.trim());
    return null;
  }

  static String? _asNonEmptyString(dynamic value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static String _resolveImage(dynamic value) {
    final image = _asNonEmptyString(value);
    if (image == null) return '';
    if (image.startsWith('http://') || image.startsWith('https://')) {
      return image;
    }
    final host = AppConfig.hostUrl;
    if (image.startsWith('/')) return '$host$image';
    return '$host/$image';
  }
}
