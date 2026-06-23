import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final _email = TextEditingController();
  final _feedback = TextEditingController();
  List<dynamic> _items = [];
  bool _loading = false;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _email.dispose();
    _feedback.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final items = await ApiService().getFeedbacks();
      setState(() => _items = items);
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _submit() async {
    if (_email.text.isEmpty || _feedback.text.isEmpty) return;
    setState(() => _submitting = true);
    try {
      await ApiService().submitFeedback(_email.text.trim(), _feedback.text.trim());
      _feedback.clear();
      await _load();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Feedback submitted!')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Feedback')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(controller: _email, decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email))),
          const SizedBox(height: 12),
          TextField(
            controller: _feedback,
            maxLines: 4,
            decoration: const InputDecoration(labelText: 'Your Feedback', alignLabelWithHint: true),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _submitting ? null : _submit,
            child: _submitting ? const CircularProgressIndicator(color: Colors.white) : const Text('Submit Feedback'),
          ),
          const SizedBox(height: 28),
          const Text('Recent Feedback', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 12),
          if (_loading) const Center(child: CircularProgressIndicator())
          else if (_items.isEmpty)
            const Text('No feedback yet', style: TextStyle(color: Colors.grey))
          else
            ..._items.map((item) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(item['email'] as String),
                    subtitle: Text(item['feedback'] as String),
                  ),
                )),
        ],
      ),
    );
  }
}
