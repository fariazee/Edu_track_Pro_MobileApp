import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../services/api_service.dart';
import '../../widgets/common_widgets.dart';

class ExamScoreScreen extends StatefulWidget {
  const ExamScoreScreen({super.key});

  @override
  State<ExamScoreScreen> createState() => _ExamScoreScreenState();
}

class _ExamScoreScreenState extends State<ExamScoreScreen> {
  final _studyHours = TextEditingController();
  final _attendance = TextEditingController();
  final _sleep = TextEditingController();
  final _prevScore = TextEditingController();
  String _activity = 'none';
  bool _loading = false;
  double? _score;

  @override
  void dispose() {
    _studyHours.dispose();
    _attendance.dispose();
    _sleep.dispose();
    _prevScore.dispose();
    super.dispose();
  }

  Future<void> _predict() async {
    setState(() { _loading = true; _score = null; });
    try {
      final res = await ApiService().predictExam({
        'study_hours': double.tryParse(_studyHours.text) ?? 0,
        'attendance': double.tryParse(_attendance.text) ?? 0,
        'sleep_hours': double.tryParse(_sleep.text) ?? 0,
        'prev_score': double.tryParse(_prevScore.text) ?? 0,
        'extra_activity': _activity,
      });
      setState(() => _score = (res['predicted_score'] as num).toDouble());
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Exam Score Prediction')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(controller: _studyHours, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Study Hours')),
          const SizedBox(height: 12),
          TextField(controller: _attendance, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Attendance %')),
          const SizedBox(height: 12),
          TextField(controller: _sleep, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Sleep Hours')),
          const SizedBox(height: 12),
          TextField(controller: _prevScore, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Previous Score')),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _activity,
            decoration: const InputDecoration(labelText: 'Extracurricular Activity'),
            items: ['none', 'music', 'sports', 'drama', 'game']
                .map((a) => DropdownMenuItem(value: a, child: Text(a[0].toUpperCase() + a.substring(1))))
                .toList(),
            onChanged: (v) => setState(() => _activity = v ?? 'none'),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _loading ? null : _predict,
            child: _loading ? const CircularProgressIndicator(color: Colors.white) : const Text('Predict Score'),
          ),
          if (_score != null) ...[
            const SizedBox(height: 24),
            ResultCard(label: 'Predicted Score', value: '${_score!.toStringAsFixed(1)}%', color: AppTheme.primary),
          ],
        ],
      ),
    );
  }
}
