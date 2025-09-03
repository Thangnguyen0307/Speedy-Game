import 'package:google_mobile_ads/google_mobile_ads.dart';

class AppOpenAdManager {
  static AppOpenAd? _appOpenAd;
  static bool _isShowingAd = false;

  static void loadAd({bool showOnLoad = false}) {
    AppOpenAd.load(
      adUnitId: 'ca-app-pub-1073727146334644/3339283006',
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          print('AppOpenAd loaded ✅');
          _appOpenAd = ad;

          if (showOnLoad) {
            showAdIfAvailable();
          }
        },
        onAdFailedToLoad: (error) {
          print('AppOpenAd failed ❌: $error');
          _appOpenAd = null;
        },
      ),
    );
  }

  static void showAdIfAvailable() {
    if (_appOpenAd == null || _isShowingAd) {
      print('No ad available yet.');
      return;
    }

    _appOpenAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        print('Ad dismissed.');
        ad.dispose();
        _appOpenAd = null;
        _isShowingAd = false;
        loadAd(); // load sẵn cho lần sau
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        print('Ad failed to show: $error');
        ad.dispose();
        _appOpenAd = null;
        _isShowingAd = false;
        loadAd();
      },
    );

    _isShowingAd = true;
    _appOpenAd!.show();
    _appOpenAd = null;
  }
}
