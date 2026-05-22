import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';

class VideoPlayerWidget extends StatefulWidget {
  final ChewieController controller;
  final VoidCallback? onVideoFinished;
  final String? title;

  const VideoPlayerWidget({
    super.key,
    required this.controller,
    this.onVideoFinished,
    this.title,
  });

  @override
  State<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  @override
  void initState() {
    super.initState();
    widget.controller.videoPlayerController.addListener(_onVideoListener);
  }

  void _onVideoListener() {
    final controller = widget.controller.videoPlayerController;
    final isFinished = controller.value.position >= controller.value.duration
        && controller.value.duration > Duration.zero
        && !controller.value.isPlaying;

    if (isFinished) {
      widget.onVideoFinished?.call();
      controller.removeListener(_onVideoListener);
    }
  }

  @override
  void dispose() {
    widget.controller.videoPlayerController.removeListener(_onVideoListener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AspectRatio(
              aspectRatio: 4 / 3,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Chewie(controller: widget.controller),
              ),
            ),

            if (widget.title != null)
              Padding(
                padding: const EdgeInsets.only(
                  top: 6,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    widget.title!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}