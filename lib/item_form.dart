import 'package:flutter/material.dart';
import 'logic.dart';
import 'ui_helpers.dart';

class ItemFormScreen extends StatefulWidget {
  final PantryItem? existing;
  const ItemFormScreen({super.key, this.existing});

  @override
  State<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends State<ItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  DateTime? _expiry;
  StorageLocation? _location;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.existing?.name ?? '');
    _expiry = widget.existing?.expiry;
    _location = widget.existing?.location;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      PantryItem(
        id: widget.existing?.id ??
            DateTime.now().microsecondsSinceEpoch.toString(),
        name: _name.text.trim(),
        expiry: _expiry!,
        location: _location!,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit item' : 'Add item')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  final value = (v ?? '').trim();
                  if (value.isEmpty) return 'Name is required';
                  if (value.length > 40) {
                    return 'Name must be at most 40 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              FormField<DateTime>(
                initialValue: _expiry,
                validator: (v) {
                  if (_expiry == null) return 'Please choose an expiry date';
                  if (!_isEdit && daysLeft(_expiry!, now) < 0) {
                    return 'Expiry date cannot be in the past';
                  }
                  return null;
                },
                builder: (state) => InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _expiry ?? now,
                      firstDate: _isEdit ? DateTime(2020) : now,
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) {
                      setState(() => _expiry = picked);
                      state.didChange(picked);
                    }
                  },
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'Expiry date',
                      border: const OutlineInputBorder(),
                      errorText: state.errorText,
                      suffixIcon: const Icon(Icons.calendar_today),
                    ),
                    child: Text(
                      _expiry == null ? 'Tap to choose' : formatDate(_expiry!),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<StorageLocation>(
                initialValue: _location,
                decoration: const InputDecoration(
                  labelText: 'Storage location',
                  border: OutlineInputBorder(),
                ),
                items: StorageLocation.values
                    .map((l) => DropdownMenuItem(
                          value: l,
                          child: Text(locationLabel(l)),
                        ))
                    .toList(),
                onChanged: (l) => setState(() => _location = l),
                validator: (l) =>
                    l == null ? 'Please choose a storage location' : null,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _save,
                  child: const Text('Save'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}