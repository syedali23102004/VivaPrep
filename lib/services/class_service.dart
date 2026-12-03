import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/class_room.dart';
import '../utils/class_join_code.dart';

class ClassService {
  ClassService({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  static final ClassService instance = ClassService();

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  String get currentUserId => _uid;

  CollectionReference<Map<String, dynamic>> get _classes =>
      _firestore.collection('classes');

  String get _uid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const ClassServiceException('Please sign in again.');
    return uid;
  }

  Stream<List<ClassRoom>> studentClasses(String studentId) => _classes
      .where('studentIds', arrayContains: studentId)
      .snapshots()
      .map((snapshot) => _sortedClasses(snapshot));

  List<ClassRoom> _sortedClasses(QuerySnapshot<Map<String, dynamic>> snapshot) {
    final classes = snapshot.docs
        .map((doc) => ClassRoom.fromMap(doc.data()))
        .toList();
    classes.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return classes;
  }

  Future<void> joinClass(String rawCode) async {
    final studentId = _uid;
    final code = rawCode.trim().toUpperCase();
    if (!isValidClassJoinCode(code)) {
      throw const ClassServiceException('Enter a valid 6-character code.');
    }

    try {
      final codeSnapshot = await _firestore
          .collection('joinCodes')
          .doc(code)
          .get();
      final classId = codeSnapshot.data()?['classId'];
      if (!codeSnapshot.exists || classId is! String || classId.isEmpty) {
        throw const ClassServiceException('That join code was not found.');
      }

      final joinedClasses = await _classes
          .where('studentIds', arrayContains: studentId)
          .get();
      if (joinedClasses.docs.any((doc) => doc.id == classId)) {
        throw const ClassServiceException(
          'You have already joined this class.',
        );
      }

      final profile = await _firestore.collection('users').doc(studentId).get();
      final profileData = profile.data();
      final name = profileData?['name'];
      final username = profileData?['username'];
      if (!profile.exists ||
          name is! String ||
          name.trim().isEmpty ||
          username is! String) {
        throw const ClassServiceException(
          'Your profile is incomplete. Please sign in again.',
        );
      }

      final classRef = _classes.doc(classId);
      final memberRef = classRef.collection('members').doc(studentId);
      final batch = _firestore.batch();
      batch.update(classRef, {
        'studentIds': FieldValue.arrayUnion([studentId]),
      });
      batch.set(memberRef, {
        'studentId': studentId,
        'name': name.trim(),
        'username': username,
        'joinedAt': FieldValue.serverTimestamp(),
      });
      await batch.commit();
    } on ClassServiceException {
      rethrow;
    } on FirebaseException catch (error) {
      throw _serviceError(error, 'Could not join this class.');
    }
  }

  Future<void> leaveClass(String classId) async {
    final studentId = _uid;
    try {
      final batch = _firestore.batch();
      batch.update(_classes.doc(classId), {
        'studentIds': FieldValue.arrayRemove([studentId]),
      });
      batch.delete(_classes.doc(classId).collection('members').doc(studentId));
      await batch.commit();
    } on FirebaseException catch (error) {
      throw _serviceError(error, 'Could not leave this class.');
    }
  }

  ClassServiceException _serviceError(FirebaseException error, String action) {
    debugPrint(
      'Class operation FirebaseException '
      '[${error.plugin}/${error.code}]: ${error.message}',
    );
    return ClassServiceException(switch (error.code) {
      'permission-denied' =>
        'You do not have permission to do that. Check your connection or try again.',
      'unavailable' || 'deadline-exceeded' || 'network-request-failed' =>
        'Network error. Check your connection and try again.',
      'not-found' => 'This class may have been deleted.',
      _ => '$action Please try again.',
    });
  }
}

class ClassServiceException implements Exception {
  const ClassServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}
