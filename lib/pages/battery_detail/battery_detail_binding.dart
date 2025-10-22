import 'package:get/get.dart';

import 'battery_detail_logic.dart';

class BatteryDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => BatteryDetailLogic());
  }
}
