import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/resume_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ✅ FIX: Returns a safe stream - won't crash if not logged in
  Stream<List<ResumeModel>> getResumes({String? userId}) {
    try {
      Query query = _db.collection('resumes');
      if (userId != null) {
        query = query.where('userId', isEqualTo: userId);
      }
      return query.snapshots().map((snapshot) {
        return snapshot.docs
            .map((doc) => ResumeModel.fromJson({
                  'id': doc.id,
                  ...doc.data() as Map<String, dynamic>,
                }))
            .toList();
      });
    } catch (e) {
      debugPrint('❌ Firestore getResumes error: $e');
      // Return empty stream instead of crashing
      return Stream.value([]);
    }
  }

  Future<ResumeModel?> getResume(String id) async {
    try {
      final doc = await _db.collection('resumes').doc(id).get();
      if (!doc.exists) return null;
      return ResumeModel.fromJson({'id': doc.id, ...doc.data()!});
    } catch (e) {
      debugPrint('❌ Firestore getResume error: $e');
      return null;
    }
  }

  Future<String?> saveResume(ResumeModel resume) async {
    try {
      final data = resume.toJson();
      data['updatedAt'] = DateTime.now().toIso8601String();

      if (resume.id.isEmpty || resume.id == 'draft') {
        // Create new
        final doc = await _db.collection('resumes').add(data);
        return doc.id;
      } else {
        // Update existing
        await _db.collection('resumes').doc(resume.id).set(data);
        return resume.id;
      }
    } catch (e) {
      debugPrint('❌ Firestore saveResume error: $e');
      return null;
    }
  }

  Future<bool> deleteResume(String id) async {
    try {
      await _db.collection('resumes').doc(id).delete();
      return true;
    } catch (e) {
      debugPrint('❌ Firestore deleteResume error: $e');
      return false;
    }
  }
}
