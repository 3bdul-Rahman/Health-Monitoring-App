import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:fl_chart/fl_chart.dart';

class HealthChartPage extends StatefulWidget {
  const HealthChartPage({super.key});

  @override
  State<HealthChartPage> createState() => _HealthChartPageState();
}

class _HealthChartPageState extends State<HealthChartPage> {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref(
    'devices/device_c482c34c/time_records',
  );

  List<Map<String, dynamic>> records = [];

  @override
  void initState() {
    super.initState();
    _fetchAllData();
  }

  void _fetchAllData() async {
    final snapshot = await _dbRef.get();
    final data = snapshot.value as Map<dynamic, dynamic>?;

    if (data == null) return;

    List<Map<String, dynamic>> tempRecords = [];

    data.forEach((timestamp, record) {
      final sensorValues = (record as Map)['sensor_values'] as Map?;
      if (sensorValues != null) {
        tempRecords.add({
          'time': timestamp,
          'temp': sensorValues['temp'] ?? 0,
          'rate': sensorValues['rate'] ?? 0,
          'o2': sensorValues['o2'] ?? 0,
        });
      }
    });

    tempRecords.sort(
      (a, b) => a['time'].toString().compareTo(b['time'].toString()),
    );

    setState(() {
      records = tempRecords;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Health Charts"),
        backgroundColor: Colors.green,
      ),
      body: records.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildChartCard(
                    "Temperature (°C)",
                    Colors.orange,
                    records.map((e) => e['temp'] as num).toList(),
                  ),
                  _buildChartCard(
                    "Heart Rate (bpm)",
                    Colors.red,
                    records.map((e) => e['rate'] as num).toList(),
                  ),
                  _buildChartCard(
                    "Oxygen Level (%)",
                    Colors.blue,
                    records.map((e) => e['o2'] as num).toList(),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildChartCard(String title, Color color, List<num> values) {
    const double fixedMinY = 0.0;
    const double fixedMaxY = 100.0;
    const double fixedIntervalY = 20.0;

    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 400,
              child: LineChart(
                LineChartData(
                  minY: fixedMinY,
                  maxY: fixedMaxY,

                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: true,

                    horizontalInterval: fixedIntervalY,
                  ),
                  borderData: FlBorderData(show: true),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),

                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        interval: 0.5,
                        getTitlesWidget: (value, meta) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              value.toStringAsFixed(
                                value.round() == value ? 0 : 1,
                              ),
                              style: const TextStyle(fontSize: 10),
                            ),
                          );
                        },
                      ),
                    ),

                    rightTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 45,

                        interval: fixedIntervalY,
                        getTitlesWidget: (value, meta) {
                          if (value % fixedIntervalY == 0) {
                            return Text(
                              value.toStringAsFixed(0),
                              style: const TextStyle(fontSize: 10),
                            );
                          }
                          return Container();
                        },
                      ),
                    ),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: List.generate(
                        values.length,
                        (index) =>
                            FlSpot(index.toDouble(), values[index].toDouble()),
                      ),
                      isCurved: false,
                      barWidth: 3,
                      color: color,
                      dotData: FlDotData(show: true),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
