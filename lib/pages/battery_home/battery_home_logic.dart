import 'package:get/get.dart';
import '../../services/battery_service.dart';

class BatteryHomeLogic extends GetxController {
  final BatteryService batteryService = Get.find<BatteryService>();
}
