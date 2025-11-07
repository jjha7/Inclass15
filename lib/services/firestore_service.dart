import 'package:cloud_firestore/cloud_firestore.dart';
import '../item.dart';

class FirestoreService {
  FirestoreService._();
  static final instance = FirestoreService._();

  final _col = FirebaseFirestore.instance.collection('items');

  Future<void> addItem(Item item) async {
    await _col.add(item.toMap());
  }

  Stream<List<Item>> getItemsStream() {
    return _col.orderBy('createdAt', descending: true).snapshots().map(
          (snap) => snap.docs
              .map((d) => Item.fromMap(d.id, d.data()))
              .toList(),
        );
  }

  Future<void> updateItem(Item item) async {
    if (item.id == null) return;
    await _col.doc(item.id).update(item.toMap());
  }

  Future<void> deleteItem(String itemId) async {
    await _col.doc(itemId).delete();
  }

  Future<List<String>> getAllCategoriesOnce() async {
    final qs = await _col.get();
    final set = <String>{};
    for (final d in qs.docs) {
      final cat = d.data()['category']?.toString().trim() ?? '';
      if (cat.isNotEmpty) set.add(cat);
    }
    return set.toList()..sort();
  }
}
