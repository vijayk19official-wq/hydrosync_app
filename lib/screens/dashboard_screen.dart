import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/hydro_provider.dart';
import '../models/system_alert.dart';
import '../widgets/sensor_card.dart';
import '../theme/app_theme.dart';
import 'package:intl/intl.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sensorDataAsync = ref.watch(sensorDataStreamProvider);
    final alerts = ref.watch(alertsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('HydroSync Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
          ),
        ],
      ),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('System status: Active', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppTheme.primaryColor)),
                    const SizedBox(height: 20),
                    _buildAlertsSection(context, alerts),
                    const SizedBox(height: 20),
                    Text('Real-time Metrics', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              sliver: sensorDataAsync.when(
                data: (data) => SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16.0,
                    mainAxisSpacing: 16.0,
                    childAspectRatio: 1.1,
                  ),
                  delegate: SliverChildListDelegate([
                    SensorCard(
                      title: 'pH Level',
                      value: data.ph.toStringAsFixed(1),
                      unit: 'pH',
                      icon: Icons.science,
                      color: Colors.purpleAccent,
                      isCritical: data.ph < 5.5 || data.ph > 6.5,
                    ),
                    SensorCard(
                      title: 'EC / TDS',
                      value: data.ec.toStringAsFixed(2),
                      unit: 'mS/cm',
                      icon: Icons.water_drop,
                      color: Colors.lightGreenAccent,
                    ),
                    SensorCard(
                      title: 'Temperature',
                      value: data.temperature.toStringAsFixed(1),
                      unit: '°C',
                      icon: Icons.thermostat,
                      color: Colors.orangeAccent,
                    ),
                    SensorCard(
                      title: 'Water Level',
                      value: data.waterLevel.toStringAsFixed(0),
                      unit: '%',
                      icon: Icons.waves,
                      color: AppTheme.accentColor,
                      isCritical: data.waterLevel < 20,
                    ),
                    SensorCard(
                      title: 'Humidity',
                      value: data.humidity.toStringAsFixed(0),
                      unit: '%',
                      icon: Icons.cloud,
                      color: Colors.cyanAccent,
                    ),
                  ]),
                ),
                loading: () => const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator())),
                error: (err, stack) => SliverToBoxAdapter(child: Center(child: Text('Error: $err', style: const TextStyle(color: Colors.red)))),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.touch_app),
                      label: const Text('MANUAL CONTROL PANEL'),
                      onPressed: () => Navigator.pushNamed(context, '/control'),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 56),
                      ),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.analytics),
                      label: const Text('VIEW HISTORICAL TRENDS'),
                      onPressed: () => Navigator.pushNamed(context, '/details'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.primaryColor,
                        side: const BorderSide(color: AppTheme.primaryColor),
                        minimumSize: const Size(double.infinity, 56),
                      ),
                    )
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildAlertsSection(BuildContext context, List alerts) {
    if (alerts.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.warningColor.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.notifications_active, color: AppTheme.warningColor),
              const SizedBox(width: 8),
              Text('Active Alerts', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18)),
            ],
          ),
          const SizedBox(height: 12),
          ...alerts.map((alert) => Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  alert.severity == AlertSeverity.critical ? Icons.error : Icons.warning,
                  color: alert.severity == AlertSeverity.critical ? AppTheme.dangerColor : AppTheme.warningColor,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(alert.title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                      Text(alert.message, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                    ],
                  ),
                ),
                Text(
                  DateFormat('HH:mm').format(alert.timestamp),
                  style: const TextStyle(color: Colors.white54, fontSize: 12),
                )
              ],
            ),
          )).toList(),
        ],
      ),
    );
  }
}
