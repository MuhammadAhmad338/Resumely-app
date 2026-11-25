import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import '../services/premium_service.dart';
import '../state/cv_controller.dart';

class PremiumModal extends StatefulWidget {
  const PremiumModal({
    super.key,
    required this.controller,
    this.reason = PremiumModalReason.general,
  });

  final CvController controller;
  final PremiumModalReason reason;

  static Future<bool?> show(
    BuildContext context,
    CvController controller, {
    PremiumModalReason reason = PremiumModalReason.general,
  }) => showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => PremiumModal(controller: controller, reason: reason),
  );

  @override
  State<PremiumModal> createState() => _PremiumModalState();
}

enum PremiumModalReason { downloadLimit, premiumTemplate, general }

class _PremiumModalState extends State<PremiumModal> {
  SubscriptionPlan _selectedPlan = SubscriptionPlan.annual;
  bool _upgrading = false;
  bool _restoring = false;

  Package? _monthlyPackage;
  Package? _annualPackage;

  @override
  void initState() {
    super.initState();
    _loadOfferings();
  }

  Future<void> _loadOfferings() async {
    try {
      final offerings = await PremiumService.fetchOfferings();
      if (offerings != null && offerings.current != null && mounted) {
        setState(() {
          _monthlyPackage = offerings.current?.monthly;
          _annualPackage = offerings.current?.annual;
        });
      }
    } catch (e) {
      debugPrint('Failed to load offerings: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLimit = widget.reason == PremiumModalReason.downloadLimit;

    final monthlyPrice = _monthlyPackage?.storeProduct.priceString ?? '\$4.99';
    final annualPrice = _annualPackage?.storeProduct.priceString ?? '\$29.99';

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(
        top: 20,
        left: 24,
        right: 24,
        bottom: MediaQuery.paddingOf(context).bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Drag handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Crown Badge
            Center(
              child: Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFB703), Color(0xFFFB8500)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFB8500).withValues(alpha: 0.35),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Icon(
                  LucideIcons.crown,
                  color: Colors.white,
                  size: 34,
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Header Title
            Text(
              isLimit ? 'Free Download Limit Reached' : 'Unlock CV Builder Tool Pro',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 22,
              ),
            ),
            const SizedBox(height: 8),

            // Subtitle
            Text(
              isLimit
                  ? 'You have used all 3 free PDF exports. Upgrade to Pro for unlimited downloads & all premium templates.'
                  : widget.reason == PremiumModalReason.premiumTemplate
                  ? 'This exclusive template is part of CV Builder Tool Pro. Choose a plan to unlock all templates & unlimited exports.'
                  : 'Choose your plan to unlock unlimited exports, 13+ exclusive templates, and career coach.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.45,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 20),

            // Plan Selector Cards: Monthly vs Annual
            Row(
              children: [
                Expanded(
                  child: _planCard(
                    plan: SubscriptionPlan.monthly,
                    title: 'Monthly',
                    price: monthlyPrice,
                    subtitle: 'Billed monthly',
                    badge: null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _planCard(
                    plan: SubscriptionPlan.annual,
                    title: 'Annual',
                    price: annualPrice,
                    subtitle: 'Save 50% yearly',
                    badge: 'BEST VALUE',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Features Box
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF8F7FF),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFE9E5FC)),
              ),
              child: Column(
                children: [
                  _featureRow(
                    icon: LucideIcons.infinity,
                    title: 'Unlimited PDF Exports',
                    subtitle: 'Download and share as many times as you want',
                  ),
                  const Divider(height: 18, color: Color(0xFFE9E5FC)),
                  _featureRow(
                    icon: LucideIcons.sparkles,
                    title: '13 Exclusive Premium Designs',
                    subtitle: 'Access Minimal, Executive, Imperial Gold & more',
                  ),
                  const Divider(height: 18, color: Color(0xFFE9E5FC)),
                  _featureRow(
                    icon: LucideIcons.bot,
                    title: 'AI Career Coach Access',
                    subtitle: 'Real-time resume review & bullet improvement',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Upgrade Button
            SizedBox(
              height: 52,
              child: FilledButton(
                onPressed: _upgrading ? null : _upgrade,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF5B4BE7),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: _upgrading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            LucideIcons.crown,
                            size: 19,
                            color: Color(0xFFFFD166),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _selectedPlan == SubscriptionPlan.annual
                                  ? 'Start Annual Plan ($annualPrice/yr)'
                                  : 'Start Monthly Plan ($monthlyPrice/mo)',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 12),

            // Restore Purchases & Maybe Later
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton(
                  onPressed: _restoring ? null : _restore,
                  child: Text(
                    _restoring ? 'Restoring…' : 'Restore Purchases',
                    style: TextStyle(
                      color: theme.colorScheme.primary,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Text(' • ', style: TextStyle(color: Colors.grey)),
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: Text(
                    'Maybe later',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _planCard({
    required SubscriptionPlan plan,
    required String title,
    required String price,
    required String subtitle,
    String? badge,
  }) {
    final isSelected = _selectedPlan == plan;

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => setState(() => _selectedPlan = plan),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFF2EFFF) : const Color(0xFFFAFAFD),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF5B4BE7)
                : const Color(0xFFE2E0EC),
            width: isSelected ? 2.0 : 1.0,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFF5B4BE7).withValues(alpha: 0.15),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: isSelected
                            ? const Color(0xFF5B4BE7)
                            : const Color(0xFF1F1D2B),
                      ),
                    ),
                    Icon(
                      isSelected ? LucideIcons.circleCheck : LucideIcons.circle,
                      size: 19,
                      color: isSelected
                          ? const Color(0xFF5B4BE7)
                          : Colors.grey.shade400,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  price,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF19182B),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected
                        ? const Color(0xFF5B4BE7)
                        : Colors.grey.shade600,
                  ),
                ),
              ],
            ),
            if (badge != null)
              Positioned(
                top: -24,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFB703), Color(0xFFFB8500)],
                    ),
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    badge,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _featureRow({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: const Color(0xFFECE9FF),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: const Color(0xFF5B4BE7), size: 18),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: Color(0xFF1E1B39),
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _upgrade() async {
    setState(() => _upgrading = true);

    try {
      final package = _selectedPlan == SubscriptionPlan.annual
          ? _annualPackage
          : _monthlyPackage;

      if (package != null) {
        await PremiumService.purchasePackage(package, _selectedPlan);
        await widget.controller.upgradeToPremium(plan: _selectedPlan);
      } else {
        // Fallback simulation when API keys are placeholder
        await Future<void>.delayed(const Duration(milliseconds: 600));
        await widget.controller.upgradeToPremium(plan: _selectedPlan);
      }

      if (mounted) {
        setState(() => _upgrading = false);
        Navigator.pop(context, true);
        final planName = _selectedPlan == SubscriptionPlan.annual
            ? 'Annual'
            : 'Monthly';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF059669),
            behavior: SnackBarBehavior.floating,
            content: Row(
              children: [
                const Icon(LucideIcons.sparkles, color: Colors.white),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Welcome to CV Builder Tool Pro ($planName)! All features unlocked.',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _upgrading = false);
        // Don't show error if user cancelled or for platform exceptions
        final errorStr = e.toString().toLowerCase();
        if (errorStr.contains('cancelled') ||
            errorStr.contains('canceled') ||
            errorStr.contains('user cancelled')) {
          return;
        }
        // Only show error for actual failures, not expected platform exceptions
        if (!errorStr.contains('platform exception')) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              behavior: SnackBarBehavior.floating,
              content: Text('Purchase not completed: $e'),
            ),
          );
        }
      }
    }
  }

  Future<void> _restore() async {
    setState(() => _restoring = true);
    try {
      final restored = await PremiumService.restorePurchases();
      if (!mounted) return;
      setState(() => _restoring = false);
      if (restored) {
        await widget.controller.refreshPremiumStatus();
        if (!mounted) return;
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Color(0xFF059669),
            behavior: SnackBarBehavior.floating,
            content: Text('Purchases restored successfully!'),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text('No active subscriptions found to restore.'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _restoring = false);
        // Don't show error if user cancelled or for platform exceptions
        final errorStr = e.toString().toLowerCase();
        if (errorStr.contains('cancelled') ||
            errorStr.contains('canceled') ||
            errorStr.contains('user cancelled')) {
          return;
        }
        // Only show error for actual failures, not expected platform exceptions
        if (!errorStr.contains('platform exception')) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              behavior: SnackBarBehavior.floating,
              content: Text('Restore failed: $e'),
            ),
          );
        }
      }
    }
  }
}
