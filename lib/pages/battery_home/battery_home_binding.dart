import 'package:get/get.dart';

import 'battery_home_logic.dart';

class BatteryHomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => BatteryHomeLogic());
  }
}
