import 'package:flutter/material.dart';
import 'item_form.dart';
import 'logic.dart';
import 'ui_helpers.dart';

class DetailResult {
  final PantryItem? updated;
  final bool deleted;
  const DetailResult({this.updated, this.deleted = false});
}

class DetailScreen extends StatelessWidget {
  final PantryItem item;
  const DetailScreen({super.key, required this.item});

  Future<void> _edit(BuildContext context) async {
    final edited = await Navigator.push<PantryItem>(
      context,
      MaterialPageRoute(builder: (_) => ItemFormScreen(existing: item)),
    );
    if (edited != null && context.mounted) {
      Navigator.pop(context, DetailResult(updated: edited));
    }
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete ${item.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      Navigator.pop(context, const DetailResult(deleted: true));
    }
  }

  @override
  Widget build(BuildContext context) {
    final days = daysLeft(item.expiry, DateTime.now());
    final status = statusFor(days);
    return Scaffold(
      appBar: AppBar(title: Text(item.name)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _row('Name', item.name),
            _row('Expiry date', formatDate(item.expiry)),
            _row('Days left', daysText(days)),
            _row('Status', statusLabel(status), color: statusColor(status)),
            _row('Storage location', locationLabel(item.location)),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: () => _edit(context),
                    child: const Text('Edit'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _confirmDelete(context),
                    child: const Text('Delete'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value, {Color? color}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            SizedBox(
              width: 140,
              child: Text(label,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
            Text(value, style: TextStyle(color: color)),
          ],
        ),
      );
}