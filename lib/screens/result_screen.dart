import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../config/app_colors.dart';
import '../providers/language_provider.dart';
import '../config/app_localizations.dart';
import '../models/soil_input_model.dart';
import '../models/prediction_model.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../services/federated_learning_service.dart';
import '../widgets/section_card.dart';
import '../widgets/language_switch.dart';

// English → Urdu crop names
const Map<String, String> cropUrdu = {
  'Rice': 'چاول',
  'Maize': 'مکئی',
  'Chickpea': 'چنا',
  'Kidney Beans': 'لوبیا',
  'Pigeon Peas': 'ارہر دال',
  'Moth Beans': 'موٹھ',
  'Mung Bean': 'مونگ',
  'Black Gram': 'ماش',
  'Lentil': 'مسور',
  'Pomegranate': 'انار',
  'Banana': 'کیلا',
  'Mango': 'آم',
  'Grapes': 'انگور',
  'Watermelon': 'تربوز',
  'Muskmelon': 'خربوزہ',
  'Apple': 'سیب',
  'Orange': 'سنترہ',
  'Papaya': 'پپیتا',
  'Coconut': 'ناریل',
  'Cotton': 'کپاس',
  'Jute': 'پٹ سن',
  'Coffee': 'کافی',
};

const Map<String, String> cropEmojis = {
  'Rice': '🌾', 'Maize': '🌽', 'Chickpea': '🫘', 'Kidney Beans': '🫘',
  'Pigeon Peas': '🫘', 'Moth Beans': '🫘', 'Mung Bean': '🫘',
  'Black Gram': '🫘', 'Lentil': '🫘', 'Pomegranate': '🍎',
  'Banana': '🍌', 'Mango': '🥭', 'Grapes': '🍇', 'Watermelon': '🍉',
  'Muskmelon': '🍈', 'Apple': '🍏', 'Orange': '🍊', 'Papaya': '🫧',
  'Coconut': '🥥', 'Cotton': '☁️', 'Jute': '🌿', 'Coffee': '☕',
};

class ResultScreen extends StatefulWidget {
  final PredictionResult result;
  final SoilInputModel input;
  
  const ResultScreen({
    super.key, 
    required this.result, 
    required this.input,
  });
  
  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool _saving = false;
  bool _saved = false;

  @override
  Widget build(BuildContext context) {
    final r = widget.result;
    final isUrdu = Provider.of<LanguageProvider>(context).isUrdu;
    final t = AppLocalizations.of(context)!;
    final emoji = cropEmojis[r.cropName] ?? '🌱';
    final urdu = cropUrdu[r.cropName] ?? r.cropName;
    final conf = (r.confidence * 100).toStringAsFixed(1);
    final auth = context.read<AuthService>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          t.predictionResult,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          LanguageSwitch(
            value: isUrdu,
            onChanged: (val) {
              Provider.of<LanguageProvider>(context, listen: false)
                  .setLanguage(val ? 'ur' : 'en');
            },
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.share, color: AppColors.primary),
            onPressed: () => _shareResult(isUrdu, t, r, conf, urdu, emoji),
            tooltip: isUrdu ? 'نتیجہ شیئر کریں' : 'Share Result',
          ),
          const SizedBox(width: 8),
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.person_outline, size: 12, color: AppColors.primary),
                const SizedBox(width: 4),
                Text(
                  _shortenClientId(auth.currentUser?.clientId),
                  style: const TextStyle(fontSize: 10, color: AppColors.primary),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Main result card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [AppColors.shadow],
              ),
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(emoji, style: const TextStyle(fontSize: 48)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    t.recommendedCrop,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.8),
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isUrdu ? urdu : r.cropName,
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1,
                    ),
                  ),
                  if (isUrdu) ...[
                    const SizedBox(height: 4),
                    Text(
                      r.cropName,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(
                      '$conf% ${t.confidence}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Top 3 Recommendations
            SectionCard(
              title: t.top3Recommendations,
              icon: Icons.emoji_events_outlined,
              child: Column(
                children: r.topThree.asMap().entries.map((entry) {
                  final index = entry.key + 1;
                  final c = entry.value;
                  final pct = (c.confidence * 100).toStringAsFixed(1);
                  final uName = cropUrdu[c.crop] ?? c.crop;
                  final uEmoji = cropEmojis[c.crop] ?? '🌱';
                  
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: _getMedalColor(index),
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  '$index',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: Text(uEmoji, style: const TextStyle(fontSize: 24)),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isUrdu ? uName : c.crop,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  if (isUrdu && c.crop != uName)
                                    Text(
                                      c.crop,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textHint,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '$pct%',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                SizedBox(
                                  width: 80,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value: c.confidence,
                                      backgroundColor: AppColors.border,
                                      valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                                      minHeight: 4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        if (index < r.topThree.length) 
                          const Divider(height: 16, color: AppColors.border),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),

            // Soil Summary
            SectionCard(
              title: t.soilSummary,
              icon: Icons.science_outlined,
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                children: widget.input.toDisplayMap().entries.map((e) =>
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                    ),
                    child: Text(
                      '${e.key}: ${e.value}',
                      style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                    ),
                  ),
                ).toList(),
              ),
            ),
            const SizedBox(height: 16),

            // Privacy Guarantee
            SectionCard(
              title: t.privacyGuarantee,
              icon: Icons.verified_user_outlined,
              titleColor: AppColors.primary,
              child: Container(
                padding: const EdgeInsets.all(8),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.security, color: AppColors.primary, size: 24),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        isUrdu
                          ? 'یہ پیشن گوئی مکمل طور پر آپ کی ڈیوائس پر کی گئی۔\nآپ کی مٹی کی قدریں کسی سرور کو نہیں بھیجی گئیں۔\nصرف ماڈل کے وزن فیڈریٹڈ لرننگ سے شیئر ہوتے ہیں۔'
                          : 'This prediction ran entirely on your device.\nYour soil values were never sent to any server.\nOnly model weights are shared via Federated Learning.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          height: 1.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: (_saving || _saved) ? null : _save,
                    icon: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Icon(_saved ? Icons.check : Icons.save_outlined, size: 18),
                    label: Text(
                      _saved 
                        ? t.saved 
                        : (_saving ? t.saving : t.saveResult),
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _saved ? AppColors.success : AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.refresh, size: 18, color: AppColors.primary),
                    label: Text(
                      t.newPrediction,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.primary, width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  String _shortenClientId(String? clientId) {
    if (clientId == null || clientId.isEmpty) return 'N/A';
    if (clientId.length <= 12) return clientId;
    return '${clientId.substring(0, 10)}...';
  }

  Color _getMedalColor(int index) {
    switch (index) {
      case 1: return const Color(0xFFFFD700);
      case 2: return const Color(0xFFC0C0C0);
      case 3: return const Color(0xFFCD7F32);
      default: return AppColors.primary;
    }
  }

  Future<void> _shareResult(bool isUrdu, AppLocalizations t, PredictionResult r, String conf, String urdu, String emoji) async {
    final cropNameLocal = isUrdu ? urdu : r.cropName;
    final shareText = isUrdu
        ? '''
🌾 *AgroFL پیشن گوئی کا نتیجہ* 🌾

✅ *تجویز کردہ فصل:* $cropNameLocal ($emoji)
📊 *اعتماد:* $conf%

🏆 *بہترین 3 فصلیں:*
${r.topThree.asMap().entries.map((e) {
  final idx = e.key + 1;
  final c = e.value;
  final name = isUrdu ? (cropUrdu[c.crop] ?? c.crop) : c.crop;
  return '$idx. $name (${(c.confidence * 100).toStringAsFixed(1)}%)';
}).join('\n')}

🔒 *رازداری کی ضمانت:* ${t.privacyGuarantee}
📱 AgroFL - فیڈریٹڈ زرعی ذہانت
        '''
        : '''
🌾 *AgroFL Prediction Result* 🌾

✅ *Recommended Crop:* $cropNameLocal ($emoji)
📊 *Confidence:* $conf%

🏆 *Top 3 Recommendations:*
${r.topThree.asMap().entries.map((e) {
  final idx = e.key + 1;
  final c = e.value;
  return '$idx. ${c.crop} (${(c.confidence * 100).toStringAsFixed(1)}%)';
}).join('\n')}

🔒 *Privacy Guarantee:* ${t.privacyGuarantee}
📱 AgroFL - Federated Crop Intelligence
        ''';
    await Share.share(shareText, subject: 'AgroFL Prediction Result');
  }

  // ✅ UPDATED _save method (cleaner, with explicit prediction variable)
  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final auth = context.read<AuthService>();
      final db = context.read<DatabaseService>();
      final fl = context.read<FederatedLearningService>();
      final user = auth.currentUser!;
      final isUrdu = Provider.of<LanguageProvider>(context, listen: false).isUrdu;

      final topThreeConverted = widget.result.topThree.map((c) => 
        TopCropModel(crop: c.crop, confidence: c.confidence)
      ).toList();

      final prediction = PredictionModel(
        userId: user.uid,
        username: user.username,
        clientId: user.clientId,
        clientNumber: user.clientNumber,
        region: user.region,
        cropName: widget.result.cropName,
        cropNameUrdu: cropUrdu[widget.result.cropName] ?? widget.result.cropName,
        confidence: widget.result.confidence,
        topThree: topThreeConverted,
        modelVersion: fl.modelVersion,
        savedAt: DateTime.now(),
      );

      await db.savePrediction(prediction);

      await auth.updateStats(
        trainingRound: fl.round,
        localSamples: fl.localSamples,
        modelVersion: fl.modelVersion,
        lastCrop: widget.result.cropName,
        lastConfidence: widget.result.confidence,
      );

      if (mounted) {
        setState(() { _saving = false; _saved = true; });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isUrdu ? '✅ نتیجہ محفوظ ہو گیا!' : '✅ Result saved!'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${AppLocalizations.of(context)?.error ?? 'Error'}: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }
}