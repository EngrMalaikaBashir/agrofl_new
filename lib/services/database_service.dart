import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/prediction_model.dart';
import '../models/weights_model.dart';
import '../models/global_model_model.dart';
import '../models/user_model.dart';

class DatabaseService extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ── Collection names ──
  static const _users       = 'users';
  static const _predictions = 'predictions';
  static const _weights     = 'client_updates';
  static const _global      = 'global_model';

  // ================================================================
  // USERS
  // ================================================================

  Future<void> createUser(UserModel user) async {
    await _db.collection(_users).doc(user.uid).set(user.toMap());
    notifyListeners();
  }

  Future<UserModel?> getUser(String uid) async {
    final doc = await _db.collection(_users).doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromMap(doc.data()!);
  }

  Future<void> updateLastLogin(String uid) async {
    await _db.collection(_users).doc(uid).update({
      'lastLogin': DateTime.now().toIso8601String(),
    });
    notifyListeners();
  }

  Future<void> updateUserStats({
    required String uid,
    required int    trainingRound,
    required int    localSamples,
    required String modelVersion,
  }) async {
    await _db.collection(_users).doc(uid).update({
      'trainingRound': trainingRound,
      'localSamples':  localSamples,
      'modelVersion':  modelVersion,
      'lastLogin':     DateTime.now().toIso8601String(),
    });
    notifyListeners();
  }

  // ================================================================
  // PREDICTIONS
  // ================================================================

  Future<String> savePrediction(PredictionModel prediction) async {
    try {
      final docRef = await _db.collection(_predictions).add(prediction.toMap());
      print('✅ Prediction saved with ID: ${docRef.id}');
      notifyListeners();
      return docRef.id;
    } catch (e) {
      print('❌ Failed to save prediction: $e');
      rethrow;
    }
  }

  Future<List<PredictionModel>> getUserPredictions(String userId) async {
    try {
      final snap = await _db
          .collection(_predictions)
          .where('userId', isEqualTo: userId)
          .orderBy('savedAt', descending: true)
          .limit(50)
          .get();
      return snap.docs
          .map((d) => PredictionModel.fromMap(d.data(), d.id))
          .toList();
    } catch (e) {
      final snap = await _db
          .collection(_predictions)
          .where('userId', isEqualTo: userId)
          .limit(50)
          .get();
      final list = snap.docs
          .map((d) => PredictionModel.fromMap(d.data(), d.id))
          .toList();
      list.sort((a, b) => b.savedAt.compareTo(a.savedAt));
      return list;
    }
  }

  Stream<List<PredictionModel>> streamUserPredictions(String userId) {
    return _db
        .collection(_predictions)
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snap) {
          final list = snap.docs
              .map((d) => PredictionModel.fromMap(d.data(), d.id))
              .toList();
          list.sort((a, b) => b.savedAt.compareTo(a.savedAt));
          return list;
        });
  }

  Future<void> deletePrediction(String docId) async {
    await _db.collection(_predictions).doc(docId).delete();
    notifyListeners();
  }

  // ================================================================
  // FEDERATED WEIGHTS
  // ================================================================

  Future<void> uploadWeights(WeightsModel weights) async {
    await _db.collection(_weights).add(weights.toMap());
    notifyListeners();
  }

  // ================================================================
  // GLOBAL MODEL
  // ================================================================

  Future<GlobalModelModel?> getLatestGlobalModel() async {
    try {
      final snap = await _db
          .collection(_global)
          .orderBy('createdAt', descending: true)
          .limit(1)
          .get();
      if (snap.docs.isEmpty) return null;
      return GlobalModelModel.fromMap(snap.docs.first.data());
    } catch (_) {
      return null;
    }
  }

  Stream<GlobalModelModel?> streamGlobalModel() {
    return _db
        .collection(_global)
        .snapshots()
        .map((snap) {
          if (snap.docs.isEmpty) return null;
          return GlobalModelModel.fromMap(snap.docs.first.data());
        });
  }
}