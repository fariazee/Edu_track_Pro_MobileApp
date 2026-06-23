import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../services/api_service.dart';

class StudentAttendanceScreen extends StatefulWidget {
  const StudentAttendanceScreen({super.key});

  @override
  State<StudentAttendanceScreen> createState() => _StudentAttendanceScreenState();
}

class _StudentAttendanceScreenState extends State<StudentAttendanceScreen> {
  final _studentId = TextEditingController(text: 'S038');
  List<dynamic>? _data;
  bool _loading = false;

  @override
  void dispose() {
    _studentId.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _data = null; });
    try {
      final res = await ApiService().getStudentAttendance(_studentId.text.trim());
      setState(() => _data = res['data'] as List<dynamic>?);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Attendance Lookup')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: _studentId,
            decoration: const InputDecoration(labelText: 'Student ID', prefixIcon: Icon(Icons.badge)),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loading ? null : _load,
            child: _loading ? const CircularProgressIndicator(color: Colors.white) : const Text('Get Attendance'),
          ),
          if (_data != null && _data!.isNotEmpty) ...[
            const SizedBox(height: 24),
            SizedBox(
              height: 240,
              child: LineChart(
                LineChartData(
                  lineBarsData: [
                    LineChartBarData(
                      spots: List.generate(_data!.length, (i) => FlSpot(
                        i.toDouble(),
                        (_data![i]['predicted_attendance'] as num).toDouble(),
                      )),
                      color: AppTheme.primary,
                      isCurved: true,
                    ),
                    LineChartBarData(
                      spots: List.generate(_data!.length, (i) => FlSpot(
                        i.toDouble(),
                        (_data![i]['actual_avg_attendance'] as num).toDouble(),
                      )),
                      color: AppTheme.gold,
                      isCurved: true,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _legend(AppTheme.primary, 'Predicted'),
                const SizedBox(width: 20),
                _legend(AppTheme.gold, 'Actual'),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _legend(Color color, String label) => Row(
        children: [
          Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      );
}
