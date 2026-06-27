class SoilInputModel {
  final double nitrogen;      // N  — kg/ha
  final double phosphorus;    // P  — kg/ha
  final double potassium;     // K  — kg/ha
  final double temperature;   // °C
  final double humidity;      // %
  final double ph;            // soil pH  0–14
  final double rainfall;      // mm/year
  // Image se nikali gayi 3 extra features
  final double imageFeature1; // soil color index
  final double imageFeature2; // texture score
  final double imageFeature3; // moisture estimate

  SoilInputModel({
    required this.nitrogen,
    required this.phosphorus,
    required this.potassium,
    required this.temperature,
    required this.humidity,
    required this.ph,
    required this.rainfall,
    this.imageFeature1 = 0.5,
    this.imageFeature2 = 0.5,
    this.imageFeature3 = 0.5,
  });

  // ✅ New constructor for direct double values (used in auto‑extract feature)
  factory SoilInputModel.fromDoubles({
    required double n,
    required double p,
    required double k,
    required double ph,
    required double temp,
    required double hum,
    required double rain,
    double imageFeature1 = 0.5,
    double imageFeature2 = 0.5,
    double imageFeature3 = 0.5,
  }) {
    return SoilInputModel(
      nitrogen: n,
      phosphorus: p,
      potassium: k,
      ph: ph,
      temperature: temp,
      humidity: hum,
      rainfall: rain,
      imageFeature1: imageFeature1,
      imageFeature2: imageFeature2,
      imageFeature3: imageFeature3,
    );
  }

  // Neural network ke liye 10-length vector
  List<double> toFeatureVector() => [
    nitrogen, phosphorus, potassium,
    temperature, humidity, ph, rainfall,
    imageFeature1, imageFeature2, imageFeature3,
  ];

  // UI mein dikhane ke liye
  Map<String, String> toDisplayMap() => {
    'N (Nitrogen)':     '$nitrogen kg/ha',
    'P (Phosphorus)':   '$phosphorus kg/ha',
    'K (Potassium)':    '$potassium kg/ha',
    'pH':               '$ph',
    'Temperature':      '$temperature °C',
    'Humidity':         '$humidity %',
    'Rainfall':         '$rainfall mm',
  };

  // Text fields se banana
  factory SoilInputModel.fromStrings({
    required String n,  required String p,  required String k,
    required String temp, required String hum,
    required String ph, required String rain,
  }) => SoilInputModel(
    nitrogen:     double.tryParse(n)    ?? 0,
    phosphorus:   double.tryParse(p)    ?? 0,
    potassium:    double.tryParse(k)    ?? 0,
    temperature:  double.tryParse(temp) ?? 25,
    humidity:     double.tryParse(hum)  ?? 70,
    ph:           double.tryParse(ph)   ?? 7.0,
    rainfall:     double.tryParse(rain) ?? 100,
  );
}