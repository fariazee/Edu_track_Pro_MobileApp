import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../services/api_service.dart';

class AttendanceAnalystScreen extends StatefulWidget {
  const AttendanceAnalystScreen({super.key});

  @override
  State<AttendanceAnalystScreen> createState() => _AttendanceAnalystScreenState();
}

class _AttendanceAnalystScreenState extends State<AttendanceAnalystScreen> {
  Map<String, dynamic>? _courses;
  List<dynamic>? _predictions;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final courses = await ApiService().getCourseAttendance();
      final preds = await ApiService().getAttendancePredictions();
      setState(() {
        _courses = courses;
        _predictions = preds['predictions'] as List<dynamic>?;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Attendance Analytics')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (_courses != null) _courseChart(),
                const SizedBox(height: 16),
                if (_predictions != null) _predictionChart(),
              ],
            ),
    );
  }

  Widget _courseChart() {
    final courses = (_courses!['courses'] as List).cast<String>();
    final present = (_courses!['present'] as List).map((e) => (e as num).toDouble()).toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Course Attendance', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 16),
            SizedBox(
              height: 220,
              child: BarChart(
                BarChartData(
                  barGroups: List.generate(courses.length, (i) => BarChartGroupData(
                    x: i,
                    barRods: [BarChartRodData(toY: present[i], color: AppTheme.primary, width: 18)],
                  )),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _predictionChart() {
    final preds = _predictions!.take(14).toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('ML Attendance Predictions', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 16),
            SizedBox(
              height: 220,
              child: LineChart(
                LineChartData(
                  lineBarsData: [
                    LineChartBarData(
                      spots: List.generate(preds.length, (i) => FlSpot(
                        i.toDouble(),
                        (preds[i]['predicted_attendance'] as num).toDouble(),
                      )),
                      color: AppTheme.primary,
                      isCurved: true,
                      dotData: const FlDotData(show: false),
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
