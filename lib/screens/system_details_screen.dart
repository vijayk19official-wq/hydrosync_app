import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../theme/app_theme.dart';
import '../widgets/trend_chart.dart';
class SystemDetailsScreen extends StatelessWidget {
  const SystemDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('System Details & History')),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Text('pH Levels (Last 7 Days)', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.purpleAccent)),
          const SizedBox(height: 16),
          TrendChart(lineColor: Colors.purpleAccent, dataPoints: _getPhData()),
          const SizedBox(height: 24),
          Text('EC / TDS Levels', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.lightGreenAccent)),
          const SizedBox(height: 16),
          TrendChart(lineColor: Colors.lightGreenAccent, dataPoints: _getEcData()),
        ],
      ),
    );
  }



  List<FlSpot> _getPhData() {
    return const [
      FlSpot(1, 6.0),
      FlSpot(2, 6.1),
      FlSpot(3, 5.9),
      FlSpot(4, 5.8),
      FlSpot(5, 6.2),
      FlSpot(6, 6.3),
      FlSpot(7, 5.8),
    ];
  }

  List<FlSpot> _getEcData() {
    return const [
      FlSpot(1, 1.2),
      FlSpot(2, 1.25),
      FlSpot(3, 1.3),
      FlSpot(4, 1.4),
      FlSpot(5, 1.45),
      FlSpot(6, 1.5),
      FlSpot(7, 1.55),
    ];
  }
}
