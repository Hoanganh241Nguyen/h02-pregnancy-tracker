/// The paywall consumes localized, store-supplied product metadata.
/// This project has no purchase SDK, configured products or paid entitlement.
/// See docs/iap-plan.md for the planned products and gating rules.
enum PremiumPeriod { monthly, yearly, lifetime }

class PremiumOffer {
  final PremiumPeriod period;
  final String productId, formattedPrice, billingSummary;

  /// Raw store price in micros (Play `priceAmountMicros`), used only to
  /// compute the yearly saving and per-month equivalent. Optional.
  final int? priceAmountMicros;

  /// ISO 4217 code from the store (Play `priceCurrencyCode`). Optional.
  final String? currencyCode;

  /// Free-trial length the store reports for this offer, if any.
  final int? freeTrialDays;
  const PremiumOffer({
    required this.period,
    required this.productId,
    required this.formattedPrice,
    required this.billingSummary,
    this.priceAmountMicros,
    this.currencyCode,
    this.freeTrialDays,
  });
}

enum PremiumResult { verified, cancelled, pending, unavailable }

/// Future billing implementations must verify purchases before returning
/// [PremiumResult.verified]. Never infer ownership from local preferences.
abstract interface class PremiumStore {
  Future<List<PremiumOffer>> loadOffers();
  Future<PremiumResult> purchase(PremiumOffer offer);
  Future<PremiumResult> restore();
}

/// Saving of the yearly plan against twelve monthly payments, in whole
/// percent, or null when the store did not supply comparable prices.
int? yearlySavingPercent(PremiumOffer? monthly, PremiumOffer? yearly) {
  final m = monthly?.priceAmountMicros, y = yearly?.priceAmountMicros;
  if (m == null || y == null || m <= 0 || y <= 0) return null;
  if (monthly!.currencyCode != yearly!.currencyCode) return null;
  final saving = (1 - y / (m * 12)) * 100;
  if (saving < 5) return null;
  return saving.floor();
}
