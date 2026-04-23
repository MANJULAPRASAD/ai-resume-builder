import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/resume_model.dart';

class LocalStorageService {
  static SharedPreferences? _prefs;

  // ✅ Singleton pattern so same instance is used everywhere
  static final LocalStorageService _instance = LocalStorageService._internal();
  factory LocalStorageService() => _instance;
  LocalStorageService._internal();

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  SharedPreferences get prefs {
    if (_prefs == null) throw Exception('LocalStorageService not initialized. Call init() first.');
    return _prefs!;
  }

  // ─── Recent Resumes ────────────────────────────────────────────────────────

  static const String _recentKey = 'recent_resumes';

  List<ResumeModel> getRecentResumes() {
    try {
      final raw = prefs.getStringList(_recentKey) ?? [];
      return raw
          .map((e) => ResumeModel.fromJson(jsonDecode(e)))
          .toList();
    } catch (e) {
      debugPrint('❌ getRecentResumes error: $e');
      return [];
    }
  }

  Future<void> addRecentResume(ResumeModel resume) async {
    try {
      final list = getRecentResumes();
      list.removeWhere((r) => r.id == resume.id);
      list.insert(0, resume);
      final limited = list.take(10).toList(); // max 10 recent
      await prefs.setStringList(
        _recentKey,
        limited.map((r) => jsonEncode(r.toJson())).toList(),
      );
    } catch (e) {
      debugPrint('❌ addRecentResume error: $e');
    }
  }

  // ─── Drafts ────────────────────────────────────────────────────────────────

  static const String _draftsKey = 'resume_drafts';

  List<ResumeModel> getDrafts() {
    try {
      final raw = prefs.getStringList(_draftsKey) ?? [];
      return raw.map((e) => ResumeModel.fromJson(jsonDecode(e))).toList();
    } catch (e) {
      debugPrint('❌ getDrafts error: $e');
      return [];
    }
  }

  Future<void> saveDraft(ResumeModel resume) async {
    try {
      final drafts = getDrafts();
      drafts.removeWhere((r) => r.id == resume.id);
      drafts.insert(0, resume);
      await prefs.setStringList(
        _draftsKey,
        drafts.map((r) => jsonEncode(r.toJson())).toList(),
      );
    } catch (e) {
      debugPrint('❌ saveDraft error: $e');
    }
  }

  Future<void> deleteDraft(String resumeId) async {
    try {
      final drafts = getDrafts();
      drafts.removeWhere((r) => r.id == resumeId);
      await prefs.setStringList(
        _draftsKey,
        drafts.map((r) => jsonEncode(r.toJson())).toList(),
      );
    } catch (e) {
      debugPrint('❌ deleteDraft error: $e');
    }
  }

  // ─── User ──────────────────────────────────────────────────────────────────

  Future<void> saveUser(Map<String, dynamic> userData) async {
    await prefs.setString('user', jsonEncode(userData));
  }

  Map<String, dynamic>? getUser() {
    final raw = prefs.getString('user');
    if (raw == null) return null;
    return jsonDecode(raw);
  }

  Future<void> clearUser() async {
    await prefs.remove('user');
  }

  Future<void> clearAll() async {
    await prefs.clear();
  }
}
