import 'package:get/get.dart';

import 'battery_kernel_logic.dart';

class BatteryKernelBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(
      BatteryKernelLogic(),
      permanent: true,
    );
  }
}
