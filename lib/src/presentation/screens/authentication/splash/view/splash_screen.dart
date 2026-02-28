import 'package:digi_bank/src/app/constants/app_colors.dart';
import 'package:digi_bank/src/app/constants/assets_path/json/json_assets.dart';
import 'package:digi_bank/src/app/constants/assets_path/png/png_assets.dart';
import 'package:digi_bank/src/common/controller/theme/theme_controller.dart';
import 'package:digi_bank/src/common/services/settings_service.dart';
import 'package:digi_bank/src/presentation/screens/authentication/splash/controller/splash_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final SplashController splashController = Get.find<SplashController>();
  final ThemeController themeController = Get.find<ThemeController>();
  final SettingsService settingsService = Get.find<SettingsService>();

  @override
  void initState() {
    super.initState();
    settingsService.isSettingsDataLoad.value = false;
    settingsService.fetchSettings();
    ever(settingsService.isSettingsDataLoad, (isLoaded) {
      if (isLoaded == true) {
        splashController.nextToMoveScreen();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: 0,
          backgroundColor:
              themeController.isDarkMode.value
                  ? AppColors.darkBackground
                  : AppColors.primary,
        ),
        body: Stack(
          alignment: AlignmentGeometry.bottomCenter,
          children: [
            Stack(
              children: [
                Positioned.fill(
                  child: Image.asset(
                    themeController.isDarkMode.value
                        ? PngAssets.splashDarkShadow
                        : PngAssets.splashShadow,
                    fit: BoxFit.cover,
                  ),
                ),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        PngAssets.commonSplashLogo,
                        width: 50,
                        fit: BoxFit.contain,
                      ),
                      SizedBox(height: 16),
                      Text(
                        "digi Bank",
                        style: TextStyle(
                          fontFamily: "Qanelas Soft",
                          fontSize: 40,
                          color:
                              themeController.isDarkMode.value
                                  ? AppColors.darkTextPrimary
                                  : AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            Obx(() {
              return Visibility(
                visible: settingsService.isSettingsLoading.value,
                replacement: SizedBox(),
                child: Transform.translate(
                  offset: Offset(0, -80),
                  child: Lottie.asset(
                    themeController.isDarkMode.value
                        ? JsonAssets.darkLoadingJson
                        : JsonAssets.loadingJson,
                    width: 120,
                    height: 120,
                    fit: BoxFit.contain,
                    repeat: true,
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
