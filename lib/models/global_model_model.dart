
class GlobalModelModel {
  final String      version;
  final DateTime    createdAt;
  final int         numClients;
  final int         totalSamples;
  final double      accuracy;
  final List<double> w1;
  final List<double> b1;
  final List<double> w2;
  final List<double> b2;
  
  GlobalModelModel({
    required this.version,
    required this.createdAt,
    required this.numClients,
    required this.totalSamples,
    required this.accuracy,
    required this.w1,
    required this.b1,
    required this.w2,
    required this.b2,
  });

  Map<String, dynamic> toMap() => {
    'version':      version,
    'createdAt':    createdAt.toIso8601String(),
    'numClients':   numClients,
    'totalSamples': totalSamples,
    'accuracy':     accuracy,
    'w1': w1, 'b1': b1, 'w2': w2, 'b2': b2,
  };

  factory GlobalModelModel.fromMap(Map<String, dynamic> map) => GlobalModelModel(
    version:      map['version']      ?? 'v1.0',
    createdAt:    DateTime.parse(map['createdAt'] ??
                      DateTime.now().toIso8601String()),
    numClients:   map['numClients']   ?? 0,
    totalSamples: map['totalSamples'] ?? 0,
    accuracy:     (map['accuracy']    ?? 0).toDouble(),
    w1: List<double>.from(map['w1'] ?? []),
    b1: List<double>.from(map['b1'] ?? []),
    w2: List<double>.from(map['w2'] ?? []),
    b2: List<double>.from(map['b2'] ?? []),
  );
}
