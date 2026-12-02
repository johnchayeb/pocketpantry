import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'logic.dart';

const _key = 'pantry_items';

Future<List<PantryItem>> loadItems() async {
  final prefs = await SharedPreferences.getInstance();
  final raw = prefs.getString(_key);
  if (raw == null) return [];
  final list = jsonDecode(raw) as List<dynamic>;
  return list
      .map((e) => PantryItem.fromJson(e as Map<String, dynamic>))
      .toList();
}

Future<void> saveItems(List<PantryItem> items) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(
      _key, jsonEncode(items.map((i) => i.toJson()).toList()));
}