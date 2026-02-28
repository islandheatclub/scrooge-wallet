import 'package:digi_bank/firebase_options.dart';
import 'package:digi_bank/src/app/app.dart';
import 'package:digi_bank/src/app/constants/app_colors.dart';
import 'package:digi_bank/src/common/controller/theme/theme_controller.dart';
import 'package:digi_bank/src/common/services/connectivity_service.dart';
import 'package:digi_bank/src/common/services/firebase_messaging_service.dart';
import 'package:digi_bank/src/common/services/local_notifications_service.dart';
import 'package:digi_bank/src/common/services/settings_service.dart';
import 'package:digi_bank/src/common/services/translation_service.dart';
import 'package:digi_bank/src/network/service/network_service.dart';
import 'package:digi_bank/src/network/service/token_service.dart';
import 'package:digi_bank/src/utils/helpers/language_storage.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

Future<void> main() async {
  await _initializeServices();
  _configureUI();
  runApp(DigiBank());
}

Future<void> _initializeServices() async {
  WidgetsFlutterBinding.ensureInitialized();
  final connectivityService = Get.put(ConnectivityService(), permanent: true);
  await connectivityService.initialize();

  await Firebase.initializeApp(
    name: "digi-bank",
    options: DefaultFirebaseOptions.currentPlatform,
  );
  final localNotificationsService = LocalNotificationsService.instance();
  await localNotificationsService.init();
  final firebaseMessagingService = FirebaseMessagingService.instance();
  await firebaseMessagingService.init(
    localNotificationsService: localNotificationsService,
  );
  Get.put(SettingsService());
  Get.put(ThemeController());
  Get.put<TokenService>(TokenService());
  Get.put(NetworkService());
  await _initializeTranslations();
}

Future<void> _initializeTranslations() async {
  final translationService = Get.put(TranslationService());
  final savedLocale = await LanguageStorage.getSavedLocale();
  final locale = savedLocale ?? 'en';
  await translationService.loadTranslations(locale);
}

void _configureUI() {
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: AppColors.primary,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
  );

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
}
