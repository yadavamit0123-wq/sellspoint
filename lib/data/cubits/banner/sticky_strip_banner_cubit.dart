import 'package:eClassify/data/model/banner/sticky_strip_banner.dart';
import 'package:eClassify/data/repositories/sticky_strip_banner_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract class StickyStripBannerState {}

class StickyStripBannerInitial extends StickyStripBannerState {}

class StickyStripBannerHidden extends StickyStripBannerState {}

class StickyStripBannerVisible extends StickyStripBannerState {
  StickyStripBannerVisible(this.banner);

  final StickyStripBanner banner;
}

class StickyStripBannerCubit extends Cubit<StickyStripBannerState> {
  StickyStripBannerCubit() : super(StickyStripBannerInitial());

  Future<void> fetch() async {
    final banner = await StickyStripBannerRepository.instance.fetch();
    if (banner == null) {
      emit(StickyStripBannerHidden());
      return;
    }
    emit(StickyStripBannerVisible(banner));
  }

  void hide() => emit(StickyStripBannerHidden());
}
