import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:hostel_360/services/ad_service.dart';
import 'package:material_ui/material_ui.dart';

/// Non-intrusive 320x50 small banner ad slot. Collapses cleanly when
/// offline or in widget tests so it never disturbs app layout.
class AdBannerWidget extends StatefulWidget {
  const AdBannerWidget({
    super.key,
    required this.slot,
    this.padding = const EdgeInsets.symmetric(vertical: 6),
  });

  final AdBannerSlot slot;
  final EdgeInsetsGeometry padding;

  @override
  State<AdBannerWidget> createState() => _AdBannerWidgetState();
}

class _AdBannerWidgetState extends State<AdBannerWidget> {
  BannerAd? _bannerAd;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadBanner();
  }

  Future<void> _loadBanner() async {
    if (!AdService.adsEnabled || !AdService.isSupportedPlatform) return;
    await AdService.init();
    if (!mounted) return;
    try {
      final ad = BannerAd(
        adUnitId: AdService.bannerUnitId(widget.slot),
        size: AdSize.banner,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (ad) {
            if (!mounted) {
              ad.dispose();
              return;
            }
            setState(() => _loaded = true);
          },
          onAdFailedToLoad: (ad, _) {
            ad.dispose();
          },
        ),
      );
      _bannerAd = ad;
      ad.load();
    } on MissingPluginException {
      // Safe no-op in unit tests.
    } catch (_) {
      // Safe no-op offline.
    }
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!AdService.adsEnabled || !_loaded || _bannerAd == null) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: widget.padding,
      child: Center(
        child: SizedBox(
          width: _bannerAd!.size.width.toDouble(),
          height: _bannerAd!.size.height.toDouble(),
          child: AdWidget(ad: _bannerAd!),
        ),
      ),
    );
  }
}
