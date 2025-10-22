import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

void successToast(String msg) {
  Fluttertoast.showToast(
    msg: msg,
    toastLength: Toast.LENGTH_LONG,
    gravity: ToastGravity.BOTTOM,
    backgroundColor: Colors.green,
    textColor: Colors.white,
    fontSize: 16.0,
  );
}

void errorToast(String msg) {
  Fluttertoast.showToast(
    msg: msg,
    toastLength: Toast.LENGTH_LONG,
    gravity: ToastGravity.BOTTOM,
    backgroundColor: Colors.red,
    textColor: Colors.white,
    fontSize: 16.0,
  );
}

String getDateString(DateTime date) {
  return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}

String extractDateFromDateTime(String dateTimeString) {
  if (dateTimeString.contains(' ')) {
    return dateTimeString.split(' ')[0];
  }
  return dateTimeString;
}

String formatBatteryLevel(double level) {
  return '${level.toInt()}%';
}

String formatCapacity(double capacity) {
  return '${capacity.toInt()} mAh';
}

String formatCurrent(double current) {
  return '${current.toStringAsFixed(0)}mA';
}

String formatVoltage(double voltage) {
  return '${voltage.toStringAsFixed(2)}V';
}

String formatTemperature(double temperature) {
  return '${temperature.toStringAsFixed(1)}°C';
}

String formatPower(double power) {
  return '${power.toStringAsFixed(2)}W';
}

String formatTime(int minutes) {
  if (minutes < 60) {
    return '${minutes}min';
  } else {
    int hours = minutes ~/ 60;
    int remainingMinutes = minutes % 60;
    return '${hours}h ${remainingMinutes}min';
  }
}
