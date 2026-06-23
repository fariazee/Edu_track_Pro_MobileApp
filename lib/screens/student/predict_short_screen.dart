import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../services/api_service.dart';
import '../../widgets/common_widgets.dart';

class PredictShortScreen extends StatefulWidget {
  const PredictShortScreen({super.key});

  @override
  State<PredictShortScreen> createState() => _PredictShortScreenState();
}

class _PredictShortScreenState extends State<PredictShortScreen> {
  final _hours = TextEditingController();
  bool _loading = false;
  double? _score;

  @override
  void dispose() {
    _hours.dispose();
    super.dispose();
  }

  Future<void> _predict() async {
    final h = double.tryParse(_hours.text);
    if (h == null) return;
    setState(() { _loading = true; _score = null; });
    try {
      final res = await ApiService().predictShort(h);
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
      appBar: AppBar(title: const Text('Quick Score Predict')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _hours,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Study Hours',
                prefixIcon: Icon(Icons.schedule),
                hintText: 'e.g. 5.5',
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _loading ? null : _predict,
              child: _loading ? const CircularProgressIndicator(color: Colors.white) : const Text('Predict Score'),
            ),
            if (_score != null) ...[
              const SizedBox(height: 28),
              ResultCard(label: 'Predicted Exam Score', value: '${_score!.toStringAsFixed(1)}%', color: AppTheme.primary),
            ],
          ],
        ),
      ),
    );
  }
}
