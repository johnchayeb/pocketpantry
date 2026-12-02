import 'dart:convert';
import 'package:http/http.dart' as http;

enum LookupStatus { found, notFound, noConnection }

class LookupResult {
  final LookupStatus status;
  final String? name;
  const LookupResult(this.status, [this.name]);
}

Future<LookupResult> lookupBarcode(String barcode) async {
  try {
    final uri = Uri.parse(
        'https://world.openfoodfacts.org/api/v2/product/$barcode.json?fields=product_name');
    final response = await http.get(uri).timeout(const Duration(seconds: 10));
    if (response.statusCode >= 500) {
      return const LookupResult(LookupStatus.noConnection);
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final product = data['product'];
    final name = product is Map ? product['product_name'] as String? : null;
    if (data['status'] == 1 && name != null && name.trim().isNotEmpty) {
      return LookupResult(LookupStatus.found, name.trim());
    }
    return const LookupResult(LookupStatus.notFound);
  } catch (_) {
    // No internet, timeout or unreadable answer.
    return const LookupResult(LookupStatus.noConnection);
  }
}