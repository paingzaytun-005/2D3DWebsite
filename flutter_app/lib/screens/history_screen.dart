import 'package:flutter/material.dart';

import '../models/result.dart';
import '../services/api_service.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, required this.apiService});

  final ApiService apiService;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late Future<List<LotteryResult>> _historyFuture;

  @override
  void initState() {
    super.initState();
    _historyFuture = widget.apiService.fetchHistory();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<LotteryResult>>(
      future: _historyFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Failed to load history: ${snapshot.error}'));
        }
        final history = snapshot.data ?? [];
        if (history.isEmpty) {
          return const Center(child: Text('No history yet.'));
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: history.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final item = history.reversed.toList()[index];
            return Card(
              child: ListTile(
                title: Text('2D: ${item.result2d} | 3D: ${item.result3d}'),
                subtitle: Text(
                  'SET ${item.snapshot.setIndex.toStringAsFixed(2)} / '
                  'Value ${item.snapshot.setValue.toStringAsFixed(2)}',
                ),
                trailing: Text(
                  item.snapshot.capturedAt.toLocal().toString(),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            );
          },
        );
      },
    );
  }
}
