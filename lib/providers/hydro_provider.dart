import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/firebase_service.dart';
import '../models/sensor_data.dart';
import '../models/system_config.dart';
import '../models/plant_cycle.dart';
import '../models/system_alert.dart';

// Service provider
final firebaseServiceProvider = Provider<FirebaseService>((ref) {
  final service = FirebaseService();
  ref.onDispose(() => service.dispose());
  return service;
});

// Streams
final sensorDataStreamProvider = StreamProvider<SensorData>((ref) {
  final service = ref.watch(firebaseServiceProvider);
  return service.getSensorStream();
});

// Config State Notifier
class SystemConfigNotifier extends StateNotifier<AsyncValue<SystemConfig>> {
  final FirebaseService _service;

  SystemConfigNotifier(this._service) : super(const AsyncValue.loading()) {
    _loadConfig();
  }

  Future<void> _loadConfig() async {
    try {
      final config = await _service.getConfig();
      state = AsyncValue.data(config);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateConfig(SystemConfig newConfig) async {
    state = AsyncValue.data(newConfig);
    await _service.updateConfig(newConfig);
  }
}

final configProvider = StateNotifierProvider<SystemConfigNotifier, AsyncValue<SystemConfig>>((ref) {
  return SystemConfigNotifier(ref.watch(firebaseServiceProvider));
});

// Plant Cycle Provider
final plantCycleProvider = FutureProvider<PlantCycle>((ref) async {
  final service = ref.watch(firebaseServiceProvider);
  return await service.getPlantCycle();
});

// Alerts Provider (Mock static list for now)
final alertsProvider = Provider<List<SystemAlert>>((ref) {
  return [
    SystemAlert(
      id: "1",
      title: "Low Water Level",
      message: "Reservoir dropped below 20%. Refill needed.",
      severity: AlertSeverity.warning,
      timestamp: DateTime.now().subtract(const Duration(hours: 1)),
    ),
    SystemAlert(
      id: "2",
      title: "pH Spike",
      message: "pH exceeded 6.5. Adjusting automatically.",
      severity: AlertSeverity.info,
      timestamp: DateTime.now().subtract(const Duration(minutes: 15)),
    )
  ];
});
