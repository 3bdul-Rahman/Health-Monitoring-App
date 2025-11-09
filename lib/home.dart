import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:iot/chart.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  num temperature = 0;
  num heartRate = 0;
  num oxygen = 0;
  var last;
  String? warningMessage;

  // 🔹 Firebase reference to your specific device
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref().child(
    'devices/device_c482c34c/time_records',
  );

  @override
  void initState() {
    super.initState();
    _listenToLatestSensorValues();
  }

  void _listenToLatestSensorValues() {
    _dbRef.orderByKey().limitToLast(1).onValue.listen((DatabaseEvent event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;

      if (data == null) return;

      final lastTimeKey = data.keys.last;
      final lastReading =
          data[lastTimeKey]['sensor_values'] as Map<dynamic, dynamic>?;

      if (lastReading == null) return;

      setState(() {
        temperature = (lastReading['temp'] ?? 0) as num;
        heartRate = (lastReading['rate'] ?? 0) as num;
        oxygen = (lastReading['o2'] ?? 0) as num;
        last = lastTimeKey;
      });

      checkHealthStatus();
    });
  }

  void checkHealthStatus() {
    String? message;

    if (temperature > 37.5) {
      message = '⚠️ درجة الحرارة مرتفعة! الرجاء مراجعة الطبيب.';
    } else if (heartRate < 50 || heartRate > 100) {
      message = '⚠️ معدل ضربات القلب غير طبيعي.';
    } else if (oxygen < 80) {
      message = '⚠️ مستوى الأكسجين منخفض!';
    } else {
      message = 'كل المؤشرات ضمن المستويات الطبيعية.';
    }

    setState(() {
      warningMessage = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    log(last.toString());

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Live Health Data',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 20),

            _buildHealthCard(
              icon: Icons.thermostat,
              label: 'Temperature',
              value: '${temperature.toStringAsFixed(1)} °C',
              color: Colors.orangeAccent,
            ),

            _buildHealthCard(
              icon: Icons.favorite,
              label: 'Heart Rate',
              value: '${heartRate.toStringAsFixed(1)} bpm',
              color: Colors.redAccent,
            ),

            _buildHealthCard(
              icon: Icons.bubble_chart,
              label: 'Oxygen Level',
              value: '${oxygen.toStringAsFixed(1)} %',
              color: Colors.blueAccent,
            ),

            const SizedBox(height: 20),

            if (warningMessage != null) _buildWarningCard(warningMessage!),
            const SizedBox(height: 30),
            Center(
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const HealthChartPage(),
                    ),
                  );
                },
                icon: const Icon(
                  Icons.show_chart,
                  color: Colors.green,
                  size: 30,
                ),
                label: const Text(
                  'Show Chart',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                    fontSize: 22,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 80,
                    vertical: 20,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHealthCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Card(
      elevation: 4,
      shadowColor: color.withOpacity(0.4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 20.0),
        child: Row(
          children: [
            CircleAvatar(
              radius: 25,
              backgroundColor: color.withOpacity(0.15),
              child: Icon(icon, color: color, size: 30),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWarningCard(String message) {
    final isNormal = message == 'كل المؤشرات ضمن المستويات الطبيعية.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isNormal
            ? const Color.fromARGB(255, 157, 247, 179).withOpacity(0.1)
            : Colors.redAccent.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isNormal
              ? const Color.fromARGB(255, 49, 252, 100)
              : Colors.redAccent,
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Icon(
            isNormal ? Icons.gpp_good_sharp : Icons.warning_amber_rounded,
            color: isNormal
                ? const Color.fromARGB(255, 82, 255, 140)
                : Colors.redAccent,
            size: 30,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isNormal
                    ? const Color.fromARGB(255, 43, 129, 46)
                    : Colors.redAccent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
