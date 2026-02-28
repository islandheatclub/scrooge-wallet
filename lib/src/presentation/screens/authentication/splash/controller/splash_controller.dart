import 'package:digi_bank/src/app/routes/routes.dart';
import 'package:digi_bank/src/common/controller/currency_symbol_controller.dart';
import 'package:digi_bank/src/common/services/translation_service.dart';
import 'package:digi_bank/src/utils/helpers/language_storage.dart';
import 'package:get/get.dart';

class SplashController extends GetxController {
  final currencyController = Get.find<CurrencySymbolController>();

  Future<void> nextToMoveScreen() async {
    await currencyController.loadCurrencySymbol();
    final isLoggedIn = await LanguageStorage.getLoggedInState();

    Future.delayed(const Duration(seconds: 2), () {
      if (isLoggedIn != null && isLoggedIn.isNotEmpty) {
        Get.offNamed(BaseRoute.signIn);
      } else {
        Get.offNamed(BaseRoute.welcome);
      }
    });
  }

  Future<void> initializeTranslations() async {
    final translationService = Get.put(TranslationService());
    final savedLocale = await LanguageStorage.getSavedLocale();
    final locale = savedLocale ?? 'en';
    await translationService.loadTranslations(locale);
  }
}
