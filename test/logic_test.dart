import 'package:flutter_test/flutter_test.dart';
import 'package:pocketpantry/logic.dart';

void main() {
  test('status: -1 is expired', () => expect(statusFor(-1), Status.expired));
  test('status: 0 is soon', () => expect(statusFor(0), Status.soon));
  test('status: threshold (3) is soon', () => expect(statusFor(3), Status.soon));
  test('status: threshold + 1 (4) is ok', () => expect(statusFor(4), Status.ok));

  test('daysLeft ignores time of day', () {
    final today = DateTime(2026, 12, 2, 23, 59);
    expect(daysLeft(DateTime(2026, 12, 3, 0, 1), today), 1);
  });

  test('sort: A-Z by name', () {
    final today = DateTime(2026, 12, 2);
    final items = [
      PantryItem(id: '1', name: 'Milk', expiry: DateTime(2026, 12, 5), location: StorageLocation.fridge),
      PantryItem(id: '2', name: 'Apple', expiry: DateTime(2026, 12, 9), location: StorageLocation.pantry),
    ];
    expect(sortItems(items, today).map((i) => i.name), ['Apple', 'Milk']);
  });

  test('sort: same name -> fewest days left first', () {
    final today = DateTime(2026, 12, 2);
    final items = [
      PantryItem(id: 'late', name: 'Milk', expiry: DateTime(2026, 12, 20), location: StorageLocation.fridge),
      PantryItem(id: 'soon', name: 'Milk', expiry: DateTime(2026, 12, 4), location: StorageLocation.fridge),
    ];
    expect(sortItems(items, today).map((i) => i.id), ['soon', 'late']);
  });
}