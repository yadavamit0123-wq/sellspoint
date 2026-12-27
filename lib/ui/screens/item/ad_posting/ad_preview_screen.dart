import 'package:eClassify/data/model/custom_field/file_resource.dart';
import 'package:eClassify/data/model/item/ad_posting_data.dart';
import 'package:eClassify/data/model/item/product_video.dart';
import 'package:eClassify/ui/screens/widgets/custom_image.dart';
import 'package:eClassify/ui/theme/theme_colors.dart';
import 'package:eClassify/ui/theme/theme_extensions.dart';
import 'package:eClassify/utils/constant.dart';
import 'package:eClassify/utils/extensions/extensions.dart';
import 'package:eClassify/utils/extensions/lib/currency_formatter.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class AdPreviewScreen extends StatelessWidget {
  const AdPreviewScreen({required this.data, super.key});

  final AdPostingData data;

  static Future<bool> show(BuildContext context, AdPostingData data) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => AdPreviewScreen(data: data)),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final images = data.images ?? const <FileResource>[];
    final video = data.productVideo;
    final reel = data.videoAd;
    final thumbnail = data.thumbnail;

    return Scaffold(
      appBar: AppBar(title: Text('adPreview'.translate(context))),
      bottomNavigationBar: SafeArea(
        minimum: Constant.safeAreaMinimumPadding,
        child: Padding(
          padding: Constant.appContentPadding,
          child: Row(
            spacing: 12,
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text('edit'.translate(context)),
                ),
              ),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: () => Navigator.of(context).pop(true),
                  child: Text('submit'.translate(context)),
                ),
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        padding: Constant.appContentPadding,
        children: [
          if (images.isNotEmpty) ...[
            Text('images'.translate(context), style: context.titleSmall),
            const SizedBox(height: 8),
            SizedBox(
              height: 120,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: images.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  return CustomImage(
                    src: images[index].filePath,
                    size: const Size.square(120),
                    radius: 12,
                    fit: BoxFit.cover,
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (thumbnail != null) ...[
            CustomImage(
              src: thumbnail.filePath,
              size: const Size(double.infinity, 180),
              radius: 12,
              fit: BoxFit.cover,
            ),
            const SizedBox(height: 16),
          ],
          if (video != null) ...[
            Text('productVideo'.translate(context), style: context.titleSmall),
            const SizedBox(height: 8),
            _PreviewVideo(video: video),
            const SizedBox(height: 16),
          ],
          if (reel != null && video == null) ...[
            Text('videoAd'.translate(context), style: context.titleSmall),
            const SizedBox(height: 8),
            _PreviewFileVideo(path: reel.filePath),
            const SizedBox(height: 16),
          ],
          _PreviewRow(
            label: 'adTitle'.translate(context),
            value: data.basicDetails?.title ?? '',
          ),
          _PreviewRow(
            label: 'price'.translate(context),
            value: _priceLabel(data.basicDetails?.price),
          ),
          _PreviewRow(
            label: 'category'.translate(context),
            value: data.category?.name.localized ?? '',
          ),
          _PreviewRow(
            label: 'location'.translate(context),
            value: data.location?.localizedPath ?? '',
          ),
        ],
      ),
    );
  }

  String _priceLabel(ListingValue? price) {
    if (price is Price) {
      final amount = double.tryParse(price.price);
      if (amount != null) return amount.currencyFormat(price.currency);
      return price.price;
    }
    if (price is Salary) {
      return '${price.minSalary} - ${price.maxSalary}';
    }
    return '';
  }
}

class _PreviewRow extends StatelessWidget {
  const _PreviewRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    if (value.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: context.labelMedium.withColor(context.mutedColor),
          ),
          const SizedBox(height: 4),
          Text(value, style: context.titleSmall),
        ],
      ),
    );
  }
}

class _PreviewVideo extends StatelessWidget {
  const _PreviewVideo({required this.video});

  final ProductVideo video;

  @override
  Widget build(BuildContext context) {
    if (video.type == ProductVideoType.custom) {
      return _PreviewFileVideo(path: video.videoSource.filePath);
    }
    return Text(video.videoSource.filePath, style: context.bodyMedium);
  }
}

class _PreviewFileVideo extends StatefulWidget {
  const _PreviewFileVideo({required this.path});

  final String path;

  @override
  State<_PreviewFileVideo> createState() => _PreviewFileVideoState();
}

class _PreviewFileVideoState extends State<_PreviewFileVideo> {
  VideoPlayerController? _controller;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      final uri = Uri.tryParse(widget.path);
      final controller = uri != null &&
              (uri.isScheme('http') || uri.isScheme('https'))
          ? VideoPlayerController.networkUrl(uri)
          : VideoPlayerController.file(
              (FileResource.fromPath(widget.path) as LocalFileResource).file,
            );
      _controller = controller;
      await controller.initialize();
      if (mounted) setState(() {});
    } catch (_) {
      _controller?.dispose();
      _controller = null;
      if (mounted) setState(() {});
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return Text(widget.path, style: context.bodyMedium);
    }
    return AspectRatio(
      aspectRatio: controller.value.aspectRatio == 0
          ? 16 / 9
          : controller.value.aspectRatio,
      child: VideoPlayer(controller),
    );
  }
}
