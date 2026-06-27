import 'dart:math';
import 'dart:math' as dart_math;
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/soil_input_model.dart';
import '../models/prediction_model.dart';
import '../models/weights_model.dart';
import 'database_service.dart';

const List<String> kCropLabels = [
  'Rice', 'Maize', 'Chickpea', 'Kidney Beans', 'Pigeon Peas',
  'Moth Beans', 'Mung Bean', 'Black Gram', 'Lentil', 'Pomegranate',
  'Banana', 'Mango', 'Grapes', 'Watermelon', 'Muskmelon',
  'Apple', 'Orange', 'Papaya', 'Coconut', 'Cotton', 'Jute', 'Coffee',
];

const _means = [50.55, 53.36, 48.15, 25.62, 71.48, 6.47, 103.46, 0.5, 0.5, 0.5];
const _stds  = [36.92, 32.99, 50.65,  5.06, 22.26, 0.77,  54.96, 0.1, 0.1, 0.1];

class _Net {
  List<double> w1, b1, w2, b2;

  _Net({required this.w1, required this.b1,
        required this.w2, required this.b2});

  List<double> forward(List<double> inp) {
    final h = List.filled(32, 0.0);
    for (int j = 0; j < 32; j++) {
      double s = b1[j];
      for (int i = 0; i < 10; i++) {
        s += inp[i] * w1[i * 32 + j];
      }
      h[j] = s > 0 ? s : 0;
    }
    final o = List.filled(22, 0.0);
    for (int j = 0; j < 22; j++) {
      double s = b2[j];
      for (int i = 0; i < 32; i++) {
        s += h[i] * w2[i * 22 + j];
      }
      o[j] = s;
    }
    final m   = o.reduce(max);
    final exp = o.map((v) => dart_math.exp(v - m)).toList();
    final sum = exp.reduce((a, b) => a + b);
    return exp.map((v) => v / sum).toList();
  }

  Map<String, dynamic> toJson() => {
    'w1': w1, 'b1': b1, 'w2': w2, 'b2': b2
  };

  factory _Net.fromJson(Map<String, dynamic> j) => _Net(
    w1: List<double>.from(j['w1']),
    b1: List<double>.from(j['b1']),
    w2: List<double>.from(j['w2']),
    b2: List<double>.from(j['b2']),
  );

  factory _Net.random() {
    final r = Random(42);
    double x(int f) => (r.nextDouble() * 2 - 1) * sqrt(2.0 / f);
    return _Net(
      w1: List.generate(320, (_) => x(10)),
      b1: List.filled(32, 0.01),
      w2: List.generate(704, (_) => x(32)),
      b2: List.filled(22, 0.01),
    );
  }
}

class TopCrop {
  final String crop;
  final double confidence;
  
  TopCrop({required this.crop, required this.confidence});
}

class PredictionResult {
  final String        cropName;
  final double        confidence;
  final List<TopCrop> topThree;

  PredictionResult({
    required this.cropName,
    required this.confidence,
    required this.topThree,
  });
}

class FederatedLearningService extends ChangeNotifier {
  final DatabaseService _dbService = DatabaseService();

  _Net?     _model;
  String?   _clientId;
  String?   _userId;
  int       _round          = 0;
  int       _localSamples   = 0;
  bool      _isSyncing      = false;
  String    _modelVersion   = 'v1.0';
  DateTime? _lastSync;
  String    _lastCrop       = '';
  double    _lastConfidence = 0.0;

  int       get round          => _round;
  int       get localSamples   => _localSamples;
  bool      get isSyncing      => _isSyncing;
  String    get modelVersion   => _modelVersion;
  DateTime? get lastSync       => _lastSync;
  String    get lastCrop       => _lastCrop;
  double    get lastConfidence => _lastConfidence;

  Future<void> initialize(String clientId) async {
    _clientId = clientId;
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('weights_$clientId');
    
    // Load saved last sync time
    final savedSync = prefs.getString('last_sync_$clientId');
    if (savedSync != null) {
      _lastSync = DateTime.parse(savedSync);
    }
    
    if (saved != null) {
      try {
        _model        = _Net.fromJson(jsonDecode(saved));
        _round        = prefs.getInt('round_$clientId')  ?? 0;
        _modelVersion = prefs.getString('mv_$clientId')  ?? 'v1.0';
      } catch (_) {
        _model = _Net.random();
        await _pullGlobalModel();
      }
    } else {
      _model = _Net.random();
      await _pullGlobalModel();
    }
    notifyListeners();
  }

  void setUserId(String userId) {
    _userId = userId;
  }

  PredictionResult predict(SoilInputModel input) {
    if (_model == null) throw Exception('Model not initialized');
    final norm   = _normalize(input.toFeatureVector());
    final probs  = _model!.forward(norm);
    final sorted = probs.asMap().entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top3 = sorted.take(3).map((e) =>
      TopCrop(crop: kCropLabels[e.key], confidence: e.value)).toList();
    _lastCrop       = kCropLabels[sorted[0].key];
    _lastConfidence = sorted[0].value;
    return PredictionResult(
      cropName:   _lastCrop,
      confidence: _lastConfidence,
      topThree:   top3,
    );
  }

  Future<void> trainAndMaybeSync(SoilInputModel input) async {
    if (_model == null) return;
    _localSamples++;
    _round++;
    _modelVersion = 'v${(_round / 10).floor() + 1}.${_round % 10}';
    _simulateStep();
    await _saveLocal();
    notifyListeners();
    if (_round % 10 == 0) {
      await _pushWeights();
    }
  }

  Future<void> _pushWeights() async {
    if (_clientId == null || _model == null) return;
    _isSyncing = true;
    notifyListeners();
    try {
      await _dbService.uploadWeights(WeightsModel(
        clientId:   _clientId!,
        round:      _round,
        numSamples: _localSamples,
        uploadedAt: DateTime.now(),
        w1: _model!.w1, b1: _model!.b1,
        w2: _model!.w2, b2: _model!.b2,
      ));
      _lastSync = DateTime.now();
      await _saveLastSync();
      await _pullGlobalModel();
    } catch (e) {
      debugPrint('Weight push error: $e');
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  // ============================================================
  // ✅ ADD THIS METHOD - updateLastSync
  // ============================================================
  Future<void> updateLastSync() async {
    _lastSync = DateTime.now();
    await _saveLastSync();
    notifyListeners();
  }

  Future<void> _saveLastSync() async {
    if (_clientId == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('last_sync_$_clientId', _lastSync!.toIso8601String());
  }

  Future<void> _pullGlobalModel() async {
    try {
      final gm = await _dbService.getLatestGlobalModel();
      if (gm != null) {
        _model        = _Net(w1: gm.w1, b1: gm.b1, w2: gm.w2, b2: gm.b2);
        _modelVersion = gm.version;
        await _saveLocal();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Pull global model error: $e');
    }
  }

  void listenGlobalModelUpdates() {
    _dbService.streamGlobalModel().listen((gm) {
      if (gm != null) {
        _model        = _Net(w1: gm.w1, b1: gm.b1, w2: gm.w2, b2: gm.b2);
        _modelVersion = gm.version;
        notifyListeners();
      }
    });
  }

  void _simulateStep() {
    final r = Random();
    _model!.w1 = _model!.w1
        .map((w) => w - 0.001 * (r.nextDouble() - 0.5) * 0.1)
        .toList();
  }

  Future<void> _saveLocal() async {
    if (_clientId == null || _model == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('weights_$_clientId', jsonEncode(_model!.toJson()));
    await prefs.setInt('round_$_clientId', _round);
    await prefs.setString('mv_$_clientId', _modelVersion);
  }

  List<double> _normalize(List<double> f) =>
      List.generate(f.length, (i) => (f[i] - _means[i]) / _stds[i]);
}