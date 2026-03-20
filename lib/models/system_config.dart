class SystemConfig {
  final bool autoNutrientDelivery;
  final bool autoPhAdjustment;
  final bool autoWaterCirculation;
  
  final double targetPhMin;
  final double targetPhMax;
  final double targetEcMin;
  final double targetEcMax;
  
  final bool lightEnabled;
  final double lightIntensity; // 0.0 to 1.0
  final String lightSpectrum; // "Vegetative", "Flowering", "Full"

  SystemConfig({
    this.autoNutrientDelivery = true,
    this.autoPhAdjustment = true,
    this.autoWaterCirculation = true,
    this.targetPhMin = 5.5,
    this.targetPhMax = 6.5,
    this.targetEcMin = 1.2,
    this.targetEcMax = 2.0,
    this.lightEnabled = true,
    this.lightIntensity = 0.8,
    this.lightSpectrum = "Vegetative",
  });

  factory SystemConfig.fromJson(Map<String, dynamic> json) {
    return SystemConfig(
      autoNutrientDelivery: json['autoNutrientDelivery'] ?? true,
      autoPhAdjustment: json['autoPhAdjustment'] ?? true,
      autoWaterCirculation: json['autoWaterCirculation'] ?? true,
      targetPhMin: json['targetPhMin']?.toDouble() ?? 5.5,
      targetPhMax: json['targetPhMax']?.toDouble() ?? 6.5,
      targetEcMin: json['targetEcMin']?.toDouble() ?? 1.2,
      targetEcMax: json['targetEcMax']?.toDouble() ?? 2.0,
      lightEnabled: json['lightEnabled'] ?? true,
      lightIntensity: json['lightIntensity']?.toDouble() ?? 0.8,
      lightSpectrum: json['lightSpectrum'] ?? "Vegetative",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'autoNutrientDelivery': autoNutrientDelivery,
      'autoPhAdjustment': autoPhAdjustment,
      'autoWaterCirculation': autoWaterCirculation,
      'targetPhMin': targetPhMin,
      'targetPhMax': targetPhMax,
      'targetEcMin': targetEcMin,
      'targetEcMax': targetEcMax,
      'lightEnabled': lightEnabled,
      'lightIntensity': lightIntensity,
      'lightSpectrum': lightSpectrum,
    };
  }
}
