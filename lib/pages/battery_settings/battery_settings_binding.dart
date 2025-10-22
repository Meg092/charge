import 'package:get/get.dart';

import 'battery_settings_logic.dart';

class BatterySettingsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => BatterySettingsLogic());
  }
}
