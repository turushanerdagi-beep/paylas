import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Google AdMob alt banner.
/// Geliştirme kurulumlarında Google'ın DENEME reklamı gösterilir (kendi reklamımıza tıklamak hesabı riske atar).
/// Mağaza derlemesinde gerçek reklam için: --dart-define=REKLAM_CANLI=1
class Reklam {
  static const _canli = bool.fromEnvironment('REKLAM_CANLI');
  static const _gercekBannerAndroid = 'ca-app-pub-9728080042458042/8740301969';
  static const _gercekBannerIos = 'ca-app-pub-9728080042458042/7434194813';
  static const _denemeBannerAndroid = 'ca-app-pub-3940256099942544/6300978111';
  static const _denemeBannerIos = 'ca-app-pub-3940256099942544/2934735716';
  static String get bannerKimligi {
    final ios = Platform.isIOS;
    if (_canli) return ios ? _gercekBannerIos : _gercekBannerAndroid;
    return ios ? _denemeBannerIos : _denemeBannerAndroid;
  }

  static Future<void> baslat() async {
    try {
      // Yalnızca genel izleyiciye uygun (G) reklamlar: yetişkin içerik, kumar ve bahis gösterilmez.
      await MobileAds.instance
          .updateRequestConfiguration(RequestConfiguration(maxAdContentRating: MaxAdContentRating.g));
      await MobileAds.instance.initialize();
    } catch (_) {}
  }
}

/// İnternet yoksa ya da reklam gelmezse yer kaplamaz.
class ReklamSeridi extends StatefulWidget {
  const ReklamSeridi({super.key});

  @override
  State<ReklamSeridi> createState() => _ReklamSeridiState();
}

class _ReklamSeridiState extends State<ReklamSeridi> {
  BannerAd? _reklam;
  bool _hazir = false;

  @override
  void initState() {
    super.initState();
    try {
      _reklam = BannerAd(
        adUnitId: Reklam.bannerKimligi,
        size: AdSize.banner,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (_) {
            if (mounted) setState(() => _hazir = true);
          },
          onAdFailedToLoad: (ad, _) {
            ad.dispose();
            if (mounted) setState(() => _reklam = null);
          },
        ),
      )..load();
    } catch (_) {
      _reklam = null;
    }
  }

  @override
  void dispose() {
    _reklam?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = _reklam;
    if (r == null || !_hazir) return const SizedBox.shrink();
    return SizedBox(
      width: r.size.width.toDouble(),
      height: r.size.height.toDouble(),
      child: AdWidget(ad: r),
    );
  }
}
