import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../services/api_service.dart';
import '../../widgets/common_widgets.dart';

class DropoutScreen extends StatefulWidget {
  const DropoutScreen({super.key});

  @override
  State<DropoutScreen> createState() => _DropoutScreenState();
}

class _DropoutScreenState extends State<DropoutScreen> {
  final _fields = {
    'access': TextEditingController(),
    'tests': TextEditingController(),
    'assignments': TextEditingController(),
    'exam': TextEditingController(),
    'project': TextEditingController(),
    'attendance': TextEditingController(),
  };
  bool _loading = false;
  String? _result;
  double? _probability;

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _predict() async {
    setState(() { _loading = true; _result = null; });
    try {
      final data = {for (final e in _fields.entries) e.key: double.tryParse(e.value.text) ?? 0};
      final res = await ApiService().predictDropout(data);
      setState(() {
        _result = res['result'] as String?;
        _probability = (res['probability'] as num?)?.toDouble();
      });
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dropout Prediction')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ..._fields.entries.map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextField(
                  controller: e.value,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: e.key[0].toUpperCase() + e.key.substring(1)),
                ),
              )),
          ElevatedButton(
            onPressed: _loading ? null : _predict,
            child: _loading ? const CircularProgressIndicator(color: Colors.white) : const Text('Predict'),
          ),
          if (_result != null) ...[
            const SizedBox(height: 24),
            ResultCard(
              label: 'Prediction',
              value: _result!,
              color: _result == 'Graduate' ? Colors.green : Colors.red,
            ),
            const SizedBox(height: 12),
            ResultCard(label: 'Probability', value: '${_probability?.toStringAsFixed(1)}%', color: AppTheme.primary),
          ],
        ],
      ),
    );
  }
}
