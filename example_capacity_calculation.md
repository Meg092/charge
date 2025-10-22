# 电池容量计算方案

## 概述

这个方案通过监控充电过程中的电量百分比变化来计算实际的电池容量。主要通过以下几种方法：

## 计算方法

### 1. 电流积分法（最准确）

通过记录充电过程中的电流变化，计算实际充入的毫安时(mAh)：

```dart
// 实际充入容量 = Σ(电流 × 时间间隔)
double totalChargedMah = 0;
for (int i = 1; i < chargingData.length; i++) {
  final timeInterval = curr.timestamp.difference(prev.timestamp).inHours;
  final avgCurrent = (prev.current + curr.current) / 2;
  totalChargedMah += avgCurrent * timeInterval;
}

// 实际总容量 = 充入容量 / 充电百分比 * 100
double actualCapacity = (totalChargedMah / percentageGained) * 100;
```

### 2. 充电曲线分析法

分析充电速度的变化模式来估算容量：

```dart
// 计算充电速率（%/分钟）
double chargingRate = levelDiff / timeDiffMinutes;

// 基于充电特性估算容量
double estimatedCapacity = designCapacity * adjustmentFactor;
```

### 3. 充电时间法

基于充电时间与标准时间的对比：

```dart
// 实际每1%充电时间
Duration actualTimeFor1Percent = totalTime / percentageGained;

// 与标准时间对比得出容量比例
double capacityRatio = standardTime / actualTimeFor1Percent;
double estimatedCapacity = designCapacity * capacityRatio;
```

## 使用示例

### 测试流程

1. **开始测试**：电量低于 70%时开始充电测试
2. **数据记录**：每 2 秒记录一次充电数据（电量、电流、电压、温度）
3. **实时计算**：持续更新测试进度
4. **完成测试**：达到目标电量（通常 100%）后计算最终容量

### 核心代码

```dart
// 开始测试
Future<void> startCapacityTest() async {
  isTestRunning.value = true;
  _testStartLevel = currentBatteryLevel;
  _testTargetLevel = 100;
  _testStartTime = DateTime.now();
  _chargingData.clear(); // 清空历史数据

  // 启动数据记录
  _startProgressTracking();
}

// 数据记录
void recordChargingData() {
  final dataPoint = ChargingDataPoint(
    timestamp: DateTime.now(),
    batteryLevel: currentLevel,
    voltage: batteryService.voltage.value,
    current: batteryService.current.value,
    temperature: batteryService.temperature.value,
  );
  _chargingData.add(dataPoint);
}

// 完成测试并计算容量
Future<void> completeTest() async {
  final actualCapacity = _calculateActualBatteryCapacity(
    capacityGained,
    testDuration
  );

  // 显示结果
  showResult("实际容量: ${actualCapacity.toInt()}mAh");
}
```

## 准确性提升建议

### 1. 完整充电周期

- 从低电量（<20%）开始充电
- 充电至 100%获得更准确的数据
- 避免中途中断充电

### 2. 环境控制

- 保持稳定的温度环境
- 使用原装充电器
- 避免同时使用设备

### 3. 多次测试平均

- 进行多次测试取平均值
- 记录不同条件下的测试结果
- 建立历史数据对比

### 4. 数据校准

- 结合设备的充电特性曲线
- 考虑电池老化因素
- 参考制造商规格数据

## 注意事项

1. **电流数据准确性**：某些设备可能无法提供准确的实时电流数据
2. **充电效率**：需要考虑充电转换效率（通常 85-95%）
3. **温度影响**：温度会影响电池容量和充电速度
4. **电池老化**：随着使用时间增长，实际容量会逐渐下降

## 实际应用

这个方案特别适用于：

- 电池健康度检测
- 设备维护评估
- 电池更换决策
- 性能优化分析

通过持续监控和记录，可以建立设备的电池健康档案，为用户提供准确的电池状态信息。
