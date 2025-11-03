import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  num temperature = 0;
  num heartRate = 0;
  num oxygen = 0;
  String? warningMessage;

  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref().child(
    'sensor_values',
  );

  @override
  void initState() {
    super.initState();
    _listenToSensorValues();
  }

  /// Listen to live sensor data from Firebase
  void _listenToSensorValues() {
    _dbRef.onValue.listen((DatabaseEvent event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>? ?? {};

      setState(() {
        temperature = (data['temp'] ?? 0) as num;
        heartRate = (data['rate'] ?? 0) as num;
        oxygen = (data['o2'] ?? 0) as num;
      });

      checkHealthStatus();
    });
  }

  /// Check health status and show warnings
  void checkHealthStatus() {
    String? message;

    if (temperature > 37.5) {
      message = '⚠️ درجة الحرارة مرتفعة! الرجاء مراجعة الطبيب.';
    } else if (heartRate < 50 || heartRate > 100) {
      message = '⚠️ معدل ضربات القلب غير طبيعي.';
    } else if (oxygen < 85) {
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

            // Temperature
            _buildHealthCard(
              icon: Icons.thermostat,
              label: 'Temperature',
              value: '${temperature.toStringAsFixed(1)} °C',
              color: Colors.orangeAccent,
            ),

            // Heart Rate
            _buildHealthCard(
              icon: Icons.favorite,
              label: 'Heart Rate',
              value: '$heartRate bpm',
              color: Colors.redAccent,
            ),

            // Oxygen Level
            _buildHealthCard(
              icon: Icons.bubble_chart,
              label: 'Oxygen Level',
              value: '$oxygen%',
              color: Colors.blueAccent,
            ),

            const SizedBox(height: 20),

            // Warning Message
            if (warningMessage != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: warningMessage == 'كل المؤشرات ضمن المستويات الطبيعية.'
                      ? const Color.fromARGB(
                          255,
                          157,
                          247,
                          179,
                        ).withValues(alpha: 0.1)
                      : Colors.redAccent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color:
                        warningMessage == 'كل المؤشرات ضمن المستويات الطبيعية.'
                        ? const Color.fromARGB(255, 49, 252, 100)
                        : Colors.redAccent,
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      warningMessage == 'كل المؤشرات ضمن المستويات الطبيعية.'
                          ? Icons.gpp_good_sharp
                          : Icons.warning_amber_rounded,
                      color:
                          warningMessage ==
                              'كل المؤشرات ضمن المستويات الطبيعية.'
                          ? const Color.fromARGB(255, 82, 255, 140)
                          : Colors.redAccent,
                      size: 30,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        warningMessage!,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color:
                              warningMessage ==
                                  'كل المؤشرات ضمن المستويات الطبيعية.'
                              ? const Color.fromARGB(255, 43, 129, 46)
                              : Colors.redAccent,
                        ),
                      ),
                    ),
                  ],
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
      shadowColor: color.withValues(alpha: 0.4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 20.0),
        child: Row(
          children: [
            CircleAvatar(
              radius: 25,
              backgroundColor: color.withValues(alpha: 0.15),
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
}
