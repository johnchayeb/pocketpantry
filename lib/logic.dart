const int soonThreshold = 3;

enum Status { expired, soon, ok }

enum StorageLocation { fridge, freezer, pantry }

class PantryItem {
  final String id;
  final String name;
  final DateTime expiry;
  final StorageLocation location;

  const PantryItem({
    required this.id,
    required this.name,
    required this.expiry,
    required this.location,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'expiry': expiry.toIso8601String(),
        'location': location.name,
      };

  factory PantryItem.fromJson(Map<String, dynamic> json) => PantryItem(
        id: json['id'] as String,
        name: json['name'] as String,
        expiry: DateTime.parse(json['expiry'] as String),
        location: StorageLocation.values.byName(json['location'] as String),
      );
}

/// Calendar days between today and expiry (time of day ignored).
/// UTC is used so daylight-saving changes can't produce off-by-one errors.
int daysLeft(DateTime expiry, DateTime today) {
  final e = DateTime.utc(expiry.year, expiry.month, expiry.day);
  final t = DateTime.utc(today.year, today.month, today.day);
  return e.difference(t).inDays;
}

Status statusFor(int days) {
  if (days < 0) return Status.expired;
  if (days <= soonThreshold) return Status.soon;
  return Status.ok;
}

/// Rule B: by name A-Z; same name -> fewest days left first.
List<PantryItem> sortItems(List<PantryItem> items, DateTime today) {
  final list = [...items];
  list.sort((a, b) {
    final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
    if (byName != 0) return byName;
    return daysLeft(a.expiry, today).compareTo(daysLeft(b.expiry, today));
  });
  return list;
}
String statusLabel(Status s) => switch (s) {
      Status.expired => 'Expired',
      Status.soon => 'Soon',
      Status.ok => 'OK',
    };

String locationLabel(StorageLocation l) => switch (l) {
      StorageLocation.fridge => 'Fridge',
      StorageLocation.freezer => 'Freezer',
      StorageLocation.pantry => 'Pantry',
    };

/// "in 3 days", "today", "2 days ago"
String daysText(int days) {
  if (days == 0) return 'today';
  if (days == 1) return 'in 1 day';
  if (days > 1) return 'in $days days';
  if (days == -1) return '1 day ago';
  return '${-days} days ago';
}