import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:flutter/foundation.dart';

class EndGameAdManager {
  static final EndGameAdManager _instance = EndGameAdManager._internal();
  factory EndGameAdManager() => _instance;
  EndGameAdManager._internal();

  InterstitialAd? _interstitialAd;
  bool _isAdLoaded = false;

  void init() {
    _loadAd();
  }

  void _loadAd() {
    InterstitialAd.load(
      adUnitId: 'ca-app-pub-1073727146334644/5980924063',
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _isAdLoaded = true;
          if (kDebugMode) print('✅ Interstitial Ad Loaded');
        },
        onAdFailedToLoad: (error) {
          _isAdLoaded = false;
          if (kDebugMode) print('❌ Interstitial Ad Failed to Load: $error');
        },
      ),
    );
  }

  /// Gọi khi kết thúc game
  Future<void> onGameEnd(VoidCallback onAdClosed) async {
    if (_isAdLoaded && _interstitialAd != null) {
      _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          _loadAd(); // load lại cho lần sau
          onAdClosed(); // chỉ chuyển màn hình sau khi ad đóng
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          ad.dispose();
          _loadAd();
          onAdClosed(); // fallback cho phép đi tiếp
        },
      );

      _interstitialAd!.show();
      _interstitialAd = null;
      _isAdLoaded = false;
    } else {
      if (kDebugMode) print('⚠️ Interstitial Ad not ready yet');
      _loadAd();
      onAdClosed(); // nếu chưa có ad thì đi tiếp luôn
    }
  }
}
