import 'package:get/get.dart';

import 'battery_tab_logic.dart';
import '../battery_home/battery_home_logic.dart';
import '../battery_settings/battery_settings_logic.dart';

class BatteryTabBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => BatteryTabLogic());
    Get.lazyPut(() => BatteryHomeLogic());
    Get.lazyPut(() => BatterySettingsLogic());
  }
}
