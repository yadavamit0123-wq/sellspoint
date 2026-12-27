import 'package:eClassify/data/model/item/ad_item_type.dart';
import 'package:eClassify/data/model/item/item_model.dart';
import 'package:eClassify/ui/screens/advertisement/details/widgets/media_gallery_view/media_gallery.dart';
import 'package:eClassify/ui/screens/advertisement/details/widgets/media_gallery_view/reel_view_widget.dart';
import 'package:eClassify/ui/screens/home/widgets/favorite_button.dart';
import 'package:eClassify/ui/screens/widgets/contained_blur_image.dart';
import 'package:eClassify/ui/theme/theme.dart';
import 'package:eClassify/utils/app_icons.dart';
import 'package:eClassify/utils/constant.dart';
import 'package:eClassify/utils/extensions/extensions.dart';
import 'package:flutter/material.dart';

class MediaGalleryView extends StatefulWidget {
  const MediaGalleryView({
    required this.item,
    required this.isMyItem,
    super.key,
  });

  final ItemModel item;
  final bool isMyItem;

  @override
  State<MediaGalleryView> createState() => _MediaGalleryViewState();
}

class _MediaGalleryViewState extends State<MediaGalleryView> {
  final ValueNotifier<int> _currentIndexNotifier = ValueNotifier<int>(0);
  late final PageController _pageController;
  late final List<GalleryImages> _gallery;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _gallery = _resolveGallery(widget.item);
  }

  @override
  void dispose() {
    _currentIndexNotifier.dispose();
    _pageController.dispose();
    super.dispose();
  }

  List<GalleryImages> _resolveGallery(ItemModel item) {
    final gallery = (item.galleryImages ?? [])
        .where((image) => image.image != null && image.image!.isNotEmpty)
        .toList();
    if (gallery.isNotEmpty) return gallery;
    if (item.image != null && item.image!.isNotEmpty) {
      return [GalleryImages(image: item.image)];
    }
    return [];
  }

  int get _totalPages => _gallery.length + (widget.item.video != null ? 1 : 0);

  void _goTo(int index) {
    if (_totalPages <= 1 || !_pageController.hasClients) return;
    final target = (index + _totalPages) % _totalPages;
    _pageController.animateToPage(
      target,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final isMyItem = widget.isMyItem;
    final totalPages = _totalPages;

    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;
        final double innerWidth = width - (Constant.horizontalPadding * 2);
        final double targetHeight = innerWidth * (9 / 16);

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: targetHeight,
              child: Stack(
                children: [
                  MediaGallery(
                    gallery: _gallery,
                    video: item.video,
                    allowAutoSlider: totalPages > 1,
                    controller: _pageController,
                    onPageChanged: (index) {
                      _currentIndexNotifier.value = index;
                    },
                  ),
                  if (totalPages > 1) ...[
                    PositionedDirectional(
                      start: Constant.horizontalPadding + 8,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: _GalleryNavButton(
                          icon: AppIcons.caretLeft,
                          tooltip: 'previous'.translate(context),
                          onTap: () =>
                              _goTo(_currentIndexNotifier.value - 1),
                        ),
                      ),
                    ),
                    PositionedDirectional(
                      end: Constant.horizontalPadding + 8,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: _GalleryNavButton(
                          icon: AppIcons.caretRight,
                          tooltip: 'next'.translate(context),
                          onTap: () =>
                              _goTo(_currentIndexNotifier.value + 1),
                        ),
                      ),
                    ),
                  ],
                  PositionedDirectional(
                    end: Constant.horizontalPadding + 8,
                    top: 8,
                    child: FavoriteButton(item: item),
                  ),
                  if (item.itemType == AdItemType.videoAd)
                    PositionedDirectional(
                      end: Constant.horizontalPadding + 8,
                      bottom: 16,
                      child: ValueListenableBuilder<int>(
                        valueListenable: _currentIndexNotifier,
                        builder: (context, currentIndex, _) {
                          bool isVideoPage =
                              (item.video != null) &&
                              (currentIndex == totalPages - 1);
                          if (isVideoPage) return const SizedBox.shrink();

                          return ReelViewWidget(
                            itemId: item.id!,
                            isMyReel: isMyItem,
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
            if (totalPages > 0)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: SizedBox(
                  height: 68,
                  child: ValueListenableBuilder<int>(
                    valueListenable: _currentIndexNotifier,
                    builder: (context, currentIndex, _) {
                      return ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: totalPages,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final isVideo =
                              item.video != null && index == totalPages - 1;
                          final selected = currentIndex == index;
                          final thumbSrc = isVideo
                              ? (_gallery.isNotEmpty
                                    ? _gallery.first.image
                                    : item.image)
                              : _gallery[index].image;

                          return GestureDetector(
                            onTap: () => _goTo(index),
                            child: Container(
                              width: 68,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  width: selected ? 2 : 1,
                                  color: selected
                                      ? context.color.territoryColor
                                      : context.color.borderColor,
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    ContainedBlurImage(
                                      src: thumbSrc,
                                      radius: 8,
                                    ),
                                    if (isVideo)
                                      ColoredBox(
                                        color: Colors.black.withValues(
                                          alpha: 0.35,
                                        ),
                                        child: Icon(
                                          AppIcons.playCircleFill,
                                          color: Colors.white,
                                          size: 28,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _GalleryNavButton extends StatelessWidget {
  const _GalleryNavButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.color.territoryColor,
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: tooltip,
        visualDensity: VisualDensity.compact,
        onPressed: onTap,
        icon: Icon(icon, color: Colors.white, size: 18),
      ),
    );
  }
}
