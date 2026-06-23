import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../services/api_service.dart';

class StudentChartsScreen extends StatefulWidget {
  const StudentChartsScreen({super.key});

  @override
  State<StudentChartsScreen> createState() => _StudentChartsScreenState();
}

class _StudentChartsScreenState extends State<StudentChartsScreen> {
  Map<String, dynamic>? _data;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await ApiService().getStudentCharts('S038');
      setState(() { _data = data; _loading = false; });
    } catch (e) {
      setState(() => _loading = false);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Attendance Charts')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _data == null
              ? const Center(child: Text('No data'))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _pieCard(),
                    const SizedBox(height: 16),
                    _barCard(),
                  ],
                ),
    );
  }

  Widget _pieCard() {
    final breakdown = _data!['attendance_breakdown'] as Map<String, dynamic>;
    final labels = (breakdown['labels'] as List).cast<String>();
    final values = (breakdown['data'] as List).map((e) => (e as num).toDouble()).toList();
    final colors = [Colors.green, Colors.red, Colors.amber];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Attendance Breakdown', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sections: List.generate(labels.length, (i) => PieChartSectionData(
                    value: values[i],
                    title: labels[i],
                    color: colors[i],
                    radius: 55,
                  )),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _barCard() {
    final course = _data!['course_engagement'] as Map<String, dynamic>;
    final labels = (course['labels'] as List).cast<String>();
    final values = (course['values'] as List).map((e) => (e as num).toDouble()).toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Course Engagement', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  barGroups: List.generate(labels.length, (i) => BarChartGroupData(
                    x: i,
                    barRods: [BarChartRodData(toY: values[i], color: AppTheme.primary, width: 20)],
                  )),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
