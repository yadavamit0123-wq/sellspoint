import 'package:eClassify/data/model/item/product_video.dart';
import 'package:eClassify/ui/screens/widgets/loading_indicator.dart';
import 'package:flutter/material.dart';
import 'package:omni_video_player/omni_video_player.dart';

class VideoPlayerWidget extends StatefulWidget {
  const VideoPlayerWidget({
    required this.videoUrl,
    required this.type,
    this.isFullScreen = false,
    this.autoPlay = false,
    this.muted = false,
    this.preview = false,
    super.key,
  });

  final String videoUrl;
  final ProductVideoType type;
  final bool isFullScreen;
  final bool autoPlay;
  final bool muted;
  final bool preview;

  @override
  State<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => !widget.preview;

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final uri = Uri.tryParse(widget.videoUrl);
    if (uri == null) {
      return const Center(child: Text('Invalid Video URL'));
    }

    final videoSource = switch (widget.type) {
      ProductVideoType.youtube => VideoSourceConfiguration.youtube(
        // Remove query parameters and any fragments as the regex
        // used by OmniPlayer to extract the video id is not able to handle them
        videoUrl: Uri(host: uri.host, scheme: uri.scheme, path: uri.path),
      ),
      ProductVideoType.vimeo => VideoSourceConfiguration.vimeo(
        videoId: uri.pathSegments.isNotEmpty ? uri.pathSegments.last : '',
      ),
      ProductVideoType.otherLink => VideoSourceConfiguration.network(
        videoUrl: uri,
      ),
      ProductVideoType.custom => VideoSourceConfiguration.network(
        videoUrl: uri,
      ),
    }.copyWith(
      autoPlay: widget.autoPlay,
      autoMuteOnStart: widget.muted,
    );

    return OmniVideoPlayer(
      configuration: VideoPlayerConfiguration(
        videoSourceConfiguration: videoSource,
        playerUIVisibilityOptions: widget.preview
            ? const PlayerUIVisibilityOptions(
                showSeekBar: false,
                showCurrentTime: false,
                showDurationTime: false,
                showRemainingTime: false,
                showLiveIndicator: false,
                showReplayButton: false,
                showVideoBottomControlsBar: false,
                showFullScreenButton: false,
                showMuteUnMuteButton: false,
                showPlayPauseReplayButton: false,
                showSwitchVideoQuality: false,
                enableForwardGesture: false,
                enableBackwardGesture: false,
                showThumbnailAtStart: false,
              )
            : const PlayerUIVisibilityOptions(
                showBottomControlsBarOnPause: true,
              ),
        customPlayerWidgets: CustomPlayerWidgets(
          loadingWidget: LoadingIndicator(),
        ),
      ),
      callbacks: VideoPlayerCallbacks(),
    );
  }
}
