import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

class FullScreenPage extends StatefulWidget {
  final VideoPlayerController controller;
  final String? title;

  const FullScreenPage({
    super.key,
    required this.controller,
    this.title,
  });

  @override
  State<FullScreenPage> createState() => _FullScreenPageState();
}

class _FullScreenPageState extends State<FullScreenPage> {
  bool _showTitle = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.immersiveSticky,
    );

    _resetTitleTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);

    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.edgeToEdge,
    );

    super.dispose();
  }

  void _resetTitleTimer() {
    _timer?.cancel();

    setState(() {
      _showTitle = true;
    });

    _timer = Timer(
      const Duration(seconds: 3),
          () {
        if (mounted) {
          setState(() {
            _showTitle = false;
          });
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: _resetTitleTimer,
        child: Stack(
          children: [
            Center(
              child: AspectRatio(
                aspectRatio:
                widget.controller.value.aspectRatio,
                child: VideoPlayer(widget.controller),
              ),
            ),

            if (widget.title != null)
              SafeArea(
                child: AnimatedOpacity(
                  opacity: _showTitle ? 1 : 0,
                  duration: const Duration(
                    milliseconds: 250,
                  ),
                  child: Padding(
                    padding:
                    const EdgeInsets.all(16),
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: Text(
                        widget.title!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight:
                          FontWeight.w500,
                          shadows: [
                            Shadow(
                              blurRadius: 6,
                              color: Colors.black,
                            ),
                          ],
                        ),
                        maxLines: 2,
                        overflow:
                        TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}