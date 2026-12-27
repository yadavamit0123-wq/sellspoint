import 'package:eClassify/data/cubits/subscription/payment_screen_video_cubit.dart';
import 'package:eClassify/data/model/subscription/payment_screen_video.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:video_player/video_player.dart';

class PaymentScreenVideoPlayer extends StatefulWidget {
  const PaymentScreenVideoPlayer({required this.video, super.key});

  final PaymentScreenVideo video;

  @override
  State<PaymentScreenVideoPlayer> createState() =>
      _PaymentScreenVideoPlayerState();
}

class _PaymentScreenVideoPlayerState extends State<PaymentScreenVideoPlayer> {
  VideoPlayerController? _controller;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    final uri = Uri.tryParse(widget.video.videoUrl);
    if (uri == null) {
      _hideVideo();
      return;
    }

    final controller = VideoPlayerController.networkUrl(uri);
    _controller = controller;
    try {
      await controller.initialize();
      if (!mounted) return;
      await controller.setLooping(true);
      await controller.play();
      if (!controller.value.isPlaying) {
        await controller.setVolume(0);
        await controller.play();
      }
      if (mounted) setState(() {});
    } catch (_) {
      _hideVideo();
    }
  }

  void _hideVideo() {
    if (_failed) return;
    _failed = true;
    if (mounted) {
      context.read<PaymentScreenVideoCubit>().hide();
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
    if (_failed || controller == null || !controller.value.isInitialized) {
      return const SizedBox.shrink();
    }

    final isPortrait = widget.video.isPortrait;
    final aspectRatio = isPortrait ? 9 / 16 : 16 / 9;
    final maxHeight = MediaQuery.sizeOf(context).height * (isPortrait ? 0.42 : 0.28);

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: AspectRatio(
          aspectRatio: aspectRatio,
          child: FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: controller.value.size.width,
              height: controller.value.size.height,
              child: VideoPlayer(controller),
            ),
          ),
        ),
      ),
    );
  }
}
