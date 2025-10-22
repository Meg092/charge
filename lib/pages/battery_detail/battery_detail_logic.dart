import 'dart:async';
import 'package:battery/db_battery/battery_info_entity.dart';
import 'package:battery/db_battery/data.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:battery_plus/battery_plus.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../../services/battery_service.dart';

class ChargingDataPoint {
  final DateTime timestamp;
  final int batteryLevel;
  final double voltage;
  final int current;
  final double temperature;

  ChargingDataPoint({
    required this.timestamp,
    required this.batteryLevel,
    required this.voltage,
    required this.current,
    required this.temperature,
  });
}

class BatteryDetailLogic extends GetxController {
  final DB db = Get.find<DB>();
  final BatteryService batteryService = Get.find<BatteryService>();

  final isTestRunning = false.obs;
  final condition1Met = false.obs;
  final condition2Met = false.obs;
  final testProgress = 0.obs;

  Timer? _conditionCheckTimer;
  Timer? _testProgressTimer;
  int? _testStartLevel;
  int? _testTargetLevel;
  DateTime? _testStartTime;

  final List<ChargingDataPoint> _chargingData = [];

  @override
  void onInit() {
    super.onInit();
    _startConditionCheck();
  }

  @override
  void onClose() {
    _conditionCheckTimer?.cancel();
    _testProgressTimer?.cancel();
    if (isTestRunning.value) {
      WakelockPlus.disable();
    }
    super.onClose();
  }

  void _startConditionCheck() {
    _checkConditions();
    _conditionCheckTimer = Timer.periodic(
      const Duration(seconds: 2),
      (_) => _checkConditions(),
    );
  }

  Future<void> _checkConditions() async {
    try {
      final level = batteryService.batteryLevel.value.toInt();
      final state = batteryService.batteryState.value;

      condition1Met.value = level < 70;
      condition2Met.value = state == BatteryState.charging;

      if (condition1Met.value && condition2Met.value && !isTestRunning.value) {
        _conditionCheckTimer?.cancel();
        await Future.delayed(const Duration(seconds: 1));
        _startTest(level);
      }
    } catch (e) {
      _showErrorToast('Condition check failed: $e');
    }
  }

  Future<void> _startTest(int level) async {
    try {
      isTestRunning.value = true;
      _testStartLevel = level;
      _testTargetLevel = level + 3;
      _testStartTime = DateTime.now();
      testProgress.value = 0;

      _chargingData.clear();

      await WakelockPlus.enable();

      _showSuccessToast('Capacity test started');

      _startTestProgressTracking();
    } catch (e) {
      isTestRunning.value = false;
      _showErrorToast('Failed to start test: $e');
    }
  }

  void _startTestProgressTracking() {
    _testProgressTimer = Timer.periodic(
      const Duration(seconds: 2),
      (_) => _updateTestProgress(),
    );
  }

  Future<void> _updateTestProgress() async {
    try {
      final currentLevel = batteryService.batteryLevel.value.toInt();
      final state = batteryService.batteryState.value;

      if (state != BatteryState.charging) {
        _showWarningToast('Warning: Charging interrupted');
        return;
      }

      _recordChargingData(currentLevel);

      if (_testStartLevel == null || _testTargetLevel == null) return;

      final totalRange = _testTargetLevel! - _testStartLevel!;
      final currentProgress = currentLevel - _testStartLevel!;

      if (totalRange <= 0) return;

      if (currentProgress > 0) {
        testProgress.value = ((currentProgress / totalRange) * 100).toInt();
      } else {
        final elapsed = DateTime.now().difference(_testStartTime!).inSeconds;
        const expectedSecondsPerPercent = 120;
        final estimatedProgress = (elapsed /
                (expectedSecondsPerPercent * totalRange) *
                100)
            .clamp(0, 99);
        testProgress.value = estimatedProgress.toInt();
      }

      if (testProgress.value > 100) testProgress.value = 100;

      if (currentLevel >= _testTargetLevel!) {
        await _completeTest(currentLevel);
      }
    } catch (e) {
      _showWarningToast('Progress update failed: $e');
    }
  }

  void _recordChargingData(int currentLevel) {
    try {
      final dataPoint = ChargingDataPoint(
        timestamp: DateTime.now(),
        batteryLevel: currentLevel,
        voltage: batteryService.voltage.value,
        current: batteryService.current.value,
        temperature: batteryService.temperature.value,
      );
      _chargingData.add(dataPoint);

      if (_chargingData.length > 1000) {
        _chargingData.removeAt(0);
      }
    } catch (e) {
      debugPrint('Error recording charging data: $e');
    }
  }

  Future<void> _completeTest(int finalLevel) async {
    try {
      _testProgressTimer?.cancel();

      final testDuration = DateTime.now().difference(_testStartTime!);
      final capacityGained = finalLevel - (_testStartLevel ?? 0);

      final actualCapacity = _calculateActualBatteryCapacity(
        capacityGained,
        testDuration,
      );

      await _saveTestResults(capacityGained, testDuration, actualCapacity);

      await WakelockPlus.disable();

      _showSuccessToast(
        'Capacity test completed - Actual capacity: ${actualCapacity.toInt()}mAh',
      );

      await Future.delayed(const Duration(seconds: 2));
      await batteryService.initializeService();
      Get.back();
    } catch (e) {
      _showErrorToast('Failed to complete test: $e');
    }
  }

  Future<void> _saveTestResults(
    int capacityGained,
    Duration duration,
    double actualCapacity,
  ) async {
    try {
      await db.insertBatteryInfo(
        BatteryInfoEntity(
          deviceModel: batteryService.deviceModel.value,
          designCapacity: actualCapacity.toInt(),
          currentCapacity: actualCapacity.toInt(),
          cycleCount: 1,
          dualBatteryEnabled: 0,
        ),
      );
    } catch (e) {
      debugPrint('Error saving test results: $e');
    }
  }

  double _calculateActualBatteryCapacity(
    int percentageGained,
    Duration chargingDuration,
  ) {
    try {
      final designCapacity = batteryService.designCapacity.value;
      if (percentageGained <= 0 || _chargingData.isEmpty) {
        return designCapacity * 0.85;
      }

      final fromCurrent = _calculateChargedCapacityFromCurrent();
      final fromCurve = _calculateCapacityFromChargingCurve(percentageGained);
      final fromTime = _calculateCapacityFromTime(
        percentageGained,
        chargingDuration,
      );

      debugPrint('---- Capacity Estimation ----');
      debugPrint('Current integration: ${fromCurrent.toInt()} mAh');
      debugPrint('Curve analysis: ${fromCurve.toInt()} mAh');
      debugPrint('Time based: ${fromTime.toInt()} mAh');

      double totalCapacity = 0;
      double totalWeight = 0;

      if (fromCurrent > 0) {
        totalCapacity += fromCurrent * 0.5;
        totalWeight += 0.5;
      }
      if (fromCurve > 0) {
        totalCapacity += fromCurve * 0.3;
        totalWeight += 0.3;
      }
      if (fromTime > 0) {
        totalCapacity += fromTime * 0.2;
        totalWeight += 0.2;
      }

      if (totalWeight == 0) return designCapacity * 0.85;

      final weightedCapacity = (totalCapacity / totalWeight).clamp(
        designCapacity * 0.5,
        designCapacity * 1.2,
      );

      debugPrint('Weighted capacity: ${weightedCapacity.toInt()} mAh');
      return weightedCapacity;
    } catch (e) {
      debugPrint('Error calculating actual capacity: $e');
      return batteryService.designCapacity.value * 0.85;
    }
  }

  double _calculateChargedCapacityFromCurrent() {
    try {
      if (_chargingData.length < 2) return 0;

      double totalChargedMah = 0;

      for (int i = 1; i < _chargingData.length; i++) {
        final prev = _chargingData[i - 1];
        final curr = _chargingData[i];

        final timeIntervalHours =
            curr.timestamp.difference(prev.timestamp).inMilliseconds /
            (1000 * 60 * 60);

        final avgCurrent = (prev.current.abs() + curr.current.abs()) / 2;

        totalChargedMah += avgCurrent * timeIntervalHours;
      }

      debugPrint(
        'Total charged capacity from current: ${totalChargedMah.toInt()} mAh',
      );
      return totalChargedMah;
    } catch (e) {
      debugPrint('Error calculating charged capacity from current: $e');
      return 0;
    }
  }

  double _calculateCapacityFromChargingCurve(int percentageGained) {
    try {
      if (_chargingData.length < 10) return 0;

      final List<double> chargingRates = [];

      for (int i = 1; i < _chargingData.length; i++) {
        final prev = _chargingData[i - 1];
        final curr = _chargingData[i];

        final levelDiff = curr.batteryLevel - prev.batteryLevel;
        final timeDiffMinutes =
            curr.timestamp.difference(prev.timestamp).inMinutes;

        if (timeDiffMinutes > 0) {
          final ratePercentPerMinute = levelDiff / timeDiffMinutes;
          chargingRates.add(ratePercentPerMinute);
        }
      }

      if (chargingRates.isEmpty) return 0;

      final avgChargingRate =
          chargingRates.reduce((a, b) => a + b) / chargingRates.length;

      final designCapacity = batteryService.designCapacity.value;
      final estimatedCapacity =
          designCapacity * (0.7 + (avgChargingRate * 10).clamp(0, 0.3));

      debugPrint(
        'Average charging rate: ${avgChargingRate.toStringAsFixed(4)}%/min',
      );
      return estimatedCapacity;
    } catch (e) {
      debugPrint('Error calculating capacity from charging curve: $e');
      return 0;
    }
  }

  double _calculateCapacityFromTime(
    int percentageGained,
    Duration chargingDuration,
  ) {
    try {
      final designCapacity = batteryService.designCapacity.value;

      final expectedTimeFor1Percent = const Duration(minutes: 2);
      final actualTimeFor1Percent = Duration(
        milliseconds: chargingDuration.inMilliseconds ~/ percentageGained,
      );

      final timeRatio =
          expectedTimeFor1Percent.inMilliseconds /
          actualTimeFor1Percent.inMilliseconds;
      final estimatedCapacity = designCapacity * timeRatio.clamp(0.5, 1.2);

      return estimatedCapacity;
    } catch (e) {
      return batteryService.designCapacity.value * 0.85;
    }
  }

  Future<void> onStopTestTap() async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Stop Test'),
        content: const Text(
          'Are you sure you want to stop the capacity test? Progress will be lost.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Continue Test'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Stop'),
          ),
        ],
      ),
      barrierDismissible: false,
    );

    if (confirmed == true) {
      await _stopTest();
    }
  }

  Future<void> _stopTest() async {
    try {
      _testProgressTimer?.cancel();
      isTestRunning.value = false;
      await WakelockPlus.disable();

      _showWarningToast('Capacity test stopped');

      Get.back();
    } catch (e) {
      _showErrorToast('Failed to stop test: $e');
    }
  }

  void _showSuccessToast(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      backgroundColor: const Color(0xFF34C759),
      textColor: Colors.white,
    );
  }

  void _showErrorToast(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      backgroundColor: Colors.red,
      textColor: Colors.white,
    );
  }

  void _showWarningToast(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      backgroundColor: Colors.orange,
      textColor: Colors.white,
    );
  }
}
