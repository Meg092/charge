import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AssetIcon extends StatelessWidget {
  final String iconName;
  final double? size;
  final Color? color;

  const AssetIcon({super.key, required this.iconName, this.size, this.color});

  static const Map<String, String> _iconMap = {
    'battery_charging_full': 'assets/icon_plug.png',
    'bolt': 'assets/icon_power.png',
    'shield': 'assets/icon_shield.png',
    'check': 'assets/icon_success.png',
    'close': 'assets/icon_close.png',
    'battery': 'assets/icon_battery.png',
    'analytics_outlined': 'assets/icon_power.png',
  };

  @override
  Widget build(BuildContext context) {
    final assetPath = _iconMap[iconName];

    if (assetPath == null) {
      return Icon(
        Icons.error,
        size: size ?? 20.sp,
        color: color ?? Colors.grey,
      );
    }

    Widget imageWidget = Image.asset(
      assetPath,
      width: size ?? 20.sp,
      height: size ?? 20.sp,
      errorBuilder: (context, error, stackTrace) {
        return Icon(
          Icons.error,
          size: size ?? 20.sp,
          color: color ?? Colors.grey,
        );
      },
    );

    if (color != null) {
      imageWidget = ColorFiltered(
        colorFilter: ColorFilter.mode(color!, BlendMode.srcIn),
        child: imageWidget,
      );
    }

    return imageWidget;
  }
}
