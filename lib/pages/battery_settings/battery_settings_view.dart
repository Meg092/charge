import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'battery_settings_logic.dart';

class BatterySettingsPage extends GetView<BatterySettingsLogic> {
  const BatterySettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      appBar: AppBar(title: Text('Settings')),
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 20.h),
            _buildClearDataOption(),
            SizedBox(height: 16.h),
            _buildDualBatteryOption(),
          ],
        ),
      ),
    );
  }

  Widget _buildClearDataOption() {
    return GestureDetector(
      onTap: controller.onClearDataTap,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 16.w),
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 18.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.w),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Clear Battery Data',
              style: TextStyle(
                fontSize: 16.sp,
                color: Colors.black,
                fontWeight: FontWeight.w500,
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 14.sp,
              color: const Color(0xFFC7C7CC),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDualBatteryOption() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 18.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.w),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Dual Battery',
            style: TextStyle(
              fontSize: 16.sp,
              color: Colors.black,
              fontWeight: FontWeight.w500,
            ),
          ),
          Obx(
            () => CupertinoSwitch(
              value: controller.dualBatteryEnabled.value,
              activeColor: const Color(0xFF34C759),
              onChanged: controller.onDualBatteryChanged,
            ),
          ),
        ],
      ),
    );
  }
}
