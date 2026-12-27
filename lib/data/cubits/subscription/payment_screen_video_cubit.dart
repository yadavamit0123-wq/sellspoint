import 'package:eClassify/data/model/subscription/payment_screen_video.dart';
import 'package:eClassify/data/repositories/payment_screen_video_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract class PaymentScreenVideoState {}

class PaymentScreenVideoInitial extends PaymentScreenVideoState {}

class PaymentScreenVideoHidden extends PaymentScreenVideoState {}

class PaymentScreenVideoVisible extends PaymentScreenVideoState {
  PaymentScreenVideoVisible(this.video);

  final PaymentScreenVideo video;
}

class PaymentScreenVideoCubit extends Cubit<PaymentScreenVideoState> {
  PaymentScreenVideoCubit() : super(PaymentScreenVideoInitial());

  Future<void> fetch() async {
    final video = await PaymentScreenVideoRepository.instance.fetch();
    if (video == null) {
      emit(PaymentScreenVideoHidden());
      return;
    }
    emit(PaymentScreenVideoVisible(video));
  }

  void hide() => emit(PaymentScreenVideoHidden());
}
