import 'package:digi_bank/src/app/constants/app_colors.dart';
import 'package:digi_bank/src/app/constants/assets_path/png/png_assets.dart';
import 'package:digi_bank/src/common/widgets/common_elevated_button.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../screens/authentication/splash/controller/splash_controller.dart';

class LicenseInvalid extends StatelessWidget {
  const LicenseInvalid({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                PngAssets.commonLicenseInvalidIcon,
                width: 54,
                height: 54,
              ),
              const SizedBox(height: 20),
              Text(
                "License Invalid",
                textAlign: TextAlign.center,
                style: TextStyle(
                  letterSpacing: 0,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                "Your application license is invalid",
                textAlign: TextAlign.center,
                style: TextStyle(
                  letterSpacing: 0,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary.withValues(alpha: 0.60),
                ),
              ),
              const SizedBox(height: 5),
              Text(
                "Please ensure your license is active and try again",
                textAlign: TextAlign.center,
                style: TextStyle(
                  letterSpacing: 0,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary.withValues(alpha: 0.60),
                ),
              ),
              const SizedBox(height: 60),
              CommonElevatedButton(
                backgroundColor: AppColors.error,
                width: 140,
                height: 45,
                buttonName: "Retry",
                onPressed: () async {
                  final splashController = Get.put(SplashController());
                  await splashController.initializeTranslations();
                  Get.offAllNamed('/');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
