import 'package:flutter/material.dart';
import '../services/firebase/firestore_service.dart';
import '../models/resume_model.dart';
import '../services/local/local_storage_service.dart';

class ResumeViewModel extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  final LocalStorageService _storage = LocalStorageService();

  List<ResumeModel> _resumes = [];
  ResumeModel? _currentResume;
  bool _isLoading = false;
  String? _error;
  List<ResumeModel> _recentResumes = [];

  List<ResumeModel> get resumes => _resumes;
  ResumeModel? get currentResume => _currentResume;
  bool get isLoading => _isLoading;
  String? get error => _error;
  List<ResumeModel> get recentResumes => _recentResumes;

  // ✅ FIX: Don't auto-load in constructor - call loadForUser() after login
  ResumeViewModel();

  // ✅ FIX: Call this AFTER the user logs in, passing their userId
  void loadForUser(String userId) {
    _loadResumesStream(userId);
    _loadRecentResumes();
  }

  void _loadResumesStream(String userId) {
    _firestoreService.getResumes(userId: userId).listen(
      (resumes) {
        _resumes = resumes;
        notifyListeners();
      },
      onError: (error) {
        _error = error.toString();
        debugPrint('❌ Resume stream error: $_error');
        notifyListeners();
      },
    );
  }

  void _loadRecentResumes() {
    try {
      _recentResumes = _storage.getRecentResumes();
      notifyListeners();
    } catch (e) {
      debugPrint('❌ loadRecentResumes error: $e');
    }
  }

  Future<void> loadResume(String id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _currentResume = await _firestoreService.getResume(id);
      if (_currentResume != null) {
        await _storage.addRecentResume(_currentResume!);
        _loadRecentResumes();
      }
    } catch (e) {
      _error = e.toString();
      debugPrint('❌ loadResume error: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  // ✅ FIX: Save resume locally AND to Firestore, return the saved model
  Future<ResumeModel?> saveResume(ResumeModel resume) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final id = await _firestoreService.saveResume(resume);
      if (id != null) {
        final savedResume = resume.copyWith(
          id: id,
          updatedAt: DateTime.now(),
        );
        _currentResume = savedResume;
        await _storage.addRecentResume(savedResume);
        _loadRecentResumes();
        _isLoading = false;
        notifyListeners();
        return savedResume;
      }
    } catch (e) {
      _error = e.toString();
      debugPrint('❌ saveResume error: $e');
    }

    _isLoading = false;
    notifyListeners();
    return null;
  }

  // ✅ Set the current resume directly (used when building from form)
  void setCurrentResume(ResumeModel resume) {
    _currentResume = resume;
    notifyListeners();
  }

  Future<void> saveDraft(ResumeModel resume) async {
    try {
      await _storage.saveDraft(resume);
      notifyListeners();
    } catch (e) {
      debugPrint('❌ saveDraft error: $e');
    }
  }

  List<ResumeModel> getDrafts() {
    return _storage.getDrafts();
  }

  Future<void> deleteDraft(String resumeId) async {
    await _storage.deleteDraft(resumeId);
    notifyListeners();
  }

  Future<bool> deleteResume(String id) async {
    _isLoading = true;
    notifyListeners();

    try {
      final success = await _firestoreService.deleteResume(id);
      _isLoading = false;
      notifyListeners();
      return success;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearCurrentResume() {
    _currentResume = null;
    notifyListeners();
  }

  void clearAll() {
    _resumes = [];
    _recentResumes = [];
    _currentResume = null;
    _error = null;
    notifyListeners();
  }
}
