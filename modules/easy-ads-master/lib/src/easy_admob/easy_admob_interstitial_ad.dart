import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../easy_ad_base.dart' show EasyAdBase;
import '../easy_ads.dart';
import '../enums/ad_network.dart';
import '../enums/ad_unit_type.dart';

class EasyAdmobInterstitialAd extends EasyAdBase {
  final AdRequest _adRequest;
  final bool _immersiveModeEnabled;

  EasyAdmobInterstitialAd(
    super.adUnitId,
    this._adRequest,
    this._immersiveModeEnabled, {
    String? adIdName,
  }) : super(adIdName: adIdName);

  InterstitialAd? _interstitialAd;
  bool _isAdLoaded = false;
  bool _isAdLoading = false;
  bool _isAdLoadedFailed = false;
  bool _isDisposed = false;

  @override
  AdNetwork get adNetwork => AdNetwork.admob;

  @override
  AdUnitType get adUnitType => AdUnitType.interstitial;

  @override
  bool get isAdLoaded => _isAdLoaded;

  @override
  bool get isAdLoading => _isAdLoading;

  @override
  bool get isAdLoadedFailed => _isAdLoadedFailed;

  @override
  void dispose() {
    _isDisposed = true;
    _isAdLoaded = false;
    _isAdLoading = false;
    _isAdLoadedFailed = false;
    _interstitialAd?.dispose();
    _interstitialAd = null;
  }

  @override
  Future<void> load() async {
    if (_isAdLoaded || _isDisposed) return;
    _isAdLoading = true;

    final ready = await EasyAds.instance.waitForInitialized();
    if (_isDisposed) {
      _isAdLoading = false;
      return;
    }
    if (!ready) {
      _isAdLoaded = false;
      _isAdLoading = false;
      _isAdLoadedFailed = true;
      onAdFailedToLoad?.call(
          adNetwork, adUnitType, null, 'MobileAds SDK not initialized');
      return;
    }

    try {
      await InterstitialAd.load(
          adUnitId: adUnitId,
          request: _adRequest,
          adLoadCallback: InterstitialAdLoadCallback(
            onAdLoaded: (InterstitialAd ad) {
              _interstitialAd = ad;
              _interstitialAd?.onPaidEvent =
                  (ad, valueMicros, precision, currencyCode) {
                onPaidEvent?.call(
                  adNetwork,
                  adUnitType,
                  ad,
                  valueMicros,
                  precision,
                  currencyCode,
                );
              };
              _isAdLoaded = true;
              _isAdLoading = false;
              _isAdLoadedFailed = false;
              onAdLoaded?.call(adNetwork, adUnitType, ad);
            },
            onAdFailedToLoad: (LoadAdError error) {
              _interstitialAd = null;
              _isAdLoaded = false;
              _isAdLoading = false;
              _isAdLoadedFailed = true;
              onAdFailedToLoad?.call(
                  adNetwork, adUnitType, error, error.toString());
            },
          ));
    } catch (e) {
      _interstitialAd = null;
      _isAdLoaded = false;
      _isAdLoading = false;
      _isAdLoadedFailed = true;
      onAdFailedToLoad?.call(adNetwork, adUnitType, null, e.toString());
    }
  }

  @override
  show() {
    final ad = _interstitialAd;
    if (ad == null) return;

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (InterstitialAd ad) {
        onAdShowed?.call(adNetwork, adUnitType, ad);
      },
      onAdDismissedFullScreenContent: (InterstitialAd ad) {
        onAdDismissed?.call(adNetwork, adUnitType, ad);

        ad.dispose();
        // load();
      },
      onAdFailedToShowFullScreenContent: (InterstitialAd ad, AdError error) {
        onAdFailedToShow?.call(adNetwork, adUnitType, ad, error.toString());

        ad.dispose();
        // load();
      },
      onAdImpression: (InterstitialAd ad) {
        onLogAdImpression?.call(adNetwork, adUnitType, ad, '', 0.0, adIdName: adIdName);
      },
    );
    ad.setImmersiveMode(_immersiveModeEnabled);
    ad.show();
    _interstitialAd = null;
    _isAdLoaded = false;
  }
}
