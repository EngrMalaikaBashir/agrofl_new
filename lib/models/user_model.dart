class UserModel {
  final String uid;
  final String clientId;      // client_1, client_2, client_3...
  final int    clientNumber;  // 1, 2, 3...
  final String username;
  final String email;
  final String region;
  final String phoneNumber;
  final DateTime createdAt;
  final DateTime? lastLogin;
  final String modelVersion;
  final int trainingRound;
  final int localSamples;
  final int totalPredictions;
  final String lastCrop;
  final double lastConfidence;
  final String language; // 'ur' for Urdu, 'en' for English

  UserModel({
    required this.uid,
    required this.clientId,
    required this.clientNumber,
    required this.username,
    required this.email,
    required this.region,
    this.phoneNumber      = '',
    required this.createdAt,
    this.lastLogin,
    this.modelVersion     = 'v1.0',
    this.trainingRound    = 0,
    this.localSamples     = 0,
    this.totalPredictions = 0,
    this.lastCrop         = '',
    this.lastConfidence   = 0.0,
    this.language         = 'ur',
  });

  factory UserModel.fromMap(Map<String, dynamic> m) => UserModel(
    uid:              m['uid']              ?? '',
    clientId:         m['clientId']         ?? 'client_1',
    clientNumber:     m['clientNumber']     ?? 1,
    username:         m['username']         ?? '',
    email:            m['email']            ?? '',
    region:           m['region']           ?? '',
    phoneNumber:      m['phoneNumber']      ?? '',
    createdAt:        DateTime.tryParse(m['createdAt'] ?? '') ?? DateTime.now(),
    lastLogin:        m['lastLogin'] != null
                          ? DateTime.tryParse(m['lastLogin']) : null,
    modelVersion:     m['modelVersion']     ?? 'v1.0',
    trainingRound:    m['trainingRound']    ?? 0,
    localSamples:     m['localSamples']     ?? 0,
    totalPredictions: m['totalPredictions'] ?? 0,
    lastCrop:         m['lastCrop']         ?? '',
    lastConfidence:   (m['lastConfidence']  ?? 0.0).toDouble(),
    language:         m['language']         ?? 'ur',
  );

  Map<String, dynamic> toMap() => {
    'uid':              uid,
    'clientId':         clientId,
    'clientNumber':     clientNumber,
    'username':         username,
    'email':            email,
    'region':           region,
    'phoneNumber':      phoneNumber,
    'createdAt':        createdAt.toIso8601String(),
    'lastLogin':        (lastLogin ?? DateTime.now()).toIso8601String(),
    'modelVersion':     modelVersion,
    'trainingRound':    trainingRound,
    'localSamples':     localSamples,
    'totalPredictions': totalPredictions,
    'lastCrop':         lastCrop,
    'lastConfidence':   lastConfidence,
    'language':         language,
  };

  UserModel copyWith({
    String? modelVersion,
    int?    trainingRound,
    int?    localSamples,
    int?    totalPredictions,
    String? lastCrop,
    double? lastConfidence,
    DateTime? lastLogin,
    String? language,
  }) => UserModel(
    uid:              uid,
    clientId:         clientId,
    clientNumber:     clientNumber,
    username:         username,
    email:            email,
    region:           region,
    phoneNumber:      phoneNumber,
    createdAt:        createdAt,
    lastLogin:        lastLogin        ?? this.lastLogin,
    modelVersion:     modelVersion     ?? this.modelVersion,
    trainingRound:    trainingRound    ?? this.trainingRound,
    localSamples:     localSamples     ?? this.localSamples,
    totalPredictions: totalPredictions ?? this.totalPredictions,
    lastCrop:         lastCrop         ?? this.lastCrop,
    lastConfidence:   lastConfidence   ?? this.lastConfidence,
    language:         language         ?? this.language,
  );
}