import 'package:flutter/material.dart';
import '../item.dart';
import '../services/firestore_service.dart';
import 'add_edit_item.dart';
import 'dashboard.dart';

class InventoryHomePage extends StatefulWidget {
  final String title;
  const InventoryHomePage({super.key, required this.title});

  @override
  State<InventoryHomePage> createState() => _InventoryHomePageState();
}

class _InventoryHomePageState extends State<InventoryHomePage> {
  String _query = '';
  String _categoryFilter = 'All';
  List<String> _categories = const ['All'];

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    final cats = await FirestoreService.instance.getAllCategoriesOnce();
    setState(() => _categories = ['All', ...cats]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          IconButton(
            tooltip: 'Dashboard',
            onPressed: () {
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => const DashboardScreen()));
            },
            icon: const Icon(Icons.analytics_outlined),
          )
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search by name...',
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final c = _categories[i];
                final selected = _categoryFilter == c;
                return ChoiceChip(
                  label: Text(c),
                  selected: selected,
                  onSelected: (_) => setState(() => _categoryFilter = c),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: StreamBuilder<List<Item>>(
              stream: FirestoreService.instance.getItemsStream(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                var items = snapshot.data!;
                // Apply search
                if (_query.isNotEmpty) {
                  items = items.where((e) => e.name.toLowerCase().contains(_query)).toList();
                }
                // Apply category filter
                if (_categoryFilter != 'All') {
                  items = items.where((e) => e.category == _categoryFilter).toList();
                }

                if (items.isEmpty) {
                  return const Center(child: Text('No items yet. Tap + to add.'));
                }

                return ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final it = items[i];
                    return Dismissible(
                      key: ValueKey(it.id ?? it.name + it.createdAt.toIso8601String()),
                      background: Container(
                        color: Colors.red,
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.only(left: 16),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      secondaryBackground: Container(
                        color: Colors.red,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 16),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      confirmDismiss: (direction) async {
                        return await showDialog<bool>(
                          context: context,
                          builder: (c) => AlertDialog(
                            title: const Text('Delete'),
                            content: const Text('Delete this item?'),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
                              FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Delete')),
                            ],
                          ),
                        );
                      },
                      onDismissed: (_) {
                        if (it.id != null) {
                          FirestoreService.instance.deleteItem(it.id!);
                        }
                      },
                      child: ListTile(
                        title: Text(it.name),
                        subtitle: Text('Category: ${it.category} • Price: ${it.price.toStringAsFixed(2)}'),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('Qty: ${it.quantity}', style: TextStyle(
                              color: it.quantity <= 0 ? Colors.red : null,
                              fontWeight: it.quantity <= 0 ? FontWeight.bold : FontWeight.normal,
                            )),
                            Text(
                              (it.price * it.quantity).toStringAsFixed(2),
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => AddEditItemScreen(item: it)),
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AddEditItemScreen()));
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
