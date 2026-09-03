import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/cv_data.dart';

class StorageService {
  static const _cvKey = 'cv_data_v1';
  static const _templateKey = 'cv_template_v1';

  Future<(CvData?, String?)> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_cvKey);
    CvData? data;
    if (raw != null) {
      try {
        data = CvData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      } on FormatException {
        data = null;
      }
    }
    return (data, prefs.getString(_templateKey));
  }

  Future<void> save(CvData data, String templateId) async {
    final prefs = await SharedPreferences.getInstance();
    await Future.wait([
      prefs.setString(_cvKey, jsonEncode(data.toJson())),
      prefs.setString(_templateKey, templateId),
    ]);
  }
}
