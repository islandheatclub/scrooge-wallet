import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:digi_bank/src/app/routes/routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ConnectivityService extends GetxService {
  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  Future<void> initialize() async {
    await _checkInitialConnectivity();
    _listenConnectivity();
  }

  Future<void> _checkInitialConnectivity() async {
    try {
      final result = await _connectivity.checkConnectivity();
      _handleConnectivityChange(result);
    } finally {}
  }

  void _listenConnectivity() {
    _subscription = _connectivity.onConnectivityChanged.listen(
      _handleConnectivityChange,
    );
  }

  void _handleConnectivityChange(List<ConnectivityResult> result) {
    final hasInternet =
        !result.contains(ConnectivityResult.none) && result.isNotEmpty;

    if (!hasInternet) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (Get.currentRoute != BaseRoute.noInternetConnection &&
            Get.key.currentState != null) {
          Get.offAllNamed(BaseRoute.noInternetConnection);
        }
      });
    }
  }

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }
}
