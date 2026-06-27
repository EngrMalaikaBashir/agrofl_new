class WeightsModel {
  final String       clientId;
  final int          round;
  final int          numSamples;
  final DateTime     uploadedAt;
  final List<double> w1;
  final List<double> b1;
  final List<double> w2;
  final List<double> b2;

  WeightsModel({
    required this.clientId,
    required this.round,
    required this.numSamples,
    required this.uploadedAt,
    required this.w1,
    required this.b1,
    required this.w2,
    required this.b2,
  });

  Map<String, dynamic> toMap() => {
    'clientId':   clientId,
    'round':      round,
    'numSamples': numSamples,
    'uploadedAt': uploadedAt.toIso8601String(),
    'w1': w1, 'b1': b1, 'w2': w2, 'b2': b2,
    'privacyNote': 'WEIGHTS ONLY — soil data never stored',
  };

  factory WeightsModel.fromMap(Map<String, dynamic> m) => WeightsModel(
    clientId:   m['clientId']   ?? '',
    round:      m['round']      ?? 0,
    numSamples: m['numSamples'] ?? 0,
    uploadedAt: DateTime.tryParse(m['uploadedAt'] ?? '') ?? DateTime.now(),
    w1: List<double>.from(m['w1'] ?? []),
    b1: List<double>.from(m['b1'] ?? []),
    w2: List<double>.from(m['w2'] ?? []),
    b2: List<double>.from(m['b2'] ?? []),
  );
}