import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum SubscriptionPlan { monthly, annual }

class RevenueCatConfig {
  /// Replace these with your actual public RevenueCat API keys from https://app.revenuecat.com
  /// Google Play Public API Key (e.g. goog_...)
  static const googleApiKey = 'goog_UZnAFumdyuHKQfzdCPxPZDfMJUc';

  /// Apple StoreKit Public API Key (e.g. appl_...)
  static const appleApiKey = 'appl_sample_key_replace_with_yours';

  /// Entitlement ID configured in RevenueCat dashboard
  static const entitlementId = 'cvbuildertool_pro';

  /// Product package identifier names
  static const monthlyPackageId = '\$rc_monthly';
  static const annualPackageId = '\$rc_annual';
}

class PremiumService {
  /// Master switch for paid features. While false, the app is completely
  /// free: RevenueCat is not started, every template is unlocked, exports
  /// are unlimited and no upgrade/Pro UI is shown. Flip to true once the
  /// store products and RevenueCat keys are ready.
  static const bool enabled = false;

  static const _isPremiumKey = 'is_premium_user_v1';
  static const _activePlanKey = 'active_subscription_plan_v1';
  static const _downloadCountKey = 'user_download_count_v1';
  static const int freeDownloadLimit = 3;

  static bool _revenueCatInitialized = false;

  /// Initializes RevenueCat SDK. Safe to call on all platforms.
  static Future<void> initialize() async {
    if (!enabled || kIsWeb) return;
    try {
      final apiKey = Platform.isAndroid
          ? RevenueCatConfig.googleApiKey
          : Platform.isIOS
          ? RevenueCatConfig.appleApiKey
          : null;

      if (apiKey != null && !apiKey.contains('sample_key')) {
        await Purchases.setLogLevel(
          kDebugMode ? LogLevel.debug : LogLevel.info,
        );
        final configuration = PurchasesConfiguration(apiKey);
        await Purchases.configure(configuration);
        _revenueCatInitialized = true;
      }
    } catch (e) {
      debugPrint('RevenueCat initialization skipped or failed: $e');
    }
  }

  /// Check if user has active entitlement in RevenueCat, with fallback to local storage
  static Future<bool> isPremium() async {
    if (_revenueCatInitialized) {
      try {
        final customerInfo = await Purchases.getCustomerInfo();
        final hasEntitlement =
            customerInfo
                .entitlements
                .all[RevenueCatConfig.entitlementId]
                ?.isActive ??
            false;
        if (hasEntitlement) {
          await _persistLocalPremium(true);
          return true;
        }
      } catch (e) {
        debugPrint('RevenueCat getCustomerInfo failed: $e');
      }
    }

    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isPremiumKey) ?? false;
  }

  /// Get active subscription plan (monthly, annual, or null)
  static Future<SubscriptionPlan?> getActivePlan() async {
    final prefs = await SharedPreferences.getInstance();
    final planStr = prefs.getString(_activePlanKey);
    if (planStr == 'annual') return SubscriptionPlan.annual;
    if (planStr == 'monthly') return SubscriptionPlan.monthly;
    return null;
  }

  /// Fetch offerings from RevenueCat
  static Future<Offerings?> fetchOfferings() async {
    if (!_revenueCatInitialized) return null;
    try {
      return await Purchases.getOfferings();
    } catch (e) {
      debugPrint('RevenueCat fetchOfferings failed: $e');
      return null;
    }
  }

  /// Purchase a package via RevenueCat or simulated fallback
  static Future<bool> purchasePackage(
    Package package,
    SubscriptionPlan plan,
  ) async {
    if (_revenueCatInitialized) {
      try {
        final result = await Purchases.purchase(
          PurchaseParams.package(package),
        );
        final isPro =
            result
                .customerInfo
                .entitlements
                .all[RevenueCatConfig.entitlementId]
                ?.isActive ??
            false;
        if (isPro) {
          await setPremium(true, plan: plan);
          return true;
        }
      } catch (e) {
        debugPrint('RevenueCat purchase failed: $e');
        rethrow;
      }
    }
    // Fallback if keys are not yet configured
    await setPremium(true, plan: plan);
    return true;
  }

  /// Restore purchases
  static Future<bool> restorePurchases() async {
    if (_revenueCatInitialized) {
      try {
        final customerInfo = await Purchases.restorePurchases();
        final isPro =
            customerInfo
                .entitlements
                .all[RevenueCatConfig.entitlementId]
                ?.isActive ??
            false;
        if (isPro) {
          await setPremium(true, plan: SubscriptionPlan.annual);
          return true;
        }
      } catch (e) {
        debugPrint('RevenueCat restorePurchases failed: $e');
      }
    }
    return false;
  }

  /// Manually activate premium status
  static Future<void> setPremium(
    bool value, {
    SubscriptionPlan plan = SubscriptionPlan.annual,
  }) async {
    await _persistLocalPremium(value, plan: plan);
  }

  static Future<void> _persistLocalPremium(
    bool value, {
    SubscriptionPlan? plan,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isPremiumKey, value);
    if (value && plan != null) {
      await prefs.setString(_activePlanKey, plan.name);
    } else if (!value) {
      await prefs.remove(_activePlanKey);
    }
  }

  /// Get total downloads made so far
  static Future<int> getDownloadCount() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_downloadCountKey) ?? 0;
  }

  /// Get how many free downloads are left
  static Future<int> getRemainingFreeDownloads() async {
    final premium = await isPremium();
    if (premium) return 999999;
    final count = await getDownloadCount();
    final remaining = freeDownloadLimit - count;
    return remaining < 0 ? 0 : remaining;
  }

  /// Checks if the user can download/export
  static Future<bool> canExport({required bool isTemplatePremium}) async {
    final premium = await isPremium();
    if (premium) return true;
    if (isTemplatePremium) return false;
    final count = await getDownloadCount();
    return count < freeDownloadLimit;
  }

  /// Record a download/export action. Returns new download count.
  static Future<int> recordDownload() async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getInt(_downloadCountKey) ?? 0;
    final updated = current + 1;
    await prefs.setInt(_downloadCountKey, updated);
    return updated;
  }

  /// Reset count (useful for testing or subscription restore)
  static Future<void> resetDownloads() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_downloadCountKey);
  }
}
