import 'package:eClassify/data/model/item/publish_spot.dart';
import 'package:eClassify/utils/api.dart';
import 'package:eClassify/utils/json_helper.dart';
import 'package:eClassify/utils/log.dart';

class PublishSpotRepository {
  PublishSpotRepository._();

  static final instance = PublishSpotRepository._();

  Future<List<PublishSpot>> fetch() async {
    try {
      final response = await Api.get(url: Api.getPublishSpotsApi);
      return JsonHelper.parseList(
        response['data'] as List?,
        PublishSpot.fromJson,
      ).where((spot) => spot.key.isNotEmpty).toList();
    } on Exception catch (e, stack) {
      Log.error(e.toString(), e, stack);
      return const [];
    }
  }
}
