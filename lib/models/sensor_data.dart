class SensorData {
  final double ph;
  final double ec; // TDS / EC in mS/cm or ppm
  final double temperature; // Celsius
  final double waterLevel; // Percentage 0-100
  final double humidity; // Percentage
  final DateTime timestamp;

  SensorData({
    required this.ph,
    required this.ec,
    required this.temperature,
    required this.waterLevel,
    required this.humidity,
    required this.timestamp,
  });

  factory SensorData.fromJson(Map<String, dynamic> json) {
    return SensorData(
      ph: json['ph']?.toDouble() ?? 7.0,
      ec: json['ec']?.toDouble() ?? 1.5,
      temperature: json['temperature']?.toDouble() ?? 24.0,
      waterLevel: json['waterLevel']?.toDouble() ?? 100.0,
      humidity: json['humidity']?.toDouble() ?? 60.0,
      timestamp: json['timestamp'] != null 
          ? DateTime.parse(json['timestamp']) 
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ph': ph,
      'ec': ec,
      'temperature': temperature,
      'waterLevel': waterLevel,
      'humidity': humidity,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}
