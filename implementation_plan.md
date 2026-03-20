# Hydrosync Flutter App Implementation Plan

This plan outlines the architecture for the Flutter-based hydroponics monitoring and control application. It is designed to support Android and Web, integrating with ESP32 and Firebase.

## Goal Description

Build a high-quality, responsive Flutter dashboard to monitor and control a hydroponics setup with the following features:
- Real-time display of pH, EC/TDS, temperature, water level, humidity, and historical trend charts.
- Automated & manual control for nutrient delivery, water supply, and grow lights.
- Plant growth cycle tracking and harvest notifications.
- Firebase integration for cloud sync and ESP32 IoT connectivity.

## Proposed Changes

### Configuration and Setup

#### [pubspec.yaml](file:///d:/Hydrosync-/pubspec.yaml)
- Define Flutter dependencies (`firebase_core`, `firebase_database`, `fl_chart`, `provider` or `flutter_riverpod`, `flutter_local_notifications`, `intl`, `google_fonts`, `http`).

### Core Architecture

#### Models
Create data models to represent sensor data, system configuration, and growth cycles:
- `lib/models/sensor_data.dart`: pH, EC, Temp, Humidity, Water Level.
- `lib/models/system_config.dart`: Auto-mode flags, light schedules, target pH/EC.
- `lib/models/plant_cycle.dart`: Start date, expected harvest date, plant type.

#### Services
- `lib/services/firebase_service.dart`: Handles read/write to Firebase Realtime Database / Firestore.
- `lib/services/esp32_service.dart`: For direct API communication with ESP32 if not routing purely through Firebase.
- `lib/services/notification_service.dart`: Local alerts for system issues and harvesting.

#### State Management
- `lib/providers/hydro_provider.dart`: Global state holder (using Riverpod or Provider) to stream data to UI efficiently.

### User Interface (UI)

#### Screens
- `lib/screens/dashboard_screen.dart`: Overview of multiple systems, current real-time stats, and quick actions.
- `lib/screens/system_details_screen.dart`: Deep dive into a specific system (charts, historical trends).
- `lib/screens/control_panel_screen.dart`: Manual overrides (Nutrients, Water, Light Intensity/Spectrum).
- `lib/screens/settings_screen.dart`: Plant cycle input, notification preferences, target thresholds.

#### Widgets
- `lib/widgets/sensor_card.dart`: Reusable card for gauge/value display.
- `lib/widgets/trend_chart.dart`: Wrapper for `fl_chart` to show historical data.
- `lib/widgets/control_switch.dart`: Quick toggles for manual controls.

### Theme and Aesthetics
- `lib/theme/app_theme.dart`: A dark-mode optimized, glassmorphism-inspired tech theme suitable for a premium IoT dashboard.

## Verification Plan

### Automated Tests
- Standard widget testing in Flutter (`flutter test`).
- We will provide mock implementations for Firebase and ESP32 services to verify the UI logic independently of physical hardware.

### Manual Verification
- Compile and run on Web (`flutter run -d chrome`) or Windows (`flutter run -d windows`) to review the layout, responsiveness, animations, and premium aesthetic.
- Verify simulated state changes (e.g., toggling a light switch) update the Provider state properly.
