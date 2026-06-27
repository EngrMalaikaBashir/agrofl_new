import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_colors.dart';
import '../providers/language_provider.dart';
import '../config/app_localizations.dart';
import '../models/prediction_model.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';

const _emojis = {
  'Rice': '🌾', 'Maize': '🌽', 'Cotton': '☁️', 'Jute': '🌿',
  'Mango': '🥭', 'Banana': '🍌', 'Grapes': '🍇', 'Watermelon': '🍉',
  'Chickpea': '🫘', 'Lentil': '🫘', 'Apple': '🍏', 'Orange': '🍊',
  'Coconut': '🥥', 'Papaya': '🫧', 'Pomegranate': '🍎',
};

class HistoryTab extends StatefulWidget {
  const HistoryTab({super.key});
  
  @override
  State<HistoryTab> createState() => _HistoryTabState();
}

class _HistoryTabState extends State<HistoryTab> {
  List<PredictionModel>? _list;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    if (!mounted) return;
    setState(() { 
      _loading = true; 
      _error = null; 
    });
    try {
      final auth = context.read<AuthService>();
      final db   = context.read<DatabaseService>();
      if (auth.currentUser == null) {
        if (mounted) {
          setState(() { 
            _list = []; 
            _loading = false; 
          });
        }
        return;
      }
      final list = await db.getUserPredictions(auth.currentUser!.uid);
      if (mounted) {
        setState(() { 
          _list = list; 
          _loading = false; 
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() { 
          _list = []; 
          _loading = false; 
          _error = e.toString(); 
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isUrdu = Provider.of<LanguageProvider>(context).isUrdu;
    final t = AppLocalizations.of(context)!;
    
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation(AppColors.primary),
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: AppColors.error, size: 48),
              const SizedBox(height: 16),
              Text(
                _error!,
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _fetch,
                icon: const Icon(Icons.refresh, size: 18),
                label: Text(t.refresh),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final list = _list ?? [];

    return RefreshIndicator(
      onRefresh: _fetch,
      color: AppColors.primary,
      child: list.isEmpty
        ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.border.withValues(alpha: 0.3),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.history,
                    color: AppColors.textHint,
                    size: 40,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  t.noPredictions,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: _fetch,
                  icon: const Icon(Icons.refresh, size: 18),
                  label: Text(t.refresh),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          )
        : ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Header
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                child: Row(
                  children: [
                    const Icon(Icons.history, color: AppColors.primary, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      '${list.length} ${t.predictions}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: _fetch,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.border.withValues(alpha: 0.3),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.refresh,
                          color: AppColors.primary,
                          size: 18,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  t.loadedFromFirebase,
                  style: const TextStyle(fontSize: 11, color: AppColors.textHint),
                ),
              ),
              const SizedBox(height: 16),
              ...list.map((item) => _card(item, isUrdu)),
            ],
          ),
    );
  }

  Widget _card(PredictionModel item, bool isUrdu) {
    final emoji = _emojis[item.cropName] ?? '🌱';
    final pct = (item.confidence * 100).toStringAsFixed(1);

    return Dismissible(
      key: Key(item.id ?? '${item.cropName}_${item.savedAt.toString()}'),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 12),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline, color: AppColors.error, size: 28),
      ),
      onDismissed: (_) async {
        if (item.id != null && item.id!.isNotEmpty) {
          await context.read<DatabaseService>().deletePrediction(item.id!);
          if (mounted) {
            setState(() => _list?.remove(item));
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  isUrdu ? 'پیشگوئی حذف کر دی گئی' : 'Prediction deleted',
                  style: const TextStyle(color: Colors.white),
                ),
                backgroundColor: AppColors.success,
                duration: const Duration(seconds: 2),
              ),
            );
          }
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
          boxShadow: [AppColors.shadowLight],
        ),
        child: Row(
          children: [
            // Emoji
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(emoji, style: const TextStyle(fontSize: 28)),
              ),
            ),
            const SizedBox(width: 14),
            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.cropName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '$pct%',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.access_time, size: 12, color: AppColors.textHint),
                      const SizedBox(width: 4),
                      Text(
                        _fmt(item.savedAt, isUrdu),
                        style: const TextStyle(fontSize: 11, color: AppColors.textHint),
                      ),
                      const SizedBox(width: 12),
                      Icon(Icons.memory, size: 12, color: AppColors.textHint),
                      const SizedBox(width: 4),
                      Text(
                        item.modelVersion,
                        style: const TextStyle(fontSize: 11, color: AppColors.textHint),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _fmt(DateTime dt, bool isUrdu) {
    final d = DateTime.now().difference(dt);
    
    if (isUrdu) {
      if (d.inMinutes < 60) return '${d.inMinutes} منٹ پہلے';
      if (d.inHours < 24) return '${d.inHours} گھنٹے پہلے';
      if (d.inDays < 7) return '${d.inDays} دن پہلے';
      return '${dt.day}/${dt.month}/${dt.year}';
    } else {
      if (d.inMinutes < 60) return '${d.inMinutes} ${d.inMinutes == 1 ? 'minute' : 'minutes'} ago';
      if (d.inHours < 24) return '${d.inHours} ${d.inHours == 1 ? 'hour' : 'hours'} ago';
      if (d.inDays < 7) return '${d.inDays} ${d.inDays == 1 ? 'day' : 'days'} ago';
      return '${dt.day}/${dt.month}/${dt.year}';
    }
  }
}