# Connecting Hydrosync to ESP32 via Firebase

The easiest, most robust, and cross-platform way to connect your ESP32 hardware to this Flutter Dashboard is using **Firebase Realtime Database (RTDB)** as a central HUB.

## Architecture
ESP32 (Sensors) ➔ Firebase Realtime Database ➔ Flutter App

---

## Part 1: Firebase Project Setup
1. Go to the [Firebase Console](https://console.firebase.google.com/) and click **Add project**.
2. Once created, go to **Build ➔ Realtime Database** and click **Create Database**.
3. Choose a region, and start in **Test Mode** (So read/writes are open while you develop).
4. Note your Database URL (e.g., `https://your-project.firebaseio.com/`).

---

## Part 2: Connect the Flutter App
Your Flutter app already has `firebase_core` and `firebase_database` packages included in the `pubspec.yaml` we generated.

1. Install the [Firebase CLI](https://firebase.google.com/docs/cli) on your machine.
2. In your `Hydrosync-` folder terminal, run:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   *This links the Flutter app to your Firebase project and creates a `firebase_options.dart` file.*

3. Open `lib/main.dart` and uncomment the Firebase initialization:
   ```dart
   import 'package:firebase_core/firebase_core.dart';
   import 'firebase_options.dart';

   void main() async {
     WidgetsFlutterBinding.ensureInitialized();
     await NotificationService().init();
     await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
     runApp(const ProviderScope(child: HydrosyncApp()));
   }
   ```

4. Update `lib/services/firebase_service.dart`:
   Replace the `_startMockStream` with reading exactly from Firebase.
   ```dart
   import 'package:firebase_database/firebase_database.dart';

   // Inside FirebaseService:
   final DatabaseReference _dbRef = FirebaseDatabase.instance.ref();

   Stream<SensorData> getSensorStream() {
     return _dbRef.child('sensor_data').onValue.map((event) {
       final data = Map<String, dynamic>.from(event.snapshot.value as Map);
       return SensorData.fromJson(data);
     });
   }
   ```

---

## Part 3: Connect the ESP32 (Arduino IDE)
We will program the ESP32 to push JSON data to the exact path (`sensor_data`) the Flutter app is reading from.

1. **Install Firebase ESP32 Library Data:** In the Arduino IDE, go to Sketch ➔ Include Library ➔ Manage Libraries... and search for **Firebase ESP32 Client** by Mobizt. Install it.
2. **ESP32 Code structure:**

```cpp
#include <WiFi.h>
#include <FirebaseESP32.h>

#define WIFI_SSID "YOUR_WIFI_NAME"
#define WIFI_PASSWORD "YOUR_WIFI_PASSWORD"

// From Firebase Console Navigation -> Project Settings -> Service Accounts -> Database secrets
#define FIREBASE_HOST "your-project-default-rtdb.firebaseio.com"
#define FIREBASE_AUTH "YOUR_DATABASE_SECRET"

FirebaseData firebaseData;

void setup() {
  Serial.begin(115200);
  WiFi.begin(WIFI_SSID, WIFI_PASSWORD);
  
  while (WiFi.status() != WL_CONNECTED) {
    delay(500); Serial.print(".");
  }
  Serial.println("Connected to WiFi!");

  Firebase.begin(FIREBASE_HOST, FIREBASE_AUTH);
  Firebase.reconnectWiFi(true);
}

void loop() {
  // 1. Read your physical sensors (simulated here)
  float currentPh = 6.0;               // Read your pH probe
  float currentEc = 1.5;               // Read your TDS sensor
  float currentTemp = 24.5;            // Read your DS18B20 Temp sensor
  float currentWaterLevel = 85.0;      // Read ultrasonic or float switch
  float currentHumidity = 60.0;        // Read DHT11/DHT22

  // 2. Create the JSON packet exactly matching the Flutter SensorData model
  FirebaseJson json;
  json.set("ph", currentPh);
  json.set("ec", currentEc);
  json.set("temperature", currentTemp);
  json.set("waterLevel", currentWaterLevel);
  json.set("humidity", currentHumidity);
  json.set("timestamp", "2023-11-20T12:00:00.000Z"); // Or omit and let Flutter handle time

  // 3. Push to Firebase under the 'sensor_data' node
  if (Firebase.setJSON(firebaseData, "/sensor_data", json)) {
    Serial.println("Sent successfully!");
  } else {
    Serial.println("Error: " + firebaseData.errorReason());
  }

  // Delay before next reading (e.g., update every 5 seconds)
  delay(5000);
}
```

Whenever the ESP32 pushes new values to `/sensor_data`, Firebase will immediately notify the Flutter app via the Stream, and your Hydrosync Dashboard will update in real-time.
