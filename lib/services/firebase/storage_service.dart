import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final String? userId = FirebaseAuth.instance.currentUser?.uid;

  // Upload profile image
  Future<String?> uploadProfileImage(File imageFile) async {
    try {
      if (userId == null) throw Exception('User not logged in');
      
      final ref = _storage.ref().child('users/$userId/profile.jpg');
      await ref.putFile(imageFile);
      return await ref.getDownloadURL();
    } catch (e) {
      debugPrint('Error uploading image: $e');
      return null;
    }
  }

  // Upload resume PDF
  Future<String?> uploadResumePDF(File pdfFile, String resumeId) async {
    try {
      if (userId == null) throw Exception('User not logged in');
      
      final ref = _storage.ref().child('users/$userId/resumes/$resumeId.pdf');
      await ref.putFile(pdfFile);
      return await ref.getDownloadURL();
    } catch (e) {
      debugPrint('Error uploading PDF: $e');
      return null;
    }
  }

  // Delete file
  Future<bool> deleteFile(String path) async {
    try {
      final ref = _storage.ref().child(path);
      await ref.delete();
      return true;
    } catch (e) {
      debugPrint('Error deleting file: $e');
      return false;
    }
  }
}