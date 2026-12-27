import 'package:eClassify/data/model/banner/sticky_strip_banner.dart';
import 'package:eClassify/utils/api.dart';
import 'package:eClassify/utils/json_helper.dart';
import 'package:eClassify/utils/log.dart';

class StickyStripBannerRepository {
  StickyStripBannerRepository._();

  static final _instance = StickyStripBannerRepository._();

  static StickyStripBannerRepository get instance => _instance;

  Future<StickyStripBanner?> fetch() async {
    try {
      final response = await Api.get(
        url: Api.getStickyStripBannerApi,
        queryParameters: {'platform': 'app'},
      );

      final data = response['data'];
      if (data is! Json) return null;

      final banner = StickyStripBanner.fromJson(data);
      return banner.canShow ? banner : null;
    } on Exception catch (e, stack) {
      Log.error(e.toString(), e, stack);
      return null;
    }
  }
}
