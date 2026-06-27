import 'package:flutter/material.dart';
import 'dart:convert';

class AppLocalizations {
  final Locale locale;
  
  AppLocalizations(this.locale);
  
  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }
  
  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();
  
  static Map<String, Map<String, String>> _localizedValues = {
    'en': {
      // General
      'app_name': 'AgroFL',
      'tagline': 'Federated Crop Intelligence',
      'welcome': 'Welcome',
      'version': 'Version',
      
      // Dashboard
      'training_rounds': 'Training Rounds',
      'model_version': 'Model Version',
      'local_samples': 'Local Samples',
      'privacy_protected': 'Privacy Protected',
      'federated_status': 'Federated Learning Status',
      'only_weights': 'Only model weights are shared — data stays on device',
      'last_sync': 'Last sync',
      'privacy_protections': 'Privacy Protections Active',
      
      // Predict Screen
      'soil_values': 'Soil Values',
      'nitrogen': 'Nitrogen (N)',
      'phosphorus': 'Phosphorus (P)',
      'potassium': 'Potassium (K)',
      'ph_level': 'pH Level',
      'temperature': 'Temperature',
      'humidity': 'Humidity',
      'rainfall': 'Rainfall (mm/year)',
      'soil_image': 'Soil Image',
      'camera_only': 'Camera only',
      'take_soil_photo': 'Take soil photo',
      'color_index': 'Color Index',
      'texture_score': 'Texture Score',
      'moisture_estimate': 'Moisture Estimate',
      'run_prediction': 'Run Prediction',
      'data_never_leaves': 'Your data never leaves your device',
      
      // Result Screen
      'prediction_result': 'Prediction Result',
      'recommended_crop': 'Recommended Crop',
      'confidence': 'Confidence',
      'top_3_recommendations': 'Top 3 Recommendations',
      'soil_summary': 'Soil Summary',
      'privacy_guarantee': 'Privacy Guarantee',
      'save_result': 'Save Result',
      'saved': 'Saved!',
      'saving': 'Saving...',
      'new_prediction': 'New Prediction',
      
      // History Screen
      'predictions': 'Predictions',
      'loaded_from_firebase': 'Loaded from Firebase — crop results only',
      'no_predictions': 'No predictions yet\nGo to Predict tab to get started',
      'refresh': 'Refresh',
      
      // Profile Screen
      'your_statistics': 'Your Statistics',
      'total_predictions': 'Total Predictions',
      'member_since': 'Member Since',
      'last_active': 'Last Active',
      'last_predicted_crop': 'Last Predicted Crop',
      'last_confidence': 'Last Confidence',
      'privacy_settings': 'Privacy Settings',
      'force_sync': 'Force Sync',
      'local_data_clear': 'Local Data Clear',
      'prediction_history': 'Prediction History',
      'about': 'About AgroFL',
      'logout': 'Logout',
      'client_id': 'Client ID',
      
      // Auth Screens
      'login': 'Login',
      'register': 'Register',
      'email': 'Email',
      'password': 'Password',
      'confirm_password': 'Confirm Password',
      'username': 'Username',
      'region': 'Region',
      'forgot_password': 'Forgot Password?',
      'new_user': 'New user? Create account →',
      'already_account': 'Already have an account? Login →',
      'privacy_note': 'Your soil data never goes to the server — only model weights are shared',
      
      // Dialogs
      'cancel': 'Cancel',
      'clear': 'Clear',
      'send': 'Send',
      'error': 'Error',
    },
    'ur': {
      // General
      'app_name': 'ایگرو ایف ایل',
      'tagline': 'فیڈریٹڈ زرعی ذہانت',
      'welcome': 'خوش آمدید',
      'version': 'ورژن',
      
      // Dashboard
      'training_rounds': 'ٹریننگ راؤنڈز',
      'model_version': 'ماڈل ورژن',
      'local_samples': 'مقامی نمونے',
      'privacy_protected': 'رازداری محفوظ',
      'federated_status': 'فیڈریٹڈ لرننگ کی حیثیت',
      'only_weights': 'صرف ماڈل کے وزن شیئر ہوتے ہیں — ڈیٹا آلہ پر رہتا ہے',
      'last_sync': 'آخری ہم آہنگی',
      'privacy_protections': 'رازداری کے تحفظات فعال ہیں',
      
      // Predict Screen
      'soil_values': 'مٹی کی اقدار',
      'nitrogen': 'نائیٹروجن (N)',
      'phosphorus': 'فاسفورس (P)',
      'potassium': 'پوٹاشیم (K)',
      'ph_level': 'پی ایچ لیول',
      'temperature': 'درجہ حرارت',
      'humidity': 'نمی',
      'rainfall': 'بارش (ملی میٹر/سال)',
      'soil_image': 'مٹی کی تصویر',
      'camera_only': 'صرف کیمرہ',
      'take_soil_photo': 'مٹی کی تصویر لیں',
      'color_index': 'رنگ اشاریہ',
      'texture_score': 'ساخت',
      'moisture_estimate': 'نمی اندازہ',
      'run_prediction': 'پیشگوئی شروع کریں',
      'data_never_leaves': 'آپ کا ڈیٹا کبھی آلہ سے باہر نہیں جاتا',
      
      // Result Screen
      'prediction_result': 'پیشگوئی کا نتیجہ',
      'recommended_crop': 'تجویز کردہ فصل',
      'confidence': 'یقین',
      'top_3_recommendations': 'تین بہترین فصلیں',
      'soil_summary': 'مٹی کا خلاصہ',
      'privacy_guarantee': 'رازداری کی ضمانت',
      'save_result': 'نتیجہ محفوظ کریں',
      'saved': 'محفوظ ہو گیا!',
      'saving': 'محفوظ ہو رہا ہے...',
      'new_prediction': 'نئی پیشگوئی',
      
      // History Screen
      'predictions': 'پیشگوئیاں',
      'loaded_from_firebase': 'فائر بیس سے لوڈ کردہ — صرف فصل کے نتائج',
      'no_predictions': 'کوئی پیشگوئی نہیں\nشروع کرنے کے لیے پیشگوئی ٹیب پر جائیں',
      'refresh': 'ریفریش',
      
      // Profile Screen
      'your_statistics': 'آپ کے اعدادوشمار',
      'total_predictions': 'کل پیشگوئیاں',
      'member_since': 'رکن از',
      'last_active': 'آخری سرگرمی',
      'last_predicted_crop': 'آخری پیشگوئی شدہ فصل',
      'last_confidence': 'آخری یقین',
      'privacy_settings': 'رازداری کی ترتیبات',
      'force_sync': 'فورس سنک',
      'local_data_clear': 'مقامی ڈیٹا صاف کریں',
      'prediction_history': 'پیشگوئی کی تاریخ',
      'about': 'تعارف',
      'logout': 'لاگ آؤٹ',
      'client_id': 'کلائنٹ آئی ڈی',
      
      // Auth Screens
      'login': 'لاگ ان',
      'register': 'رجسٹر',
      'email': 'ای میل',
      'password': 'پاس ورڈ',
      'confirm_password': 'پاس ورڈ کی تصدیق کریں',
      'username': 'صارف کا نام',
      'region': 'علاقہ',
      'forgot_password': 'پاس ورڈ بھول گئے؟',
      'new_user': 'نیا صارف؟ اکاؤنٹ بنائیں →',
      'already_account': 'پہلے سے اکاؤنٹ ہے؟ لاگ ان کریں →',
      'privacy_note': 'آپ کی مٹی کا ڈیٹا کبھی سرور پر نہیں جاتا — صرف ماڈل کے وزن شیئر ہوتے ہیں',
      
      // Dialogs
      'cancel': 'منسوخ',
      'clear': 'صاف کریں',
      'send': 'بھیجیں',
      'error': 'خرابی',
    }
  };
  
  String translate(String key) {
    return _localizedValues[locale.languageCode]?[key] ?? key;
  }
  
  // Getters for common strings
  String get appName => translate('app_name');
  String get tagline => translate('tagline');
  String get welcome => translate('welcome');
  String get version => translate('version');
  String get trainingRounds => translate('training_rounds');
  String get modelVersion => translate('model_version');
  String get localSamples => translate('local_samples');
  String get privacyProtected => translate('privacy_protected');
  String get federatedStatus => translate('federated_status');
  String get onlyWeights => translate('only_weights');
  String get lastSync => translate('last_sync');
  String get privacyProtections => translate('privacy_protections');
  String get soilValues => translate('soil_values');
  String get nitrogen => translate('nitrogen');
  String get phosphorus => translate('phosphorus');
  String get potassium => translate('potassium');
  String get phLevel => translate('ph_level');
  String get temperature => translate('temperature');
  String get humidity => translate('humidity');
  String get rainfall => translate('rainfall');
  String get soilImage => translate('soil_image');
  String get cameraOnly => translate('camera_only');
  String get takeSoilPhoto => translate('take_soil_photo');
  String get colorIndex => translate('color_index');
  String get textureScore => translate('texture_score');
  String get moistureEstimate => translate('moisture_estimate');
  String get runPrediction => translate('run_prediction');
  String get dataNeverLeaves => translate('data_never_leaves');
  String get predictionResult => translate('prediction_result');
  String get recommendedCrop => translate('recommended_crop');
  String get confidence => translate('confidence');
  String get top3Recommendations => translate('top_3_recommendations');
  String get soilSummary => translate('soil_summary');
  String get privacyGuarantee => translate('privacy_guarantee');
  String get saveResult => translate('save_result');
  String get saved => translate('saved');
  String get saving => translate('saving');
  String get newPrediction => translate('new_prediction');
  String get predictions => translate('predictions');
  String get loadedFromFirebase => translate('loaded_from_firebase');
  String get noPredictions => translate('no_predictions');
  String get refresh => translate('refresh');
  String get yourStatistics => translate('your_statistics');
  String get totalPredictions => translate('total_predictions');
  String get memberSince => translate('member_since');
  String get lastActive => translate('last_active');
  String get lastPredictedCrop => translate('last_predicted_crop');
  String get lastConfidence => translate('last_confidence');
  String get privacySettings => translate('privacy_settings');
  String get forceSync => translate('force_sync');
  String get localDataClear => translate('local_data_clear');
  String get predictionHistory => translate('prediction_history');
  String get about => translate('about');
  String get logout => translate('logout');
  String get clientId => translate('client_id');
  String get login => translate('login');
  String get register => translate('register');
  String get email => translate('email');
  String get password => translate('password');
  String get confirmPassword => translate('confirm_password');
  String get username => translate('username');
  String get region => translate('region');
  String get forgotPassword => translate('forgot_password');
  String get newUser => translate('new_user');
  String get alreadyAccount => translate('already_account');
  String get privacyNote => translate('privacy_note');
  String get cancel => translate('cancel');
  String get clear => translate('clear');
  String get send => translate('send');
  String get error => translate('error');
  String get dashboard => 'Dashboard';
  String get predict => 'Predict';
  String get history => 'History';
  String get profile => 'Profile';
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();
  
  @override
  bool isSupported(Locale locale) {
    return ['en', 'ur'].contains(locale.languageCode);
  }
  
  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }
  
  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}