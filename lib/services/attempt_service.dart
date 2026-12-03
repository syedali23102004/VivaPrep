import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/quiz_attempt.dart';

class AttemptService {
  AttemptService({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  static final AttemptService instance = AttemptService();
  static const String _collectionName = 'attempts';

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _attempts =>
      _firestore.collection(_collectionName);

  Future<void> saveAttempt(QuizAttempt attempt) async {
    final studentId = _auth.currentUser?.uid;
    if (studentId == null) {
      throw const AttemptException('Please sign in to save your score.');
    }

    try {
      await _attempts.doc(attempt.id).set({
        ...attempt.toMap(),
        'studentId': studentId,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (error) {
      throw _friendlyError(error);
    }
  }

  Stream<List<QuizAttempt>> attemptsStream() {
    final studentId = _auth.currentUser?.uid;
    if (studentId == null) {
      return Stream<List<QuizAttempt>>.error(
        const AttemptException('Please sign in to view your progress.'),
      );
    }

    return _attempts
        .where('studentId', isEqualTo: studentId)
        .limit(200)
        .snapshots()
        .map((snapshot) {
          final attempts = snapshot.docs.map((document) {
            try {
              return QuizAttempt.fromMap({
                ...document.data(),
                'id': document.id,
              });
            } catch (error) {
              throw AttemptException('Couldn’t load one of your quiz scores.');
            }
          }).toList();
          attempts.sort((first, second) {
            final firstDate = first.createdAt;
            final secondDate = second.createdAt;
            if (firstDate == null) return secondDate == null ? 0 : 1;
            if (secondDate == null) return -1;
            return secondDate.compareTo(firstDate);
          });
          return attempts;
        })
        .transform(
          StreamTransformer.fromHandlers(
            handleError: (error, stackTrace, sink) {
              sink.addError(
                error is FirebaseException ? _friendlyError(error) : error,
                stackTrace,
              );
            },
          ),
        );
  }

  AttemptException _friendlyError(FirebaseException error) {
    return switch (error.code) {
      'permission-denied' => const AttemptException(
        'You don’t have permission to save or view quiz scores.',
      ),
      'unavailable' || 'network-request-failed' => const AttemptException(
        'You appear to be offline. Check your connection and try again.',
      ),
      _ => AttemptException('Unable to save or load your quiz score.'),
    };
  }
}

class AttemptException implements Exception {
  const AttemptException(this.message);

  final String message;

  @override
  String toString() => message;
}
