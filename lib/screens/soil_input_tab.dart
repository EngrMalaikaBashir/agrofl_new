import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import '../config/app_colors.dart';
import '../providers/language_provider.dart';
import '../config/app_localizations.dart';
import '../models/soil_input_model.dart';
import '../services/federated_learning_service.dart';
import 'result_screen.dart';

class SoilInputTab extends StatefulWidget {
  const SoilInputTab({super.key});
  
  @override
  State<SoilInputTab> createState() => _SoilInputTabState();
}

class _SoilInputTabState extends State<SoilInputTab> {
  final _n = TextEditingController();
  final _p = TextEditingController();
  final _k = TextEditingController();
  final _temp = TextEditingController();
  final _humidity = TextEditingController();
  final _ph = TextEditingController();
  final _rainfall = TextEditingController();
  
  bool _loading = false;
  File? _soilImage;
  bool _imageError = false;
  String? _imageErrorMessage;
  bool _isValidSoil = false;
  Map<String, double> _extractedValues = {};
  bool _extracted = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final isUrdu = Provider.of<LanguageProvider>(context).isUrdu;
    final t = AppLocalizations.of(context)!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPrivacyNotice(isUrdu, t),
          const SizedBox(height: 24),

          // Soil Nutrients Section
          _sectionHeader(isUrdu ? 'مٹی کے غذائی اجزاء' : 'Soil Nutrients', Icons.science_outlined, isUrdu),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildInputField(label: isUrdu ? 'نائیٹروجن (N)' : 'Nitrogen (N)', controller: _n, hint: 'kg/ha', helper: '0–140', icon: Icons.grass)),
              const SizedBox(width: 12),
              Expanded(child: _buildInputField(label: isUrdu ? 'فاسفورس (P)' : 'Phosphorus (P)', controller: _p, hint: 'kg/ha', helper: '5–145', icon: Icons.water_drop)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildInputField(label: isUrdu ? 'پوٹاشیم (K)' : 'Potassium (K)', controller: _k, hint: 'kg/ha', helper: '5–205', icon: Icons.bubble_chart)),
              const SizedBox(width: 12),
              Expanded(child: _buildInputField(label: isUrdu ? 'پی ایچ لیول' : 'pH Level', controller: _ph, hint: '0–14', helper: '3.5–9.9', icon: Icons.opacity)),
            ],
          ),
          const SizedBox(height: 24),

          _sectionHeader(isUrdu ? 'موسمی حالات' : 'Climate Conditions', Icons.wb_sunny_outlined, isUrdu),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildInputField(label: isUrdu ? 'درجہ حرارت' : 'Temperature', controller: _temp, hint: '°C', helper: '8–44°C', icon: Icons.thermostat)),
              const SizedBox(width: 12),
              Expanded(child: _buildInputField(label: isUrdu ? 'نمی' : 'Humidity', controller: _humidity, hint: '%', helper: '14–100%', icon: Icons.water)),
            ],
          ),
          const SizedBox(height: 12),
          _buildInputField(label: isUrdu ? 'بارش' : 'Rainfall', controller: _rainfall, hint: 'mm/year', helper: '20–300mm', icon: Icons.grain),
          const SizedBox(height: 24),

          // Soil Image Section
          _sectionHeader(isUrdu ? 'مٹی کی تصویر' : 'Soil Image', Icons.camera_alt_outlined, isUrdu),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(color: Colors.orange.shade50, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.orange.shade200)),
            child: Row(children: [
              const Icon(Icons.info_outline, color: Colors.orange, size: 16),
              const SizedBox(width: 8),
              Expanded(child: Text(isUrdu ? 'صرف کیمرہ استعمال کریں — گیلری سے تصویر اپ لوڈ نہیں ہو سکتی' : 'Camera only — gallery upload not allowed', style: const TextStyle(fontSize: 11, color: Colors.orange))),
            ]),
          ),
          const SizedBox(height: 12),

          _soilImage != null
              ? Stack(children: [
                  ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.file(_soilImage!, height: 160, width: double.infinity, fit: BoxFit.cover)),
                  Positioned(top: 8, right: 8, child: GestureDetector(onTap: () => setState(() { _soilImage = null; _extracted = false; _isValidSoil = false; _extractedValues.clear(); }), child: Container(padding: const EdgeInsets.all(6), decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle), child: const Icon(Icons.close, color: Colors.white, size: 16)))),
                ])
              : GestureDetector(
                  onTap: _openCamera,
                  child: Container(
                    height: 140,
                    decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.primary.withValues(alpha: 0.3), width: 1.5)),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), shape: BoxShape.circle), child: Icon(Icons.camera_alt, color: AppColors.primary, size: 32)),
                      const SizedBox(height: 12),
                      Text(isUrdu ? 'مٹی کی تصویر لیں' : 'Take soil photo', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.primary)),
                      Text(isUrdu ? 'صرف کیمرہ' : 'Camera only', style: const TextStyle(fontSize: 10, color: AppColors.textHint)),
                    ]),
                  ),
                ),

          if (_imageError)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _imageErrorMessage ?? (isUrdu ? 'براہ کرم مٹی کی تصویر لیں' : 'Please capture a valid soil image'),
                style: const TextStyle(color: AppColors.error, fontSize: 12),
              ),
            ),
          if (_soilImage != null && !_isValidSoil)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                isUrdu ? '❌ یہ مٹی کی تصویر نہیں لگتی۔ براہ کرم صرف مٹی کی تصویر لیں' : '❌ This does not look like soil. Please capture only soil image.',
                style: const TextStyle(color: AppColors.error, fontSize: 12),
              ),
            ),

          const SizedBox(height: 28),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _loading ? null : _predict,
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), elevation: 2),
              child: _loading
                  ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                  : Row(mainAxisAlignment: MainAxisAlignment.center, children: [const Icon(Icons.play_arrow, size: 22), const SizedBox(width: 8), Text(t.runPrediction, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: 0.5))]),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              isUrdu ? '✓ مٹی کا ڈیٹا کبھی سرور نہیں جاتا' : '✓ Soil data never leaves your device',
              style: TextStyle(fontSize: 11, color: AppColors.textHint),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // Helper widgets
  Widget _buildPrivacyNotice(bool isUrdu, AppLocalizations t) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [AppColors.primary.withValues(alpha: 0.1), AppColors.primary.withValues(alpha: 0.05)]),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.15), shape: BoxShape.circle), child: const Icon(Icons.shield_outlined, color: AppColors.primary, size: 20)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(isUrdu ? 'آپ کا ڈیٹا آلہ پر محفوظ رہتا ہے' : 'Data stays on your device', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.primary)),
            const SizedBox(height: 2),
            Text(t.dataNeverLeaves, style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          ])),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title, IconData icon, bool isUrdu) {
    return Row(children: [
      Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: AppColors.primary, size: 18)),
      const SizedBox(width: 10),
      Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
    ]);
  }

  Widget _buildInputField({required String label, required TextEditingController controller, required String hint, required String helper, required IconData icon}) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border.withValues(alpha: 0.5)), boxShadow: [AppColors.shadowLight]),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: AppColors.primary, size: 18),
          labelText: label,
          hintText: hint,
          helperText: helper,
          helperStyle: TextStyle(fontSize: 10, color: AppColors.textHint),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        ),
      ),
    );
  }

  Future<void> _openCamera() async {
    final picker = ImagePicker();
    final photo = await picker.pickImage(source: ImageSource.camera, imageQuality: 70, maxWidth: 800);
    if (photo != null) {
      setState(() {
        _soilImage = File(photo.path);
        _imageError = false;
        _imageErrorMessage = null;
        _isValidSoil = false;
        _extracted = false;
      });
      await _validateAndExtract();
    }
  }

  Future<void> _validateAndExtract() async {
    if (_soilImage == null) return;
    setState(() => _loading = true);
    try {
      final rawBytes = await _soilImage!.readAsBytes();
      final bytes = Uint8List.fromList(rawBytes);
      final isSoil = _isSoilImage(bytes);
      if (!isSoil) {
        setState(() {
          _isValidSoil = false;
          _imageError = true;
          _imageErrorMessage = 'This image does not look like soil. Please capture only soil.';
          _soilImage = null;
        });
        return;
      }
      setState(() => _isValidSoil = true);
      await _extractAllParametersFromImage();
      setState(() => _extracted = true);
    } catch (e) {
      setState(() {
        _imageError = true;
        _imageErrorMessage = 'Analysis failed: $e';
        _soilImage = null;
      });
    } finally {
      setState(() => _loading = false);
    }
  }

bool _isSoilImage(Uint8List imageBytes) {
  final image = img.decodeImage(imageBytes);
  if (image == null) return false;
  
  int total = image.width * image.height;
  int soilColorCount = 0;
  int unnaturalColorCount = 0;
  int uniformAreaPixels = 0;
  int edgePixels = 0;
  
  List<List<int>> gray = List.generate(image.height, (_) => List.filled(image.width, 0));
  
  for (int y = 0; y < image.height; y++) {
    for (int x = 0; x < image.width; x++) {
      final p = image.getPixel(x, y);
      final r = p.r;
      final g = p.g;
      final b = p.b;
      final avg = (r + g + b) / 3;
      gray[y][x] = avg.toInt();
      
      // Soil colors: brown, dark brown, reddish, olive
      bool isBrown = (r > 60 && r < 180 && g > 40 && g < 140 && b > 20 && b < 100);
      bool isDarkBrown = (r > 30 && r < 100 && g > 20 && g < 70 && b > 10 && b < 50);
      bool isReddish = (r > 80 && r < 200 && g > 40 && g < 120 && b > 20 && b < 70);
      bool isOlive = (r > 50 && r < 130 && g > 50 && g < 120 && b > 30 && b < 80);
      
      if (isBrown || isDarkBrown || isReddish || isOlive) soilColorCount++;
      
      // Unnatural colors: bright, blue, neon green, pure red, gray
      bool tooBright = avg > 210;
      bool tooBlue = (b > r * 1.5 && b > g * 1.5);
      bool tooGreen = (g > r * 1.5 && g > b * 1.5 && g > 120);
      bool tooRed = (r > g * 1.5 && r > b * 1.5 && r > 150);
      bool grayish = (r - g).abs() < 15 && (g - b).abs() < 15 && avg > 100 && avg < 210;
      
      if (tooBright || tooBlue || tooGreen || tooRed || grayish) unnaturalColorCount++;
      
      // Uniform area (screens, walls)
      if (x > 0 && y > 0 && x < image.width-1 && y < image.height-1) {
        int localVar = (gray[y][x] - gray[y-1][x]).abs() + (gray[y][x] - gray[y+1][x]).abs() +
                       (gray[y][x] - gray[y][x-1]).abs() + (gray[y][x] - gray[y][x+1]).abs();
        if (localVar < 5) uniformAreaPixels++;
      }
      
      // Edge detection (text, sharp objects)
      if (x > 0 && y > 0) {
        int dx = (gray[y][x] - gray[y][x-1]).abs();
        int dy = (gray[y][x] - gray[y-1][x]).abs();
        if (dx > 30 || dy > 30) edgePixels++;
      }
    }
  }
  
  double soilRatio = soilColorCount / total;
  double unnaturalRatio = unnaturalColorCount / total;
  double uniformRatio = uniformAreaPixels / total;
  double edgeRatio = edgePixels / total;
  
  // Strict thresholds: >40% soil, <10% unnatural, <20% uniform, <15% edges
  bool isSoil = (soilRatio > 0.40) && 
                (unnaturalRatio < 0.10) && 
                (uniformRatio < 0.20) && 
                (edgeRatio < 0.15);
                
  return isSoil;
}

  Future<void> _extractAllParametersFromImage() async {
    // Simulate ML extraction (replace with real model later)
    await Future.delayed(const Duration(milliseconds: 500));
    final random = DateTime.now().millisecondsSinceEpoch % 1000;
    setState(() {
      _extractedValues = {
        'N': 60 + (random % 80),
        'P': 40 + (random % 60),
        'K': 50 + (random % 70),
        'pH': 6.5 + ((random % 30) / 100),
        'temp': 25 + (random % 10),
        'humidity': 60 + (random % 30),
        'rainfall': 150 + (random % 100),
      };
      _n.text = _extractedValues['N']!.toStringAsFixed(1);
      _p.text = _extractedValues['P']!.toStringAsFixed(1);
      _k.text = _extractedValues['K']!.toStringAsFixed(1);
      _ph.text = _extractedValues['pH']!.toStringAsFixed(1);
      _temp.text = _extractedValues['temp']!.toStringAsFixed(0);
      _humidity.text = _extractedValues['humidity']!.toStringAsFixed(0);
      _rainfall.text = _extractedValues['rainfall']!.toStringAsFixed(0);
    });
  }

  Future<void> _predict() async {
    bool hasManual = _n.text.isNotEmpty && _p.text.isNotEmpty && _k.text.isNotEmpty &&
                     _ph.text.isNotEmpty && _temp.text.isNotEmpty && 
                     _humidity.text.isNotEmpty && _rainfall.text.isNotEmpty;
    bool hasValidImage = (_soilImage != null && _isValidSoil && _extracted);

    if (!hasManual && !hasValidImage) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please either capture a valid soil image or fill all manual fields.'), backgroundColor: AppColors.error),
      );
      return;
    }

    final nVal = _n.text.isNotEmpty ? double.parse(_n.text) : (_extractedValues['N'] ?? 50);
    final pVal = _p.text.isNotEmpty ? double.parse(_p.text) : (_extractedValues['P'] ?? 40);
    final kVal = _k.text.isNotEmpty ? double.parse(_k.text) : (_extractedValues['K'] ?? 50);
    final phVal = _ph.text.isNotEmpty ? double.parse(_ph.text) : (_extractedValues['pH'] ?? 6.5);
    final tempVal = _temp.text.isNotEmpty ? double.parse(_temp.text) : (_extractedValues['temp'] ?? 25);
    final humVal = _humidity.text.isNotEmpty ? double.parse(_humidity.text) : (_extractedValues['humidity'] ?? 60);
    final rainVal = _rainfall.text.isNotEmpty ? double.parse(_rainfall.text) : (_extractedValues['rainfall'] ?? 150);

    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      final fl = context.read<FederatedLearningService>();
      final input = SoilInputModel.fromDoubles(
        n: nVal, p: pVal, k: kVal, ph: phVal,
        temp: tempVal, hum: humVal, rain: rainVal,
      );
      final result = fl.predict(input);
      fl.trainAndMaybeSync(input);
      if (mounted) {
        Navigator.push(context, MaterialPageRoute(builder: (_) => ResultScreen(result: result, input: input)));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _n.dispose(); _p.dispose(); _k.dispose(); _ph.dispose();
    _temp.dispose(); _humidity.dispose(); _rainfall.dispose();
    super.dispose();
  }
}