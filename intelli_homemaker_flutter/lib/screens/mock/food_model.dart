// import 'package:flutter/material.dart';

class Food {
  final String id;
  final String name;
  final String category;
  final double quantity;
  final String unit;
  final DateTime expires;
  final String? imageUrl;

  Food({
    required this.id,
    required this.name,
    required this.category,
    required this.quantity,
    required this.unit,
    required this.expires,
    this.imageUrl,
  });

  int get daysUntilExpires {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final expiration = DateTime(expires.year, expires.month, expires.day);
    return expiration.difference(today).inDays;
  }
}
