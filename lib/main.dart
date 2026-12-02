import 'package:flutter/material.dart';
import 'detail_screen.dart';
import 'item_form.dart';
import 'logic.dart';
import 'storage.dart';
import 'ui_helpers.dart';

void main() => runApp(const PocketPantryApp());

class PocketPantryApp extends StatelessWidget {
  const PocketPantryApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'PocketPantry',
        theme: ThemeData(colorSchemeSeed: Colors.green, useMaterial3: true),
        home: const ListScreen(),
      );
}

class ListScreen extends StatefulWidget {
  const ListScreen({super.key});

  @override
  State<ListScreen> createState() => _ListScreenState();
}

class _ListScreenState extends State<ListScreen> {
  List<PantryItem> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final items = await loadItems();
    setState(() {
      _items = items;
      _loading = false;
    });
  }

  Future<void> _add() async {
    final item = await Navigator.push<PantryItem>(
      context,
      MaterialPageRoute(builder: (_) => const ItemFormScreen()),
    );
    if (item != null) {
      setState(() => _items.add(item));
      await saveItems(_items);
    }
  }

  Future<void> _open(PantryItem item) async {
    final result = await Navigator.push<DetailResult>(
      context,
      MaterialPageRoute(builder: (_) => DetailScreen(item: item)),
    );
    if (result == null) return;
    setState(() {
      if (result.deleted) {
        _items.removeWhere((i) => i.id == item.id);
      } else if (result.updated != null) {
        final index = _items.indexWhere((i) => i.id == item.id);
        _items[index] = result.updated!;
      }
    });
    await saveItems(_items);
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final sorted = sortItems(_items, today);
    return Scaffold(
      appBar: AppBar(title: Text('PocketPantry (${_items.length})')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : sorted.isEmpty
              ? const Center(child: Text('Your pantry is empty'))
              : ListView.builder(
                  itemCount: sorted.length,
                  itemBuilder: (context, index) {
                    final item = sorted[index];
                    final days = daysLeft(item.expiry, today);
                    final status = statusFor(days);
                    return ListTile(
                      title: Text(item.name),
                      subtitle: Text(
                          '${daysText(days)} · ${locationLabel(item.location)}'),
                      trailing: Text(
                        statusLabel(status),
                        style: TextStyle(
                          color: statusColor(status),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onTap: () => _open(item),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _add,
        icon: const Icon(Icons.add),
        label: const Text('Add item'),
      ),
    );
  }
}