import 'package:battery/pages/battery_detail/battery_detail_binding.dart';
import 'package:battery/pages/battery_detail/battery_detail_rule.dart';
import 'package:battery/pages/battery_detail/battery_detail_view.dart';
import 'package:battery/pages/battery_home/battery_home_binding.dart';
import 'package:battery/pages/battery_home/battery_home_view.dart';
import 'package:battery/pages/battery_kernel/battery_kernel_binding.dart';
import 'package:battery/pages/battery_kernel/battery_kernel_view.dart';
import 'package:battery/pages/battery_settings/battery_settings_binding.dart';
import 'package:battery/pages/battery_settings/battery_settings_view.dart';
import 'package:battery/pages/battery_tab/battery_tab_binding.dart';
import 'package:battery/pages/battery_tab/battery_tab_view.dart';
import 'package:battery/services/battery_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'db_battery/data.dart';

Color primaryColor = const Color(0xFF007AFF);
Color bgColor = const Color(0xFFF5F5F7);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  await Get.putAsync(() => DB().init());
  final prefs = await SharedPreferences.getInstance();
  Get.put(prefs);

  Get.put(BatteryService());

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return GetMaterialApp(
          debugShowCheckedModeBanner: false,
          getPages: Charge,
          initialRoute: '/',
          theme: ThemeData(
            useMaterial3: true,
            primaryColor: primaryColor,
            scaffoldBackgroundColor: bgColor,
            colorScheme: ColorScheme.light(
              primary: primaryColor,
              surface: const Color(0xFFFFFFFF),
            ),
            appBarTheme: const AppBarTheme(
              elevation: 0,
              scrolledUnderElevation: 0,
              centerTitle: true,
              titleTextStyle: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Color(0xFF000000),
              ),
              backgroundColor: Colors.white,
              iconTheme: IconThemeData(size: 22, color: Color(0xFF000000)),
            ),
            bottomNavigationBarTheme: BottomNavigationBarThemeData(
              selectedLabelStyle: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 12,
              ),
              unselectedLabelStyle: const TextStyle(
                fontWeight: FontWeight.w400,
                fontSize: 12,
              ),
              showSelectedLabels: true,
              showUnselectedLabels: true,
              selectedItemColor: primaryColor,
              unselectedItemColor: const Color(0xFF8E8E93),
              elevation: 0,
              backgroundColor: const Color(0xFFFFFFFF),
            ),
          ),
        );
      },
    );
  }
}
List<GetPage<dynamic>> Charge = [
  GetPage(
    name: '/',
    page: () => const BatteryKernelView(),
    binding: BatteryKernelBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/battery_tab',
    page: () => const BatteryTabPage(),
    binding: BatteryTabBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/battery_home',
    page: () => const BatteryHomePage(),
    binding: BatteryHomeBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/battery_detail',
    page: () => const BatteryDetailPage(),
    binding: BatteryDetailBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/battery_detail_rule',
    page: () => BatteryDetailRule(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/battery_settings',
    page: () => const BatterySettingsPage(),
    binding: BatterySettingsBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
];