import 'dart:io';

import 'package:digi_bank/src/app/constants/app_colors.dart';
import 'package:digi_bank/src/app/routes/routes.dart';
import 'package:digi_bank/src/common/services/settings_service.dart';
import 'package:digi_bank/src/network/response/status.dart';
import 'package:digi_bank/src/network/service/network_service.dart';
import 'package:dio/dio.dart' as dio;
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart' hide FormData, MultipartFile;
import 'package:image_picker/image_picker.dart';

class SignUpController extends GetxController {
  final RxBool isLoading = false.obs;
  final RxBool isSubmitLoading = false.obs;
  final RxString country = "".obs;
  final RxString countryCode = "".obs;
  final RxString countryDialCode = "".obs;
  final RxBool isPasswordVisible = true.obs;
  final ImagePicker _picker = ImagePicker();
  final countryController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final referralCodeController = TextEditingController();
  final RxMap<String, File?> selectedImages = <String, File?>{}.obs;
  final RxMap<String, dynamic> customFields = <String, dynamic>{}.obs;
  final RxMap<String, TextEditingController> customFieldControllers =
      <String, TextEditingController>{}.obs;

  Future<void> submitSignUpFirstStep() async {
    isSubmitLoading.value = true;
    try {
      final dio.FormData formData = dio.FormData();

      formData.fields.add(MapEntry("email", emailController.text));
      formData.fields.add(MapEntry("password", passwordController.text));

      if (referralCodeController.text.isNotEmpty) {
        formData.fields.add(MapEntry("invite", referralCodeController.text));
      }

      if (countryController.text.isNotEmpty) {
        formData.fields.add(MapEntry("country", countryCode.value));
      }

      if (phoneController.text.isNotEmpty) {
        formData.fields.add(
          MapEntry("phone", "$countryDialCode${phoneController.text}"),
        );
      }

      if (customFields.isNotEmpty) {
        for (String key in customFields.keys) {
          final field = customFields[key];
          final type = field['type'] ?? 'text';
          final name = field['name'] ?? '';

          if (type == 'text' || type == 'textarea') {
            final controller = customFieldControllers[key];
            if (controller != null && controller.text.isNotEmpty) {
              formData.fields.add(
                MapEntry("custom_fields_data[$name]", controller.text),
              );
            }
          } else if (type == 'file' || type == 'camera') {
            final file = selectedImages[name];
            if (file != null) {
              formData.files.add(
                MapEntry(
                  "custom_fields_data[$name]",
                  await dio.MultipartFile.fromFile(
                    file.path,
                    filename: file.path.split('/').last,
                  ),
                ),
              );
            }
          }
        }
      }

      final response = await Get.find<NetworkService>().registerStepOne(
        data: formData,
      );

      if (response.status == Status.completed) {
        await Get.find<SettingsService>().saveLoggedInUserEmail(
          emailController.text,
        );
        await Get.find<SettingsService>().saveLoggedInUserPassword(
          passwordController.text,
        );
        Get.offNamed(BaseRoute.finishUpAccount);
        showToast(response.data!["message"], AppColors.success);
        resetFields();
      }
    } finally {
      isSubmitLoading.value = false;
    }
  }

  Map<String, String> getCustomFieldValues() {
    Map<String, String> customFieldValues = {};
    for (String key in customFieldControllers.keys) {
      final controller = customFieldControllers[key];
      if (controller != null && controller.text.isNotEmpty) {
        customFieldValues[key] = controller.text;
      }
    }
    return customFieldValues;
  }

  Future<void> pickImage(
    String fieldName,
    ImageSource source, {
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool closeBottomSheet = true,
  }) async {
    try {
      final XFile? pickedImage = await _picker.pickImage(
        source: source,
        imageQuality: 80,
        preferredCameraDevice: preferredCameraDevice,
      );
      if (pickedImage != null) {
        selectedImages[fieldName] = File(pickedImage.path);

        if (closeBottomSheet && Get.isBottomSheetOpen == true) {
          Get.back();
        }
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: "Failed to pick image",
        backgroundColor: AppColors.error,
      );
    }
  }

  Future<void> pickImageWithFrontCamera(
    String fieldName,
    closeBottomSheet,
  ) async {
    await pickImage(
      fieldName,
      ImageSource.camera,
      preferredCameraDevice: CameraDevice.front,
      closeBottomSheet: false,
    );
  }

  void resetFields() {
    country.value = "";
    countryCode.value = "";
    countryDialCode.value = "";
    countryController.clear();
    phoneController.clear();
    emailController.clear();
    passwordController.clear();
    referralCodeController.clear();
    selectedImages.clear();
  }

  void showToast(String message, Color backgroundColor) {
    Fluttertoast.showToast(
      msg: message,
      backgroundColor: backgroundColor,
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.BOTTOM,
    );
  }

  @override
  void onClose() {
    super.onClose();
    countryController.dispose();
    phoneController.dispose();
    emailController.dispose();
    passwordController.dispose();
    referralCodeController.dispose();

    for (var controller in customFieldControllers.values) {
      controller.dispose();
    }
    customFieldControllers.clear();
  }
}
