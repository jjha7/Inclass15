import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../item.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Inventory Dashboard')),
      body: StreamBuilder<List<Item>>(
        stream: FirestoreService.instance.getItemsStream(),
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text('Error: ${snap.error}'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snap.data!;
          final totalItems = items.length;
          final totalValue = items.fold<double>(0.0, (acc, e) => acc + (e.price * e.quantity));
          final outOfStock = items.where((e) => e.quantity <= 0).toList();

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    _StatCard(title: 'Total Items', value: totalItems.toString()),
                    _StatCard(title: 'Total Value', value: totalValue.toStringAsFixed(2)),
                    _StatCard(title: 'Out of Stock', value: outOfStock.length.toString()),
                  ],
                ),
                const SizedBox(height: 24),
                const Text('Out of Stock', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Expanded(
                  child: outOfStock.isEmpty
                      ? const Center(child: Text('All items in stock 🎉'))
                      : ListView.separated(
                          itemCount: outOfStock.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (context, i) {
                            final it = outOfStock[i];
                            return ListTile(
                              leading: const Icon(Icons.warning_amber_outlined),
                              title: Text(it.name),
                              subtitle: Text('Category: ${it.category}'),
                              trailing: Text('Qty: ${it.quantity}'),
                            );
                          },
                        ),
                )
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  const _StatCard({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 180,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
