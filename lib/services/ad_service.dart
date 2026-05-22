import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdService {
  static const String _bannerAdUnitId =
      '';

  static const String _interstitialAdUnitId =
      '';

  BannerAd? bannerAd;
  bool isBannerLoaded = false;

  InterstitialAd? _interstitialAd;
  bool isInterstitialLoaded = false;

  void loadBanner({required Function onLoaded}) {
    bannerAd = BannerAd(
      adUnitId: _bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          isBannerLoaded = true;
          onLoaded();
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          isBannerLoaded = false;
        },
      ),
    )..load();
  }

  void loadInterstitial() {
    print("🔄 loadInterstitial called");
    InterstitialAd.load(
      adUnitId: _interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          print("✅ Interstitial loaded successfully");
          _interstitialAd = ad;
          isInterstitialLoaded = true;
        },
        onAdFailedToLoad: (error) {
          print("❌ Interstitial failed to load: $error");
          isInterstitialLoaded = false;
        },
      ),
    );
  }

  void showInterstitial() {
    print("🎬 showInterstitial called");

    if (!isInterstitialLoaded || _interstitialAd == null) {
      print("⚠️ Interstitial not ready — isLoaded: $isInterstitialLoaded, ad: $_interstitialAd");
      return;
    }

    _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        print("✅ Interstitial dismissed");
        ad.dispose();
        _interstitialAd = null;
        isInterstitialLoaded = false;
        loadInterstitial();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        print("❌ Interstitial failed to show: $error");
        ad.dispose();
        _interstitialAd = null;
        isInterstitialLoaded = false;
      },
    );

    print("📺 Showing interstitial...");
    _interstitialAd!.show();
  }

  void dispose() {
    bannerAd?.dispose();
    _interstitialAd?.dispose();
  }
}