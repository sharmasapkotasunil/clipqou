import 'dart:async';
import 'package:clipqou/widgets/loading_widget.dart';
import 'package:flutter/material.dart';
import 'package:clipqou/controllers/video_controller.dart';
import 'package:clipqou/services/share_intent_service.dart';
import 'package:clipqou/widgets/video_player_widget.dart';
import 'package:clipqou/widgets/empty_state_widget.dart';
import 'package:clipqou/services/remote_config_service.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:clipqou/services/ad_service.dart';
import 'package:file_picker/file_picker.dart';  // Add this import

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _linkController = TextEditingController();
  final VideoController _videoController = VideoController();
  final AdService _adService = AdService();

  StreamSubscription? _shareSub;

  @override
  void initState() {
    super.initState();

    _checkForUpdate();
    //_adService.loadInterstitial();

    _shareSub = ShareIntentService.listen((text) async {
      _linkController.text = text;
      _videoController.isLoading = true;
      setState(() {});

      await _videoController.resolveInput(text);
      setState(() {});
    });
  }

  Future<void> _pickLocalFile() async {
    FilePickerResult? result = await FilePicker.pickFiles(
      type: FileType.video,
    );

    if (result == null) return;

    final path = result.files.single.path;
    if (path == null) return;

    _videoController.videoTitle = null;
    _videoController.isLoading = true;

    setState(() {});

    await _videoController.loadLocalFile(path);

    setState(() {});
  }

  Future<void> _checkForUpdate() async {
    print("🔍 Checking for app update...");
    bool updateRequired = await RemoteConfigService.isUpdateRequired();
    print("📦 Update required: $updateRequired");

    if (!updateRequired) {
      print("✅ App is up to date");
      return;
    }

    if (!mounted) return;

    final bool useCustomUrl = RemoteConfigService.useCustomDownloadUrl();
    final String downloadUrl = useCustomUrl
        ? RemoteConfigService.getCustomDownloadUrl()
        : "https://play.google.com/store/apps/details?id=com.kusu.clipqou";

    print("🚨 Showing force update dialog — custom URL: $useCustomUrl → $downloadUrl");

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return AlertDialog(
          title: const Text("Update Required"),
          content: const Text("Please update the app to continue using it."),
          actions: [
            TextButton(
              onPressed: () async {
                final uri = Uri.parse(downloadUrl);
                print("🔗 Opening: $uri");
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              },
              child: const Text("Update"),
            ),
          ],
        );
      },
    );
  }

  Future<void> _handleSearch() async {
    _videoController.isLoading = true;
    setState(() {});

    await _videoController.resolveInput(_linkController.text);
    setState(() {});
  }

  @override
  void dispose() {
    _shareSub?.cancel();
    _videoController.dispose();
    _linkController.dispose();
    //_adService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool hasLink = _linkController.text.isNotEmpty;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _linkController,
                style: const TextStyle(color: Colors.white),
                cursorColor: Colors.white,
                onSubmitted: (_) => _handleSearch(),
                decoration: InputDecoration(
                  hintText: "Paste link/code here...",
                  hintStyle: const TextStyle(color: Colors.white54),
                  filled: true,
                  fillColor: const Color(0xFF1C1C1E),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                  suffixIcon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (hasLink)
                        IconButton(
                          icon: const Icon(Icons.clear, color: Colors.white54),
                          onPressed: () {
                            _linkController.clear();
                            setState(() {});
                          },
                        ),
                      IconButton(
                        icon: const Icon(Icons.search, color: Colors.white),
                        onPressed: _handleSearch,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),

            Expanded(
              child: _videoController.isLoading
                  ? const LoadingWidget()
                  : _videoController.isVideoLoaded
                  ? VideoPlayerWidget(
                controller: _videoController.chewieController!,
                title: _videoController.videoTitle,
                onVideoFinished: () =>
                    {
                      //_adService.showInterstitial()
                    },
              )
                  : EmptyStateWidget(
                linkNotFound: _videoController.linkNotFound,
              ),
            ),

            // ← Always visible bottom button
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: GestureDetector(
                onTap: _pickLocalFile,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1C1C1E),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.folder_open_rounded, color: Colors.white60, size: 20),
                      SizedBox(width: 10),
                      Text(
                        "Open from Gallery",
                        style: TextStyle(color: Colors.white70, fontSize: 15),
                      ),
                    ],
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