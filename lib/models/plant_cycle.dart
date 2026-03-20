class PlantCycle {
  final String plantName;
  final DateTime startDate;
  final int expectedGrowthDays;

  PlantCycle({
    required this.plantName,
    required this.startDate,
    required this.expectedGrowthDays,
  });

  DateTime get harvestDate => startDate.add(Duration(days: expectedGrowthDays));
  
  int get daysElapsed => DateTime.now().difference(startDate).inDays;
  
  double get progressPercentage {
    final progress = daysElapsed / expectedGrowthDays;
    return progress > 1.0 ? 1.0 : (progress < 0.0 ? 0.0 : progress);
  }
  
  bool get isReadyForHarvest => daysElapsed >= expectedGrowthDays;

  factory PlantCycle.fromJson(Map<String, dynamic> json) {
    return PlantCycle(
      plantName: json['plantName'] ?? 'Lettuce',
      startDate: json['startDate'] != null 
          ? DateTime.parse(json['startDate']) 
          : DateTime.now(),
      expectedGrowthDays: json['expectedGrowthDays'] ?? 45,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'plantName': plantName,
      'startDate': startDate.toIso8601String(),
      'expectedGrowthDays': expectedGrowthDays,
    };
  }
}
