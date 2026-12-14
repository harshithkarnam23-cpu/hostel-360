import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// 9 small banner ad slots + 1 big rewarded ad slot (10 ads total).
enum AdBannerSlot {
  home,
  messMenu,
  messToken,
  laundry,
  laundryHistory,
  leave,
  attendance,
  profile,
  notifications,
}

abstract final class AdService {
  static Future<void>? _initFuture;
  static RewardedAd? _tokenRewardedAd;
  static bool _loadingRewarded = false;

  static bool get isSupportedPlatform =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  /// Master switch: set to `true` when ready to re-enable ads.
  static const bool adsEnabled = true;

  /// Set to `false` before uploading to Google Play to serve live ads.
  static const bool useTestAds = false;

  static String get _bannerUnitId {
    if (useTestAds) {
      return defaultTargetPlatform == TargetPlatform.iOS
          ? 'ca-app-pub-3940256099942544/2934735716'
          : 'ca-app-pub-3940256099942544/6300978111';
    }
    return defaultTargetPlatform == TargetPlatform.iOS
        ? 'ca-app-pub-8426778114756597/6293664653'
        : 'ca-app-pub-8426778114756597/6064715319';
  }

  static String get _rewardedUnitId {
    if (useTestAds) {
      return defaultTargetPlatform == TargetPlatform.iOS
          ? 'ca-app-pub-3940256099942544/1712485313'
          : 'ca-app-pub-3940256099942544/5224354917';
    }
    return defaultTargetPlatform == TargetPlatform.iOS
        ? 'ca-app-pub-8426778114756597/8624314521'
        : 'ca-app-pub-8426778114756597/3438551978';
  }

  /// Production AdMob Banner Ad Unit ID across all 9 banner slots.
  static String bannerUnitId(AdBannerSlot slot) {
    return switch (slot) {
      AdBannerSlot.home => _bannerUnitId,
      AdBannerSlot.messMenu => _bannerUnitId,
      AdBannerSlot.messToken => _bannerUnitId,
      AdBannerSlot.laundry => _bannerUnitId,
      AdBannerSlot.laundryHistory => _bannerUnitId,
      AdBannerSlot.leave => _bannerUnitId,
      AdBannerSlot.attendance => _bannerUnitId,
      AdBannerSlot.profile => _bannerUnitId,
      AdBannerSlot.notifications => _bannerUnitId,
    };
  }

  /// 10th Ad: Production AdMob Rewarded Ad Unit ID for Mess QR Token generation.
  static String get tokenRewardedUnitId => _rewardedUnitId;

  static Future<void> init() {
    if (!adsEnabled || !isSupportedPlatform) return Future.value();
    return _initFuture ??= _doInit();
  }

  static Future<void> _doInit() async {
    try {
      await MobileAds.instance.initialize();
      preloadTokenRewardedAd();
    } on MissingPluginException {
      // Safe no-op in unit tests.
    } catch (_) {
      // Ignore initialization errors so app stays usable offline.
    }
  }

  static void preloadTokenRewardedAd() {
    if (!adsEnabled ||
        !isSupportedPlatform ||
        _loadingRewarded ||
        _tokenRewardedAd != null) {
      return;
    }
    _loadingRewarded = true;
    try {
      RewardedAd.load(
        adUnitId: tokenRewardedUnitId,
        request: const AdRequest(),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (ad) {
            _loadingRewarded = false;
            _tokenRewardedAd = ad;
          },
          onAdFailedToLoad: (_) {
            _loadingRewarded = false;
            _tokenRewardedAd = null;
          },
        ),
      );
    } catch (_) {
      _loadingRewarded = false;
    }
  }

  /// Shows the big Rewarded Ad before generating the Mess QR Token.
  /// Calls [onEarned] once the ad reward is earned (or falls back cleanly
  /// when offline / in unit tests so students are never blocked).
  /// Calls [onCancelled] if the user dismisses the ad before earning the reward.
  static Future<void> showTokenRewardedAd({
    required VoidCallback onEarned,
    VoidCallback? onCancelled,
  }) async {
    if (!adsEnabled || !isSupportedPlatform) {
      onEarned();
      return;
    }

    final ad = _tokenRewardedAd;
    _tokenRewardedAd = null;
    if (ad != null) {
      var rewarded = false;
      ad.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (a) {
          a.dispose();
          preloadTokenRewardedAd();
          if (rewarded) {
            onEarned();
          } else {
            onCancelled?.call();
          }
        },
        onAdFailedToShowFullScreenContent: (a, _) {
          a.dispose();
          preloadTokenRewardedAd();
          onEarned();
        },
      );
      try {
        await ad.show(
          onUserEarnedReward: (_, _) {
            rewarded = true;
          },
        );
      } catch (_) {
        preloadTokenRewardedAd();
        onEarned();
      }
      return;
    }

    // Load on-demand if not preloaded yet, with clean fallback on failure.
    try {
      await RewardedAd.load(
        adUnitId: tokenRewardedUnitId,
        request: const AdRequest(),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (loaded) {
            var rewarded = false;
            loaded.fullScreenContentCallback = FullScreenContentCallback(
              onAdDismissedFullScreenContent: (a) {
                a.dispose();
                preloadTokenRewardedAd();
                if (rewarded) {
                  onEarned();
                } else {
                  onCancelled?.call();
                }
              },
              onAdFailedToShowFullScreenContent: (a, _) {
                a.dispose();
                preloadTokenRewardedAd();
                onEarned();
              },
            );
            try {
              loaded.show(
                onUserEarnedReward: (_, _) {
                  rewarded = true;
                },
              );
            } catch (_) {
              onEarned();
            }
          },
          onAdFailedToLoad: (_) {
            onEarned();
          },
        ),
      );
    } catch (_) {
      onEarned();
    }
  }
}
