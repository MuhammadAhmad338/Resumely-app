import 'dart:async';
import '../models/cv_data.dart';
import '../models/cv_template.dart';
import 'package:flutter/foundation.dart';
import '../services/storage_service.dart';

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

  Future<void> load() async {
    final result = await _storage.load();
    data = result.$1 ?? CvData.sample();
    template =
        cvTemplates.where((item) => item.id == result.$2).firstOrNull ??
        cvTemplates.first;
    notifyListeners();
  }

  void changed() {
    saving = true;
    notifyListeners();
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 550), _save);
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
