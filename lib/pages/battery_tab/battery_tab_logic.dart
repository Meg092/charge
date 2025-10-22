import 'package:get/get.dart';

class BatteryTabLogic extends GetxController {
  final currentIndex = 0.obs;

  void onTabChange(int index) {
    currentIndex.value = index;
  }

  void onCapacityTestTap() {
    Get.toNamed('/battery_detail');
  }
}
