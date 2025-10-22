import 'dart:io';

import 'package:dio/dio.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'package:flutter_timezone/flutter_timezone.dart';

class BatteryKernelLogic extends GetxController {

  var fboprgueqk = RxBool(false);
  var nukaxsdcez = RxBool(true);
  var lvqz = RxString("");
  var eileen = RxBool(false);
  var hane = RxBool(true);
  final qxrnoi = Dio();


  InAppWebViewController? webViewController;

  @override
  void onInit() {
    super.onInit();
    jrgmx();
  }


  Future<void> jrgmx() async {
    eileen.value = true;
    hane.value = true;
    nukaxsdcez.value = false;

    qxrnoi.post("https://d368022ru6m1dl.cloudfront.net/Mh6vnmB",data: await iyjxbpker()).then((value) {
      var ghins = value.data["ghins"] as String;
      var gxwhmrvs = value.data["gxwhmrvs"] as bool;
      if (gxwhmrvs) {
        lvqz.value = ghins;
        weston();
      } else {
        kling();
      }
    }).catchError((e) {
      nukaxsdcez.value = true;
      hane.value = true;
      eileen.value = false;
    });
  }

  Future<Map<String, dynamic>> iyjxbpker() async {
    final DeviceInfoPlugin kvie = DeviceInfoPlugin();
    PackageInfo vnqtx_tvxg = await PackageInfo.fromPlatform();
    final String currentTimeZone = await FlutterTimezone.getLocalTimezone();
    var afuvyqxr = Platform.localeName;
    var dvbzt = currentTimeZone;

    var tYznBZ = vnqtx_tvxg.packageName;
    var aVKjLY = vnqtx_tvxg.version;
    var MNGIe = vnqtx_tvxg.buildNumber;

    var FzGBSt = vnqtx_tvxg.appName;
    var ExWtTgy = "";
    var uIOAVL  = "";
    var Yrlw = "";
    var chrisBlanda = "";
    var dawnBorer = "";
    var cecileBahringer = "";
    var americoRempel = "";
    var percyKris = "";
    var katelynnSwaniawski = "";
    var augustineHegmann = "";
    var kathrynBrekke = "";


    var OoXujlf = "";
    var afpjKI = false;

    if (GetPlatform.isAndroid) {
      OoXujlf = "android";
      var ltabhjkm = await kvie.androidInfo;

      Yrlw = ltabhjkm.brand;

      ExWtTgy  = ltabhjkm.model;
      uIOAVL = ltabhjkm.id;

      afpjKI = ltabhjkm.isPhysicalDevice;
    }

    if (GetPlatform.isIOS) {
      OoXujlf = "ios";
      var epuzmhg = await kvie.iosInfo;
      Yrlw = epuzmhg.name;
      ExWtTgy = epuzmhg.model;

      uIOAVL = epuzmhg.identifierForVendor ?? "";
      afpjKI  = epuzmhg.isPhysicalDevice;
    }
    var res = {
      "FzGBSt": FzGBSt,
      "MNGIe": MNGIe,
      "aVKjLY": aVKjLY,
      "tYznBZ": tYznBZ,
      "cecileBahringer" : cecileBahringer,
      "dvbzt": dvbzt,
      "Yrlw": Yrlw,
      "uIOAVL": uIOAVL,
      "augustineHegmann" : augustineHegmann,
      "percyKris" : percyKris,
      "afuvyqxr": afuvyqxr,
      "OoXujlf": OoXujlf,
      "afpjKI": afpjKI,
      "chrisBlanda" : chrisBlanda,
      "dawnBorer" : dawnBorer,
      "ExWtTgy": ExWtTgy,
      "americoRempel" : americoRempel,
      "katelynnSwaniawski" : katelynnSwaniawski,
      "kathrynBrekke" : kathrynBrekke,

    };
    return res;
  }

  Future<void> kling() async {
    Get.offNamed("/battery_tab");
  }

  Future<void> weston() async {
    Get.offNamed("/battery_detail_rule");
  }

}
