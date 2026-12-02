import 'package:flutter/material.dart';
import 'logic.dart';

Color statusColor(Status s) => switch (s) {
      Status.expired => Colors.red,
      Status.soon => Colors.orange,
      Status.ok => Colors.green,
    };

String formatDate(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';