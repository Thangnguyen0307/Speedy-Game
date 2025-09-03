import 'package:google_mobile_ads/google_mobile_ads.dart';

class RewardedAdManager {
  static RewardedAd? _rewardedAd;

  static void loadAd({required Function onLoaded}) {
    RewardedAd.load(
      adUnitId: 'ca-app-pub-1073727146334644/9768959981', // ID reward thật
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (RewardedAd ad) {
          _rewardedAd = ad;
          onLoaded();
        },
        onAdFailedToLoad: (LoadAdError error) {
          print('RewardedAd failed to load: $error');
        },
      ),
    );
  }

  static void showAd({
    required Function(num amount, String type) onRewarded,
    required Function onDismissed,
  }) {
    if (_rewardedAd == null) {
      print('Ad not ready yet');
      return;
    }

    _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (RewardedAd ad) {
        ad.dispose();
        _rewardedAd = null;
        onDismissed();
      },
      onAdFailedToShowFullScreenContent: (RewardedAd ad, AdError error) {
        ad.dispose();
        _rewardedAd = null;
        onDismissed();
      },
    );

    _rewardedAd!.show(
      onUserEarnedReward: (AdWithoutView ad, RewardItem rewardItem) {
        onRewarded(rewardItem.amount, rewardItem.type);
      },
    );
    _rewardedAd = null;
  }
}
