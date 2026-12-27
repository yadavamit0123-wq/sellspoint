import 'package:eClassify/data/model/subscription/payment_screen_video.dart';
import 'package:eClassify/utils/api.dart';
import 'package:eClassify/utils/json_helper.dart';
import 'package:eClassify/utils/log.dart';

class PaymentScreenVideoRepository {
  PaymentScreenVideoRepository._();

  static final _instance = PaymentScreenVideoRepository._();

  static PaymentScreenVideoRepository get instance => _instance;

  Future<PaymentScreenVideo?> fetch() async {
    try {
      final response = await Api.get(url: Api.getPaymentScreenVideoApi);
      final data = response['data'];
      if (data is! Json) return null;

      final video = PaymentScreenVideo.fromJson(data);
      return video.canShow ? video : null;
    } on Exception catch (e, stack) {
      Log.error(e.toString(), e, stack);
      return null;
    }
  }
}
