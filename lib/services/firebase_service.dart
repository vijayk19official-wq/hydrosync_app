import 'dart:async';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/sensor_data.dart';
import '../models/system_config.dart';
import '../models/plant_cycle.dart';

class FirebaseService {
  FirebaseFirestore? _firestore;
  
  // Real Firestore Stream Controller (can be used alongside or instead of mock)
  // We keep mock for UI testing but provide real implementation.
  final _sensorDataController = StreamController<SensorData>.broadcast();
  Timer? _mockTimer;

  FirebaseService() {
    try {
      if (Firebase.apps.isNotEmpty) {
        _firestore = FirebaseFirestore.instance;
      }
    } catch (e) {
      print("Firebase not fully initialized yet. Falling back to Mock data.");
    }
    _startMockStream();
  }

  void _startMockStream() {
    _mockTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      final rand = Random();
      final mockData = SensorData(
        ph: 5.8 + (rand.nextDouble() * 0.4 - 0.2), // varies around 5.8
        ec: 1.5 + (rand.nextDouble() * 0.2 - 0.1),
        temperature: 24.0 + (rand.nextDouble() * 2 - 1),
        waterLevel: 80.0 - (rand.nextDouble() * 2), // dropping slowly
        humidity: 60.0 + (rand.nextDouble() * 5 - 2.5),
        timestamp: DateTime.now(),
      );
      _sensorDataController.add(mockData);
    });
  }

  /// Get a stream of real-time sensor data from Firestore
  Stream<SensorData> getSensorStream() {
    if (_firestore == null) {
      return _sensorDataController.stream;
    }
    
    // Return real Firestore stream:
    return _firestore!
        .collection('sensor_data')
        .orderBy('timestamp', descending: true)
        .limit(1)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isNotEmpty) {
        final data = snapshot.docs.first.data();
        return SensorData.fromJson(data);
      }
      return SensorData(
        ph: 7.0, ec: 1.5, temperature: 24.0, 
        waterLevel: 100.0, humidity: 60.0, timestamp: DateTime.now()
      );
    });
  }

  /// Add new sensor reading to Firestore (usually done by IoT devices)
  Future<void> addSensorData(SensorData data) async {
    if (_firestore == null) return;
    try {
      await _firestore!.collection('sensor_data').add(data.toJson());
    } catch (e) {
      print('Error adding sensor data: $e');
    }
  }

  /// Update system configuration in Firestore
  Future<void> updateConfig(SystemConfig config) async {
    if (_firestore == null) return;
    try {
      await _firestore!.collection('config').doc('system_config').set(config.toJson());
      print("Firestore: Config Updated successfully");
    } catch (e) {
      print("Firestore Error updating config: $e");
    }
  }

  /// Get current system configuration from Firestore
  Future<SystemConfig> getConfig() async {
    if (_firestore != null) {
      try {
        final snapshot = await _firestore!.collection('config').doc('system_config').get();
        if (snapshot.exists && snapshot.data() != null) {
          return SystemConfig.fromJson(snapshot.data()!);
        }
      } catch (e) {
        print("Firestore Error getting config: $e");
      }
    }
    return SystemConfig();
  }
  
  /// Update the plant cycle information in Firestore
  Future<void> updatePlantCycle(PlantCycle cycle) async {
    if (_firestore == null) return;
    try {
      await _firestore!.collection('plant_cycle').doc('current_cycle').set(cycle.toJson());
      print("Firestore: Plant Cycle Updated successfully");
    } catch (e) {
      print("Firestore Error updating plant cycle: $e");
    }
  }
  
  /// Retrieve plant cycle information from Firestore
  Future<PlantCycle> getPlantCycle() async {
    if (_firestore != null) {
      try {
        final snapshot = await _firestore!.collection('plant_cycle').doc('current_cycle').get();
        if (snapshot.exists && snapshot.data() != null) {
          return PlantCycle.fromJson(snapshot.data()!);
        }
      } catch (e) {
        print("Firestore Error getting plant cycle: $e");
      }
    }
    
    // Fallback default Plant Cycle
    return PlantCycle(
      plantName: 'Basil',
      startDate: DateTime.now().subtract(const Duration(days: 10)),
      expectedGrowthDays: 30,
    );
  }

  void dispose() {
    _mockTimer?.cancel();
    _sensorDataController.close();
  }
}
