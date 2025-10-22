class BatteryInfoEntity {
  String? deviceModel;
  int? designCapacity;
  int? currentCapacity;
  int? cycleCount;
  int? dualBatteryEnabled;

  BatteryInfoEntity({
    this.deviceModel,
    this.designCapacity,
    this.currentCapacity,
    this.cycleCount,
    this.dualBatteryEnabled,
  });

  Map<String, dynamic> toMap() {
    return {
      'device_model': deviceModel,
      'design_capacity': designCapacity,
      'current_capacity': currentCapacity,
      'cycle_count': cycleCount,
      'dual_battery_enabled': dualBatteryEnabled,
    };
  }

  factory BatteryInfoEntity.fromMap(Map<String, dynamic> map) {
    return BatteryInfoEntity(
      deviceModel: map['device_model'],
      designCapacity: map['design_capacity'],
      currentCapacity: map['current_capacity'],
      cycleCount: map['cycle_count'],
      dualBatteryEnabled: map['dual_battery_enabled'],
    );
  }

  @override
  String toString() {
    return 'BatteryInfoEntity{deviceModel: $deviceModel, designCapacity: $designCapacity, currentCapacity: $currentCapacity, cycleCount: $cycleCount, dualBatteryEnabled: $dualBatteryEnabled}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BatteryInfoEntity &&
        other.deviceModel == deviceModel &&
        other.designCapacity == designCapacity &&
        other.currentCapacity == currentCapacity &&
        other.cycleCount == cycleCount &&
        other.dualBatteryEnabled == dualBatteryEnabled;
  }

  @override
  int get hashCode {
    return deviceModel.hashCode ^
        designCapacity.hashCode ^
        currentCapacity.hashCode ^
        cycleCount.hashCode ^
        dualBatteryEnabled.hashCode;
  }
}
