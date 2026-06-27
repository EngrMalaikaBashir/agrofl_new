class PredictionModel {
  final String? id;
  final String userId;
  final String username;
  final String clientId;
  final int clientNumber;
  final String region;
  final String cropName;
  final String cropNameUrdu;
  final double confidence;
  final List<TopCropModel> topThree;
  final String modelVersion;
  final DateTime savedAt;

  PredictionModel({
    this.id,
    required this.userId,
    required this.username,
    required this.clientId,
    required this.clientNumber,
    required this.region,
    required this.cropName,
    required this.cropNameUrdu,
    required this.confidence,
    required this.topThree,
    required this.modelVersion,
    required this.savedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'username': username,
      'clientId': clientId,
      'clientNumber': clientNumber,
      'region': region,
      'cropName': cropName,
      'cropNameUrdu': cropNameUrdu,
      'confidence': confidence,
      'topThree': topThree.map((c) => c.toMap()).toList(),
      'modelVersion': modelVersion,
      'savedAt': savedAt.toIso8601String(),
    };
  }

  factory PredictionModel.fromMap(Map<String, dynamic> map, [String? docId]) {
    return PredictionModel(
      id: docId,
      userId: map['userId'],
      username: map['username'] ?? '',
      clientId: map['clientId'],
      clientNumber: map['clientNumber'] ?? 0,
      region: map['region'] ?? '',
      cropName: map['cropName'],
      cropNameUrdu: map['cropNameUrdu'] ?? map['cropName'],
      confidence: map['confidence'],
      topThree: (map['topThree'] as List)
          .map((c) => TopCropModel.fromMap(c))
          .toList(),
      modelVersion: map['modelVersion'],
      savedAt: DateTime.parse(map['savedAt']),
    );
  }
}

// TopCropModel class
class TopCropModel {
  final String crop;
  final double confidence;
  
  TopCropModel({required this.crop, required this.confidence});
  
  Map<String, dynamic> toMap() {
    return {
      'crop': crop,
      'confidence': confidence,
    };
  }
  
  factory TopCropModel.fromMap(Map<String, dynamic> map) {
    return TopCropModel(
      crop: map['crop'],
      confidence: map['confidence'],
    );
  }
}