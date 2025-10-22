import 'package:battery_plus/battery_plus.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dart:math' as math;

import 'battery_home_logic.dart';
import '../../components/battery_card.dart';
import '../../components/asset_icon.dart';

class BatteryHomePage extends GetView<BatteryHomeLogic> {
  const BatteryHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              _buildBatteryCircle(),
              _buildEstimatedCapacityCard(),
              _buildChargingStatusCard(),
              _buildUsageCard(),
              _buildBatteryHealthCard(),
              SizedBox(height: 20.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
      child: Obx(
        () => Text(
          controller.batteryService.batteryState.value == BatteryState.charging
              ? 'Charging'
              : 'Discharging',
          style: TextStyle(
            fontSize: 24.sp,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
      ),
    );
  }

  Widget _buildBatteryCircle() {
    return Container(
      height: 280.h,
      margin: EdgeInsets.symmetric(vertical: 16.h),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Padding(
                padding: EdgeInsets.only(left: 24.w),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Speed',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: const Color(0xFF8E8E93),
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Obx(
                      () => Text(
                        '${controller.batteryService.chargingRate.value.toStringAsFixed(2)}%',
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.only(right: 24.w),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Power',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: const Color(0xFF8E8E93),
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Obx(
                      () => Text(
                        '${controller.batteryService.power.toStringAsFixed(2)}w',
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Center(
            child: SizedBox(
              width: 180.w,
              height: 180.w,
              child: Obx(
                () => CustomPaint(
                  painter: BatteryCirclePainter(
                    progress:
                        controller.batteryService.batteryLevel.value / 100,
                    isCharging: controller.batteryService.isCharging.value,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${controller.batteryService.batteryLevel.value.toInt()}%',
                          style: TextStyle(
                            fontSize: 52.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        Text(
                          controller.batteryService.isCharging.value
                              ? 'Charging'
                              : 'Discharging',
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEstimatedCapacityCard() {
    return BatteryCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AssetIcon(
                iconName: 'bolt',
                color: const Color(0xFF007AFF),
                size: 20.sp,
              ),
              SizedBox(width: 8.w),
              Text(
                'Estimated Battery Capacity',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Design Capacity',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: const Color(0xFF8E8E93),
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Obx(
                      () => Text(
                        '${controller.batteryService.designCapacity.value.toInt()} mAh',
                        style: TextStyle(
                          fontSize: 22.sp,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF007AFF),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 1.w,
                height: 60.h,
                color: const Color(0xFFE5E5EA),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Estimated Capacity',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: const Color(0xFF8E8E93),
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Obx(
                      () => Text(
                        '${controller.batteryService.estimatedCapacity.toInt()} mAh',
                        style: TextStyle(
                          fontSize: 22.sp,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFFFF9500),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChargingStatusCard() {
    return Obx(
      () => BatteryCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AssetIcon(
                  iconName: 'battery_charging_full',
                  color: const Color(0xFF007AFF),
                  size: 20.sp,
                ),
                SizedBox(width: 8.w),
                Text(
                  'Charging Status',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            Row(
              children: [
                Expanded(
                  child: _buildStatusItem(
                    'Charging Current',
                    '${controller.batteryService.current.value.toInt()}mA',
                    const Color(0xFF007AFF),
                  ),
                ),
                Expanded(
                  child: _buildStatusItem(
                    'Voltage',
                    '${controller.batteryService.voltage.value.toStringAsFixed(2)}v',
                    Colors.black,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            Row(
              children: [
                Expanded(
                  child: _buildStatusItem(
                    'Battery Temp',
                    '${controller.batteryService.temperature.value.toStringAsFixed(1)} °C',
                    const Color(0xFF007AFF),
                  ),
                ),
                Expanded(
                  child: _buildStatusItem(
                    'Power',
                    '${controller.batteryService.power.value.toStringAsFixed(2)}w',
                    Colors.black,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusItem(String label, String value, Color valueColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 14.sp, color: const Color(0xFF8E8E93)),
        ),
        SizedBox(height: 4.h),
        Text(
          value,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: valueColor,
          ),
        ),
      ],
    );
  }

  Widget _buildUsageCard() {
    return Obx(
      () => BatteryCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AssetIcon(
                  iconName: 'battery',
                  color: const Color(0xFF007AFF),
                  size: 20.sp,
                ),
                SizedBox(width: 8.w),
                Text(
                  'Battery Usage',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            Row(
              children: [
                Expanded(
                  child: _buildUsageItem(
                    'Screen On',
                    '${controller.batteryService.screenOnTime.value} min',
                    const Color(0xFF007AFF),
                  ),
                ),
                Expanded(
                  child: _buildUsageItem(
                    'Screen Off',
                    '${controller.batteryService.screenOffTime.value} min',
                    Colors.black,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            _buildUsageItem(
              'Charging Time',
              '${controller.batteryService.chargingTime.value} min',
              const Color(0xFF007AFF),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUsageItem(String label, String value, Color valueColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 14.sp, color: const Color(0xFF8E8E93)),
        ),
        SizedBox(height: 4.h),
        Text(
          value,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: valueColor,
          ),
        ),
      ],
    );
  }

  Widget _buildBatteryHealthCard() {
    return BatteryCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AssetIcon(
                iconName: 'shield',
                color: const Color(0xFF007AFF),
                size: 20.sp,
              ),
              SizedBox(width: 8.w),
              Text(
                'Battery Health',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Estimated Wear',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'Charge to 100%',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF007AFF),
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Obx(
                      () => Text(
                        'Results in ${(controller.batteryService.cycleWear100.value * 100).toStringAsFixed(2)}% cycle wear',
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: const Color(0xFFFF9500),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 1.w,
                height: 60.h,
                color: const Color(0xFFE5E5EA),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Estimated Wear',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'Charge to 80%',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF007AFF),
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Obx(
                      () => Text(
                        'Results in ${(controller.batteryService.cycleWear80.value * 100).toStringAsFixed(2)} cycle wear',
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: const Color(0xFFFF9500),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class BatteryCirclePainter extends CustomPainter {
  final double progress;
  final bool isCharging;

  BatteryCirclePainter({required this.progress, required this.isCharging});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final backgroundPaint =
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.fill;

    canvas.drawCircle(center, radius, backgroundPaint);

    final borderPaint =
        Paint()
          ..color = const Color(0xFF007AFF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4;

    canvas.drawCircle(center, radius - 2, borderPaint);

    final liquidRect = Rect.fromLTWH(
      0,
      size.height * (1 - progress),
      size.width,
      size.height * progress,
    );
    final liquidPaint =
        Paint()
          ..color = const Color(0xFF007AFF).withOpacity(0.9)
          ..style = PaintingStyle.fill;

    final path = Path();
    path.addArc(
      Rect.fromCircle(center: center, radius: radius - 2),
      0,
      2 * math.pi,
    );
    canvas.clipPath(path);

    final wavePath = Path();
    wavePath.moveTo(0, liquidRect.top);

    for (double i = 0; i <= size.width; i++) {
      wavePath.lineTo(
        i,
        liquidRect.top + math.sin((i / size.width) * 2 * math.pi) * 5,
      );
    }

    wavePath.lineTo(size.width, size.height);
    wavePath.lineTo(0, size.height);
    wavePath.close();

    canvas.drawPath(wavePath, liquidPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
