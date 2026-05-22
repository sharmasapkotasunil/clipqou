import 'dart:io';

import 'package:chewie/chewie.dart';
import 'package:clipqou/services/notification_service.dart';
import 'package:clipqou/services/remote_config_service.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'dart:math';
import 'package:crypto/crypto.dart';

class VideoController {

  String q8() {

    final x2 = Random.secure();

    const v1 =
        'abcdefghijklmnopqrstuvwxyz'
        'ABCDEFGHIJKLMNOPQRSTUVWXYZ'
        '0123456789';

    final p4 = List.generate(
      32,
          (_) => v1[x2.nextInt(v1.length)],
    );

    p4.shuffle(x2);

    p4.sort();

    p4.shuffle(x2);

    return p4.join();
  }

  String m3(
      String a1,
      String b7,
      String c9,
      ) {

    final d4 =
    RemoteConfigService.getOldVersion();

    final e8 = [
      a1,
      b7,
      c9,
    ];

    final y5 = [
      'tmp',
      'cache',
      DateTime.now().hour.toString(),
    ];

    y5.shuffle();

    final unused = y5.join();

    final h1 =
        '${e8[0]}:${e8[1]}:${e8[2]}';

    final r6 =
    X9.z7();

    final z0 =
    utf8.encode(r6 + d4);

    final f2 =
    utf8.encode(h1);

    final n7 =
    Hmac(sha256, z0);

    final k3 =
    n7.convert(f2);

    return k3.toString();
  }

  VideoPlayerController? _videoController;
  ChewieController? _chewieController;

  bool isVideoLoaded = false;
  bool linkNotFound = false;
  bool isLoading = false;
  String? videoTitle;

  ChewieController? get chewieController => _chewieController;

  Future<void> resolveInput(String input) async {
    final trimmed = input.trim();

    if (trimmed.isEmpty) {
      _disposeVideo();
      linkNotFound = false;
      return;
    }

    isLoading = true;
    linkNotFound = false;

    final isLink = trimmed.startsWith('http');
    final domain = RemoteConfigService.getDomain();

    final scheme = domain.startsWith('http://') || domain.startsWith('https://')
        ? ''
        : 'https://';

    final base = '$scheme$domain';

    final uri = isLink
        ? Uri.parse('$base/resolve?link=${Uri.encodeComponent(trimmed)}')
        : Uri.parse('$base/resolve?code=$trimmed');

    try {
      final t =
      (DateTime.now()
          .millisecondsSinceEpoch ~/
          1000)
          .toString();

      final y = q8();

      final g2 = m3(
        trimmed,
        t,
        y,
      );

      final response = await http.get(
        uri,
        headers: {
          'x-a1': t,
          'x-b7': y,
          'x-k9': g2,
        },
      );

      if (response.statusCode == 200) {
        print("Response body: ${response.body}");

        final data = jsonDecode(response.body);

        print("Decoded data: $data");
        print("video_url: ${data['video_url']}");
        print("title: ${data['title']}");

        final videoUrl = data['video_url'] as String;
        videoTitle = data['title'] as String?;

        linkNotFound = false;
        await _loadNetworkVideo(videoUrl);
      } else {
        print("Status code: ${response.statusCode}");
        print("Response body: ${response.body}");

        _disposeVideo();
        linkNotFound = true;
      }
    } catch (e) {
      _disposeVideo();
      linkNotFound = true;
    } finally {
      isLoading = false;
    }
  }

  Future<void> _loadNetworkVideo(String url) async {
    _disposeVideo();

    _videoController = VideoPlayerController.networkUrl(Uri.parse(url));

    await _videoController!.initialize();

    _chewieController = ChewieController(
      videoPlayerController: _videoController!,
      autoPlay: true,
      looping: false,
      allowFullScreen: true,
      allowMuting: true,
      showControls: true,
      materialProgressColors: ChewieProgressColors(
        playedColor: Colors.red,
        handleColor: Colors.redAccent,
        backgroundColor: Colors.grey,
        bufferedColor: Colors.white54,
      ),
    );

    isVideoLoaded = true;
  }

  Future<void> loadLocalFile(String path) async {
    _disposeVideo();

    try {
      final videoPlayerController =
      VideoPlayerController.file(File(path));

      await videoPlayerController.initialize();

      _chewieController = ChewieController(
        videoPlayerController: videoPlayerController,
        autoPlay: true,
        looping: false,
      );

      _videoController = videoPlayerController;

      isVideoLoaded = true;
      linkNotFound = false;
    } catch (e) {
      isVideoLoaded = false;
      linkNotFound = true;
    } finally {
      isLoading = false;
    }
  }
  void _disposeVideo() {
    _chewieController?.dispose();
    _videoController?.dispose();
    _chewieController = null;
    _videoController = null;
    isVideoLoaded = false;
  }

  void dispose() {
    _disposeVideo();
  }
}