import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_colors.dart';
import '../providers/language_provider.dart';
import '../config/app_localizations.dart';
import '../services/auth_service.dart';
import '../services/federated_learning_service.dart';
import '../widgets/language_switch.dart';
import 'dashboard_tab.dart';
import 'soil_input_tab.dart';
import 'history_tab.dart';
import 'profile_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;
  late final List<Widget> _screens;
  bool _isInitializing = true;
  String? _initError;

  @override
  void initState() {
    super.initState();
    _screens = const [
      DashboardTab(),
      SoilInputTab(),
      HistoryTab(),
      ProfileTab(),
    ];
    _initializeModel();
  }

  Future<void> _initializeModel() async {
    setState(() {
      _isInitializing = true;
      _initError = null;
    });

    try {
      final auth = context.read<AuthService>();
      final fl = context.read<FederatedLearningService>();
      final user = auth.currentUser;

      if (user != null && user.clientId != null && user.clientId!.isNotEmpty) {
        await fl.initialize(user.clientId!);
        fl.setUserId(user.uid);
        fl.listenGlobalModelUpdates();
        debugPrint('✅ Model initialized for client: ${user.clientId}');
      } else {
        throw Exception('User clientId not available');
      }
    } catch (e) {
      debugPrint('❌ Model initialization failed: $e');
      setState(() {
        _initError = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isInitializing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final fl = context.watch<FederatedLearningService>();
    final isUrdu = Provider.of<LanguageProvider>(context).isUrdu;
    final t = AppLocalizations.of(context)!;

    if (_isInitializing) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(color: AppColors.primary),
              const SizedBox(height: 16),
              Text(isUrdu ? 'ماڈل لوڈ ہو رہا ہے...' : 'Loading model...',
                  style: TextStyle(color: AppColors.textSecondary)),
            ],
          ),
        ),
      );
    }

    if (_initError != null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 48),
              const SizedBox(height: 16),
              Text(isUrdu ? 'ماڈل شروع کرنے میں ناکامی' : 'Failed to initialize model',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(_initError!,
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  textAlign: TextAlign.center),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _initializeModel,
                child: Text(isUrdu ? 'دوبارہ کوشش کریں' : 'Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Center(
                child: Icon(Icons.agriculture, color: Colors.white, size: 18),
              ),
            ),
            const SizedBox(width: 8),
            // ✅ Prevent overflow on small screens
            Flexible(
              child: Text(
                t.appName,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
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
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              gradient: fl.isSyncing
                  ? AppColors.accentGradient
                  : AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(20),
            ),
            child: fl.isSyncing
                ? Row(
                    children: [
                      const SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation(Colors.white))),
                      const SizedBox(width: 6),
                      Text(isUrdu ? 'ہم آہنگ ہو رہا ہے' : 'Syncing',
                          style: const TextStyle(fontSize: 10, color: Colors.white)),
                    ],
                  )
                : Row(
                    children: [
                      const Icon(Icons.memory, size: 12, color: Colors.white),
                      const SizedBox(width: 4),
                      Text(fl.modelVersion,
                          style: const TextStyle(fontSize: 10, color: Colors.white)),
                    ],
                  ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(0.5),
          child: Container(
            height: 0.5,
            color: AppColors.border.withValues(alpha: 0.5),
          ),
        ),
      ),
      body: _screens[_tab],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [AppColors.shadow],
        ),
        child: BottomNavigationBar(
          currentIndex: _tab,
          onTap: (i) => setState(() => _tab = i),
          backgroundColor: Colors.white,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.textHint,
          type: BottomNavigationBarType.fixed,
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.dashboard_outlined),
              activeIcon: const Icon(Icons.dashboard),
              label: t.dashboard,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.agriculture_outlined),
              activeIcon: const Icon(Icons.agriculture),
              label: t.predict,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.history_outlined),
              activeIcon: const Icon(Icons.history),
              label: t.history,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.person_outline),
              activeIcon: const Icon(Icons.person),
              label: t.profile,
            ),
          ],
        ),
      ),
    );
  }
}