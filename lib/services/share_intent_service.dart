import 'dart:async';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

class ShareIntentService {

  static StreamSubscription<List<SharedMediaFile>> listen(
      Function(String text) onTextReceived) {

    return ReceiveSharingIntent.instance.getMediaStream().listen((files) {

      for (final file in files) {

        if (file.type == SharedMediaType.text) {
          final text = file.path.trim();

          if (text.isNotEmpty) {
            onTextReceived(text);
          }
        }
      }
    });
  }
}