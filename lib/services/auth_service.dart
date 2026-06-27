import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService extends ChangeNotifier {
  final FirebaseAuth    _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  UserModel? _currentUser;
  bool       _isLoading = false;
  String?    _error;

  UserModel? get currentUser => _currentUser;
  bool       get isLoggedIn  => _currentUser != null && _auth.currentUser != null;
  bool       get isLoading   => _isLoading;
  String?    get error       => _error;

  Future<void> checkExistingSession() async {
    try {
      final fbUser = _auth.currentUser;
      if (fbUser != null) {
        _currentUser = await _getUserByUid(fbUser.uid);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Session error: $e');
    }
  }

  Future<bool> register({
    required String email,
    required String username,
    required String password,
    required String region,
  }) async {
    _setLoading(true);
    try {
      // Step 1: Firebase Auth account banao
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(), password: password,
      );
      await cred.user!.updateDisplayName(username);

      // Step 2: Next client number lo (client_1, client_2...)
      final clientId = await _getNextClientId();

      // Step 3: Firestore mein client_N node banao
      final now  = DateTime.now();
      _currentUser = UserModel(
        uid:          cred.user!.uid,
        clientId:     clientId,
        clientNumber: int.parse(clientId.split('_')[1]),
        username:     username.trim().isEmpty
                          ? email.split('@')[0] : username.trim(),
        email:        email.trim(),
        region:       region,
        createdAt:    now,
        lastLogin:    now,
      );

      await _db.collection('users')
          .doc(clientId)
          .set(_currentUser!.toMap());

      _setLoading(false);
      return true;

    } on FirebaseAuthException catch (e) {
      _error = _authError(e.code);
      _setLoading(false);
      return false;
    } catch (e) {
      _error = 'Registration failed: $e';
      _setLoading(false);
      return false;
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(), password: password,
      );

      _currentUser = await _getUserByUid(cred.user!.uid);

      if (_currentUser == null) {
        // Fallback: client ID se dhundo
        final clientId = await _getNextClientId();
        _currentUser = UserModel(
          uid:          cred.user!.uid,
          clientId:     clientId,
          clientNumber: int.parse(clientId.split('_')[1]),
          username:     cred.user!.displayName ?? email.split('@')[0],
          email:        email.trim(),
          region:       'Sindh',
          createdAt:    DateTime.now(),
          lastLogin:    DateTime.now(),
        );
        await _db.collection('users')
            .doc(clientId)
            .set(_currentUser!.toMap());
      } else {
        await _db.collection('users').doc(_currentUser!.clientId).update({
          'lastLogin': DateTime.now().toIso8601String(),
        });
      }

      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _authError(e.code);
      _setLoading(false);
      return false;
    } catch (e) {
      _error = 'Login failed: $e';
      _setLoading(false);
      return false;
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
    _currentUser = null;
    notifyListeners();
  }

  Future<void> updateStats({
    required int    trainingRound,
    required int    localSamples,
    required String modelVersion,
    String lastCrop = '',
    double lastConfidence = 0.0,
  }) async {
    if (_currentUser == null) return;
    await _db.collection('users').doc(_currentUser!.clientId).update({
      'trainingRound':    trainingRound,
      'localSamples':     localSamples,
      'modelVersion':     modelVersion,
      'lastCrop':         lastCrop,
      'lastConfidence':   lastConfidence,
      'totalPredictions': localSamples,
      'lastLogin':        DateTime.now().toIso8601String(),
    });
    _currentUser = _currentUser!.copyWith(
      trainingRound: trainingRound,
      localSamples:  localSamples,
      modelVersion:  modelVersion,
    );
    notifyListeners();
  }

  Future<bool> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return true;
    } catch (_) { return false; }
  }

  // ── Private helpers ──

  Future<UserModel?> _getUserByUid(String uid) async {
    final snap = await _db
        .collection('users')
        .where('uid', isEqualTo: uid)
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    return UserModel.fromMap(snap.docs.first.data());
  }

  Future<String> _getNextClientId() async {
    final ref = _db.collection('app_meta').doc('client_counter');
    return _db.runTransaction<String>((txn) async {
      final snap = await txn.get(ref);
      int next = 1;
      if (snap.exists) {
        next = (snap.data()?['count'] ?? 0) + 1;
      }
      txn.set(ref, {'count': next});
      return 'client_$next';
    });
  }

  void _setLoading(bool v) {
    _isLoading = v;
    if (v) _error = null;
    notifyListeners();
  }

  String _authError(String code) {
    const map = {
      'email-already-in-use':   'یہ ای میل پہلے سے رجسٹر ہے۔',
      'weak-password':          'پاس ورڈ کم از کم 6 حروف کا ہونا چاہیے۔',
      'user-not-found':         'اکاؤنٹ نہیں ملا۔ پہلے رجسٹر کریں۔',
      'wrong-password':         'پاس ورڈ غلط ہے۔',
      'invalid-email':          'ای میل فارمیٹ غلط ہے۔',
      'too-many-requests':      'بہت زیادہ کوششیں۔ بعد میں دوبارہ کوشش کریں۔',
      'network-request-failed': 'انٹرنیٹ کنیکشن نہیں۔',
      'invalid-credential':     'ای میل یا پاس ورڈ غلط ہے۔',
    };
    return map[code] ?? 'Error: $code';
  }
}