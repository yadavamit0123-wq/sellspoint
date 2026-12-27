import 'dart:async';

import 'package:eClassify/data/model/item/item_model.dart';
import 'package:eClassify/ui/screens/advertisement/details/widgets/media_gallery_view/video_player_widget.dart';
import 'package:eClassify/ui/screens/widgets/contained_blur_image.dart';
import 'package:eClassify/utils/app_icons.dart';
import 'package:flutter/material.dart';

/// Listing thumbnail: muted video preview when [item.video] exists,
/// otherwise an image slider for multi-image ads, otherwise the main image.
class ListingMediaPreview extends StatelessWidget {
  const ListingMediaPreview({
    required this.item,
    required this.size,
    this.radius = 12,
    super.key,
  });

  final ItemModel item;
  final Size size;
  final double radius;

  List<String> get _images {
    final gallery = (item.galleryImages ?? [])
        .map((image) => image.image)
        .whereType<String>()
        .where((image) => image.isNotEmpty)
        .toList();
    if (gallery.isNotEmpty) return gallery;
    if (item.image != null && item.image!.isNotEmpty) return [item.image!];
    return const [];
  }

  @override
  Widget build(BuildContext context) {
    final video = item.video;
    final videoUrl = video?.videoSource.filePath ?? '';
    if (video != null && videoUrl.isNotEmpty) {
      return SizedBox(
        width: size.width,
        height: size.height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ContainedBlurImage(
              src: item.image ?? (_images.isNotEmpty ? _images.first : ''),
              size: size,
              radius: radius,
              adaptive: true,
            ),
            IgnorePointer(
              child: VideoPlayerWidget(
                videoUrl: videoUrl,
                type: video.type,
                autoPlay: true,
                muted: true,
                preview: true,
              ),
            ),
            const PositionedDirectional(
              start: 8,
              bottom: 8,
              child: _PreviewBadge(),
            ),
          ],
        ),
      );
    }

    if (_images.length > 1) {
      return SizedBox(
        width: size.width,
        height: size.height,
        child: _ListingImageSlider(
          images: _images,
          size: size,
          radius: radius,
        ),
      );
    }

    return ContainedBlurImage(
      src: _images.isNotEmpty ? _images.first : (item.image ?? ''),
      size: size,
      radius: radius,
      adaptive: true,
    );
  }
}

class _ListingImageSlider extends StatefulWidget {
  const _ListingImageSlider({
    required this.images,
    required this.size,
    required this.radius,
  });

  final List<String> images;
  final Size size;
  final double radius;

  @override
  State<_ListingImageSlider> createState() => _ListingImageSliderState();
}

class _ListingImageSliderState extends State<_ListingImageSlider> {
  late final PageController _controller;
  Timer? _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || widget.images.length <= 1) return;
      final next = (_index + 1) % widget.images.length;
      _controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      controller: _controller,
      itemCount: widget.images.length,
      onPageChanged: (index) => _index = index,
      itemBuilder: (context, index) {
        return ContainedBlurImage(
          src: widget.images[index],
          size: widget.size,
          radius: widget.radius,
          adaptive: true,
        );
      },
    );
  }
}

class _PreviewBadge extends StatelessWidget {
  const _PreviewBadge();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Padding(
        padding: EdgeInsets.all(4),
        child: Icon(AppIcons.playFill, color: Colors.white, size: 14),
      ),
    );
  }
}
