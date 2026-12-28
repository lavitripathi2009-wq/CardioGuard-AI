import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AssessmentHistoryStore {
  static const String _storageKey = 'cardio_guard_assessment_history';

  static Future<void> saveRecord({
    required Map<String, dynamic> payload,
    required int prediction,
    required Map<String, dynamic> selectedValues,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final records = await getRecords();

    records.insert(0, {
      'payload': payload,
      'prediction': prediction,
      'selectedValues': selectedValues,
      'createdAt': DateTime.now().toIso8601String(),
    });

    await prefs.setString(_storageKey, jsonEncode(records));
  }

  static Future<List<Map<String, dynamic>>> getRecords() async {
    final prefs = await SharedPreferences.getInstance();
    final savedData = prefs.getString(_storageKey);

    if (savedData == null) return [];

    try {
      final decoded = jsonDecode(savedData) as List;

      return decoded
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }
}