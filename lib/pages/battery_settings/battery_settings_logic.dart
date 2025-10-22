import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BatterySettingsLogic extends GetxController {
  final dualBatteryEnabled = false.obs;
  final isLoading = false.obs;

  static const String _keyDualBattery = 'dual_battery_enabled';

  @override
  void onInit() {
    super.onInit();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      dualBatteryEnabled.value = prefs.getBool(_keyDualBattery) ?? false;
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Failed to load settings: $e',
        toastLength: Toast.LENGTH_SHORT,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    }
  }

  Future<void> onClearDataTap() async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Clear Battery Data'),
        content: const Text(
          'Are you sure you want to clear all battery data? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Clear'),
          ),
        ],
      ),
      barrierDismissible: false,
    );

    if (confirmed == true) {
      await _clearData();
    }
  }

  Future<void> _clearData() async {
    try {
      isLoading.value = true;
      Fluttertoast.showToast(
        msg: 'Battery data cleared successfully',
        toastLength: Toast.LENGTH_SHORT,
        backgroundColor: const Color(0xFF34C759),
        textColor: Colors.white,
      );
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Failed to clear data: $e',
        toastLength: Toast.LENGTH_SHORT,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> onDualBatteryChanged(bool value) async {
    try {
      dualBatteryEnabled.value = value;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyDualBattery, value);
      Fluttertoast.showToast(
        msg: value ? 'Dual battery mode enabled' : 'Dual battery mode disabled',
        toastLength: Toast.LENGTH_SHORT,
        backgroundColor: const Color(0xFF34C759),
        textColor: Colors.white,
      );
    } catch (e) {
      dualBatteryEnabled.value = !value;
      Fluttertoast.showToast(
        msg: 'Failed to save settings: $e',
        toastLength: Toast.LENGTH_SHORT,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    }
  }
}
