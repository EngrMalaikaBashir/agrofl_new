import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:tflite_flutter/tflite_flutter.dart' as tfl;
import 'dart:io';
import 'dart:typed_data';
import 'package:image/image.dart' as img;

class SoilImageCapture extends StatefulWidget {
  final Function(double, double, double) onImageAnalyzed;
  final bool showUrdu;

  const SoilImageCapture({
    super.key,
    required this.onImageAnalyzed,
    this.showUrdu = true,
  });

  @override
  State<SoilImageCapture> createState() => _SoilImageCaptureState();
}

class _SoilImageCaptureState extends State<SoilImageCapture> {
  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  bool _isCameraReady = false;
  bool _isAnalyzing = false;
  File? _capturedImage;
  
  double _colorIndex = 0.0;
  double _textureScore = 0.0;
  double _moistureEstimate = 0.0;
  bool _hasResults = false;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras != null && _cameras!.isNotEmpty) {
        _cameraController = CameraController(
          _cameras![0],
          ResolutionPreset.medium,
        );
        await _cameraController!.initialize();
        if (mounted) {
          setState(() {
            _isCameraReady = true;
          });
        }
      }
    } catch (e) {
      debugPrint('Camera error: $e');
    }
  }

  Future<void> _captureAndAnalyze() async {
    if (_cameraController == null || !_isCameraReady) return;
    
    setState(() {
      _isAnalyzing = true;
    });

    try {
      // Capture image
      final XFile picture = await _cameraController!.takePicture();
      final File imageFile = File(picture.path);
      
      setState(() {
        _capturedImage = imageFile;
      });
      
      // Analyze soil image
      await _analyzeSoilImage(imageFile);
      
    } catch (e) {
      debugPrint('Capture error: $e');
      _showError('Failed to capture image');
    } finally {
      setState(() {
        _isAnalyzing = false;
      });
    }
  }

  Future<void> _analyzeSoilImage(File imageFile) async {
    try {
      // Read image
      final bytes = await imageFile.readAsBytes();
      final image = img.decodeImage(bytes);
      
      if (image == null) return;
      
      // Calculate Color Index (brown/dark soil vs green vegetation)
      int brownPixelCount = 0;
      int darkPixelCount = 0;
      int totalPixels = image.width * image.height;
      
      for (int y = 0; y < image.height; y++) {
        for (int x = 0; x < image.width; x++) {
          final pixel = image.getPixel(x, y);
          final r = pixel.r;
          final g = pixel.g;
          final b = pixel.b;
          
          // Brown soil detection (reddish-brown range)
          if (r > 80 && r < 180 && g > 40 && g < 120 && b > 20 && b < 80) {
            brownPixelCount++;
          }
          
          // Dark soil (fertile soil is darker)
          if ((r + g + b) / 3 < 100) {
            darkPixelCount++;
          }
        }
      }
      
      // Calculate scores
      final brownRatio = brownPixelCount / totalPixels;
      final darkRatio = darkPixelCount / totalPixels;
      
      // Color Index: based on brown soil ratio
      _colorIndex = brownRatio.clamp(0.0, 1.0);
      
      // Texture Score: based on image variance (roughness)
      _textureScore = _calculateTextureScore(image);
      
      // Moisture Estimate: dark soil indicates moisture
      _moistureEstimate = darkRatio.clamp(0.0, 1.0);
      
      // Check if image is NOT soil (too green means vegetation, not soil)
      final isSoil = _isValidSoilImage(image);
      
      if (!isSoil) {
        _showError('Please capture soil image only! No plants/vegetation allowed.');
        setState(() {
          _hasResults = false;
          _capturedImage = null;
        });
        return;
      }
      
      setState(() {
        _hasResults = true;
      });
      
      // Send results back
      widget.onImageAnalyzed(_colorIndex, _textureScore, _moistureEstimate);
      
    } catch (e) {
      debugPrint('Analysis error: $e');
      _showError('Analysis failed');
    }
  }
  
  double _calculateTextureScore(img.Image image) {
    // Calculate variance for texture
    double total = 0;
    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        final pixel = image.getPixel(x, y);
        total += (pixel.r + pixel.g + pixel.b) / 3;
      }
    }
    final mean = total / (image.width * image.height);
    
    double variance = 0;
    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        final pixel = image.getPixel(x, y);
        final val = (pixel.r + pixel.g + pixel.b) / 3;
        variance += (val - mean) * (val - mean);
      }
    }
    variance = variance / (image.width * image.height);
    
    // Normalize variance (higher variance = more texture)
    return (variance / 5000).clamp(0.0, 1.0);
  }
  
  bool _isValidSoilImage(img.Image image) {
    // Check if image contains mostly soil (not green vegetation)
    int greenPixelCount = 0;
    int totalPixels = image.width * image.height;
    
    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        final pixel = image.getPixel(x, y);
        final r = pixel.r;
        final g = pixel.g;
        final b = pixel.b;
        
        // Green vegetation detection (high green, low red/blue)
        if (g > 100 && g > r * 1.2 && g > b * 1.2) {
          greenPixelCount++;
        }
      }
    }
    
    final greenRatio = greenPixelCount / totalPixels;
    
    // Allow max 10% green (soil can have small grass)
    // More than 10% green means vegetation, not soil
    return greenRatio < 0.10;
  }
  
  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _retakeImage() async {
    setState(() {
      _capturedImage = null;
      _hasResults = false;
      _colorIndex = 0;
      _textureScore = 0;
      _moistureEstimate = 0;
    });
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final u = widget.showUrdu;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title
        Row(
          children: [
            Icon(Icons.camera_alt, color: Colors.green[700], size: 20),
            const SizedBox(width: 8),
            Text(
              u ? 'تصویر کا تجزیہ - صرف مٹی' : 'Image Analysis - Soil Only',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2A5A25),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.amber[50],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.amber, width: 1),
          ),
          child: Row(
            children: [
              Icon(Icons.warning_amber, color: Colors.amber[700], size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  u 
                    ? '⚠️ صرف مٹی کی تصویر لیں! پودوں یا سبزے کی تصویر قبول نہیں ہوگی۔'
                    : '⚠️ Capture ONLY soil image! Plant/vegetation images will NOT be accepted.',
                  style: const TextStyle(fontSize: 12, color: Colors.brown),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        
        // Camera preview or captured image
        Container(
          height: 300,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey[400]!),
          ),
          child: _capturedImage == null
              ? _isCameraReady && _cameraController != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: CameraPreview(_cameraController!),
                    )
                  : Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const CircularProgressIndicator(),
                          const SizedBox(height: 8),
                          Text(u ? 'کیمرہ شروع ہو رہا ہے...' : 'Starting camera...'),
                        ],
                      ),
                    )
              : ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.file(_capturedImage!, fit: BoxFit.cover),
                ),
        ),
        
        const SizedBox(height: 16),
        
        // Buttons
        Row(
          children: [
            if (_capturedImage != null)
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _retakeImage,
                  icon: const Icon(Icons.refresh),
                  label: Text(u ? 'دوبارہ لیں' : 'Retake'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            if (_capturedImage == null)
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _isAnalyzing ? null : _captureAndAnalyze,
                  icon: _isAnalyzing
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.camera),
                  label: Text(u ? 'تصویر لیں' : 'Capture Image'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2A5A25),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            const SizedBox(width: 12),
            if (_capturedImage != null)
              Expanded(
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(u ? '✅ قبول شدہ' : '✅ Accepted'),
                ),
              ),
          ],
        ),
        
        if (_hasResults) ...[
          const SizedBox(height: 20),
          // Results
          _buildResultTile(
            u ? 'رنگ اشاریہ' : 'Color Index',
            _colorIndex,
            Icons.palette,
          ),
          const SizedBox(height: 8),
          _buildResultTile(
            u ? 'ساخت' : 'Texture Score',
            _textureScore,
            Icons.grain,
          ),
          const SizedBox(height: 8),
          _buildResultTile(
            u ? 'نمی اندازہ' : 'Moisture Estimate',
            _moistureEstimate,
            Icons.water_drop,
          ),
        ],
      ],
    );
  }
  
  Widget _buildResultTile(String label, double value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFF2A5A25), size: 18),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
              ),
              const Spacer(),
              Text(
                '${(value * 100).toInt()}%',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2A5A25),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: value,
              backgroundColor: Colors.grey[300],
              valueColor: const AlwaysStoppedAnimation(Color(0xFF2A5A25)),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }
}