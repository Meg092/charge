import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'battery_tab_logic.dart';
import '../battery_home/battery_home_view.dart';
import '../battery_settings/battery_settings_view.dart';
import '../../components/asset_icon.dart';

class BatteryTabPage extends GetView<BatteryTabLogic> {
  const BatteryTabPage({super.key});

  @override
  Widget build(BuildContext context) {
    final pages = [const BatteryHomePage(), const BatterySettingsPage()];

    return Scaffold(
      body: Obx(
        () =>
            IndexedStack(index: controller.currentIndex.value, children: pages),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                index: 0,
                activeIcon: 'assets/icon_home_active.png',
                inactiveIcon: 'assets/icon_home_inactive.png',
                label: 'Home',
              ),
              _buildCenterButton(),
              _buildNavItem(
                index: 1,
                activeIcon: 'assets/icon_settings_active.png',
                inactiveIcon: 'assets/icon_settings_inactive.png',
                label: 'Settings',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required String activeIcon,
    required String inactiveIcon,
    required String label,
  }) {
    return Obx(() {
      final isActive = controller.currentIndex.value == index;
      return GestureDetector(
        onTap: () => controller.onTabChange(index),
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                isActive ? activeIcon : inactiveIcon,
                width: 24.w,
                height: 24.w,
              ),
              SizedBox(height: 4.h),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.sp,
                  color:
                      isActive
                          ? const Color(0xFF007AFF)
                          : const Color(0xFF8E8E93),
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildCenterButton() {
    return GestureDetector(
      onTap: controller.onCapacityTestTap,
      child: Padding(
        padding: EdgeInsets.only(top: 2.h),
        child: Container(
          width: 60.w,
          height: 60.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [Color(0xFF007AFF), Color(0xFF0051D5)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF007AFF).withOpacity(0.3),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AssetIcon(iconName: 'bolt', color: Colors.white, size: 28.sp),
              Text(
                'Test',
                style: TextStyle(
                  fontSize: 10.sp,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
