import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dart:math' as math;

import 'battery_detail_logic.dart';
import '../../components/custom_app_bar.dart';
import '../../components/action_button.dart';
import '../../components/asset_icon.dart';

class BatteryDetailPage extends GetView<BatteryDetailLogic> {
  const BatteryDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () =>
          controller.isTestRunning.value
              ? _buildTestingScreen()
              : _buildConditionCheckScreen(),
    );
  }

  Widget _buildConditionCheckScreen() {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      appBar: const CustomAppBar(title: 'Capacity Test'),
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 40.h),
            Text(
              'Capacity test requires the following 2 conditions',
              style: TextStyle(
                fontSize: 16.sp,
                color: Colors.black,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 32.h),
            _buildConditionCard(
              'Battery level below 70%',
              controller.condition1Met.value,
            ),
            SizedBox(height: 20.h),
            _buildConditionCard(
              'In charging state',
              controller.condition2Met.value,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConditionCard(String text, bool isMet) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 32.w),
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.w),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            text,
            style: TextStyle(
              fontSize: 16.sp,
              color: isMet ? const Color(0xFF007AFF) : const Color(0xFFFF9500),
              fontWeight: FontWeight.w600,
            ),
          ),
          Container(
            width: 28.w,
            height: 28.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isMet ? const Color(0xFF007AFF) : const Color(0xFFFF9500),
            ),
            child: AssetIcon(iconName: isMet ? 'check' : 'close', size: 18.sp),
          ),
        ],
      ),
    );
  }

  Widget _buildTestingScreen() {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 80.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 40.w),
              child: Text(
                'Please keep charging and keep screen on',
                style: TextStyle(
                  fontSize: 16.sp,
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const Spacer(),
            _buildTestingCircle(),
            SizedBox(height: 40.h),
            Text(
              'Battery capacity calculating',
              style: TextStyle(
                fontSize: 16.sp,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 12.h),
            Obx(
              () => Text(
                'Progress: ${controller.testProgress.value}%',
                style: TextStyle(
                  fontSize: 16.sp,
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const Spacer(),
            ActionButton(
              text: 'Stop Calculation',
              onTap: controller.onStopTestTap,
            ),
            SizedBox(height: 60.h),
          ],
        ),
      ),
    );
  }

  Widget _buildTestingCircle() {
    return SizedBox(
      width: 280.w,
      height: 280.w,
      child: Obx(
        () => CustomPaint(
          painter: TestingCirclePainter(
            progress: controller.batteryService.batteryLevel.value / 100,
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${controller.batteryService.batteryLevel.value.toInt()}%',
                  style: TextStyle(
                    fontSize: 72.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  'Charging',
                  style: TextStyle(
                    fontSize: 18.sp,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class TestingCirclePainter extends CustomPainter {
  final double progress;

  TestingCirclePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final borderPaint =
        Paint()
          ..color = const Color(0xFF007AFF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6;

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
        liquidRect.top + math.sin((i / size.width) * 2 * math.pi) * 10,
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
