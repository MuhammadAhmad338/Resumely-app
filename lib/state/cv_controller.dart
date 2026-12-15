import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/cv_data.dart';
import '../models/cv_template.dart';
import '../services/storage_service.dart';
import '../services/premium_service.dart';

class CvController extends ChangeNotifier {
  CvController({StorageService? storage})
    : _storage = storage ?? StorageService();

  final StorageService _storage;
  Timer? _debounce;
  CvData data = CvData.sample();
  CvTemplate template = cvTemplates.first;
  bool saving = false;
  DateTime? lastSaved;
  final List<({bool user, String text})> coachMessages = [];
  String coachDraft = '';

  // Premium state
  bool isPremium = !PremiumService.enabled;
  SubscriptionPlan? activePlan;
  int downloadCount = 0;

  int get remainingDownloads {
    if (isPremium) return 999999;
    final left = PremiumService.freeDownloadLimit - downloadCount;
    return left < 0 ? 0 : left;
  }

  bool get hasReachedDownloadLimit =>
      !isPremium && downloadCount >= PremiumService.freeDownloadLimit;

  Future<void> load() async {
    final result = await _storage.load();
    data = result.$1 ?? CvData.sample();
    template =
        cvTemplates.where((item) => item.id == result.$2).firstOrNull ??
        cvTemplates.first;

    // Load premium and download stats
    isPremium = !PremiumService.enabled || await PremiumService.isPremium();
    activePlan = await PremiumService.getActivePlan();
    downloadCount = await PremiumService.getDownloadCount();

    notifyListeners();
  }

  Future<void> refreshPremiumStatus() async {
    isPremium = !PremiumService.enabled || await PremiumService.isPremium();
    activePlan = await PremiumService.getActivePlan();
    downloadCount = await PremiumService.getDownloadCount();
    notifyListeners();
  }

  Future<void> upgradeToPremium({
    SubscriptionPlan plan = SubscriptionPlan.annual,
  }) async {
    await PremiumService.setPremium(true, plan: plan);
    isPremium = true;
    activePlan = plan;
    notifyListeners();
  }

  Future<void> recordExport() async {
    if (!isPremium) {
      downloadCount = await PremiumService.recordDownload();
      notifyListeners();
    }
  }

  void changed() {
    saving = true;
    notifyListeners();
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 550), _save);
  }

  /// Bumped whenever [data] is replaced wholesale (e.g. CV import), so
  /// editor fields that only read their initial value get rebuilt.
  int dataRevision = 0;

  void replaceData(CvData value) {
    data = value;
    dataRevision++;
    changed();
  }

  void selectTemplate(CvTemplate value) {
    template = value;
    changed();
  }

  Future<void> _save() async {
    await _storage.save(data, template.id);
    saving = false;
    lastSaved = DateTime.now();
    notifyListeners();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
