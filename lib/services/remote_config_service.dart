import 'dart:developer';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:package_info_plus/package_info_plus.dart';

class RemoteConfigService {

  static Future<bool> isUpdateRequired() async {

    final remoteConfig = FirebaseRemoteConfig.instance;

    await remoteConfig.setConfigSettings(
      RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 10),
        minimumFetchInterval: Duration.zero,
      ),
    );

    await remoteConfig.fetchAndActivate();

    int minVersion = remoteConfig.getInt("min_required_version");

    final packageInfo = await PackageInfo.fromPlatform();
    int currentVersion = int.parse(packageInfo.buildNumber);

    log("📡 Remote min_required_version: $minVersion");
    log("📱 Current app buildNumber: $currentVersion");

    return currentVersion < minVersion;
  }

  static bool useCustomDownloadUrl() {
    return FirebaseRemoteConfig.instance.getBool("use_custom_download_url");
  }

  static String getOldVersion() {
    return FirebaseRemoteConfig.instance
        .getString("old_version");
  }

  static String getCustomDownloadUrl() {
    return FirebaseRemoteConfig.instance.getString("custom_download_url");
  }

  static String getDomain() {
    return FirebaseRemoteConfig.instance.getString("domain");
  }
}