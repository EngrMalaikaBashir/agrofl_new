
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_colors.dart';
import '../providers/language_provider.dart';
import '../config/app_localizations.dart';
import '../services/auth_service.dart';
import '../services/federated_learning_service.dart';
import '../widgets/section_card.dart';
import '../widgets/stat_chip.dart';

class DashboardTab extends StatelessWidget {
  const DashboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final fl = context.watch<FederatedLearningService>();
    final user = auth.currentUser;
    final isUrdu = Provider.of<LanguageProvider>(context).isUrdu;
    final t = AppLocalizations.of(context)!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ✅ Fixed Welcome Section – proper icon alignment
          Container(
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [AppColors.shadow],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  // ✅ CircleAvatar – perfectly centered
                  Container(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                    ),
                    child: CircleAvatar(
                      radius: 26,
                      backgroundColor: Colors.white,
                      child: Text(
                        _getInitials(user?.username ?? 'U'),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${t.welcome}, ${user?.username ?? ''}!',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.location_on, size: 12, color: Colors.white70),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                '${user?.region ?? ''} — ${_shortenClientId(user?.clientId)}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.white.withValues(alpha: 0.85),
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Stats Row – responsive
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 500) {
                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: StatChip(label: t.trainingRounds, value: '${fl.round}', icon: Icons.loop, color: AppColors.primary)),
                        const SizedBox(width: 10),
                        Expanded(child: StatChip(label: t.modelVersion, value: fl.modelVersion, icon: Icons.memory, color: AppColors.secondary)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(child: StatChip(label: t.localSamples, value: '${fl.localSamples}', icon: Icons.dataset_outlined, color: AppColors.secondaryLight)),
                        const SizedBox(width: 10),
                        Expanded(child: StatChip(label: t.privacyProtected, value: isUrdu ? 'محفوظ' : 'Protected', icon: Icons.shield_outlined, color: AppColors.primary)),
                      ],
                    ),
                  ],
                );
              } else {
                return Row(
                  children: [
                    Expanded(child: StatChip(label: t.trainingRounds, value: '${fl.round}', icon: Icons.loop, color: AppColors.primary)),
                    const SizedBox(width: 10),
                    Expanded(child: StatChip(label: t.modelVersion, value: fl.modelVersion, icon: Icons.memory, color: AppColors.secondary)),
                    const SizedBox(width: 10),
                    Expanded(child: StatChip(label: t.localSamples, value: '${fl.localSamples}', icon: Icons.dataset_outlined, color: AppColors.secondaryLight)),
                    const SizedBox(width: 10),
                    Expanded(child: StatChip(label: t.privacyProtected, value: isUrdu ? 'محفوظ' : 'Protected', icon: Icons.shield_outlined, color: AppColors.primary)),
                  ],
                );
              }
            },
          ),
          const SizedBox(height: 20),

          // Federated Status Card
          SectionCard(
            title: t.federatedStatus,
            icon: Icons.hub_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.onlyWeights, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                const SizedBox(height: 14),
                _progress(isUrdu ? 'مقامی ٹریننگ راؤنڈز' : 'Local Training Rounds', fl.round, 100),
                const SizedBox(height: 12),
                _progress(isUrdu ? 'سرور کو بھیجے گئے وزن' : 'Weights Sent to Server', (fl.round / 10).floor(), 20),
                if (fl.lastSync != null) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(Icons.sync, size: 14, color: AppColors.success),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          '${t.lastSync}: ${_ago(fl.lastSync!, isUrdu)}',
                          style: const TextStyle(fontSize: 11, color: AppColors.success),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Privacy Checklist
          SectionCard(
            title: t.privacyProtections,
            icon: Icons.verified_user_outlined,
            titleColor: AppColors.primary,
            child: Column(
              children: [
                _privacyItem(isUrdu ? 'مٹی کا ڈیٹا آلہ پر رہتا ہے' : 'Soil data stays on your device', Icons.check_circle),
                _privacyItem(isUrdu ? 'صرف ماڈل کے وزن منتقل ہوتے ہیں' : 'Only model weights are transmitted', Icons.check_circle),
                _privacyItem(isUrdu ? 'ڈیفرینشل پرائویسی لاگو ہے' : 'Differential privacy noise is applied', Icons.check_circle),
                _privacyItem(isUrdu ? 'وزن میں کوئی صارف کی شناخت نہیں' : 'No user identity in weights', Icons.check_circle),
                _privacyItem(isUrdu ? 'فیڈ ای وی جی جمع کیا جاتا ہے' : 'FedAvg aggregation is used', Icons.check_circle),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getInitials(String username) {
    if (username.isEmpty) return 'U';
    return username.substring(0, 1).toUpperCase();
  }

  String _shortenClientId(String? clientId) {
    if (clientId == null || clientId.isEmpty) return 'N/A';
    if (clientId.length <= 12) return clientId;
    return '${clientId.substring(0, 10)}...';
  }

  Widget _progress(String label, int val, int max) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(child: Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary))),
            const SizedBox(width: 8),
            Text('$val / $max', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: (val / max).clamp(0.0, 1.0),
            backgroundColor: AppColors.border,
            valueColor: const AlwaysStoppedAnimation(AppColors.primary),
            minHeight: 6,
          ),
        ),
      ],
    );
  }

  Widget _privacyItem(String text, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: AppColors.success, size: 18),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary))),
        ],
      ),
    );
  }

  String _ago(DateTime dt, bool isUrdu) {
    final d = DateTime.now().difference(dt);
    if (isUrdu) {
      if (d.inMinutes < 60) return '${d.inMinutes} منٹ پہلے';
      if (d.inHours < 24) return '${d.inHours} گھنٹے پہلے';
      if (d.inDays < 7) return '${d.inDays} دن پہلے';
      return '${dt.day}/${dt.month}/${dt.year}';
    } else {
      if (d.inMinutes < 60) return '${d.inMinutes} minute${d.inMinutes == 1 ? '' : 's'} ago';
      if (d.inHours < 24) return '${d.inHours} hour${d.inHours == 1 ? '' : 's'} ago';
      if (d.inDays < 7) return '${d.inDays} day${d.inDays == 1 ? '' : 's'} ago';
      return '${dt.day}/${dt.month}/${dt.year}';
    }
  }
}