/// Feed model
class Feed {
  final int id;
  final int livestockId;
  final String feedType;
  final int? feedId; // Optional reference to FeedType catalog if used
  final double quantityKg; // Changed from quantity to quantity_kg
  final double? pricePerKg; // Added
  final DateTime date;
  final String? notes; // Kept as it might be useful, though not in TS explicitly (check TS again)
  // TS: id, livestock, feed_type, feed?, quantity_kg, price_per_kg?, date. No notes?
  // User TS says: id, livestock, feed_type, feed?, quantity_kg, price_per_kg?, date. 
  // Notes is NOT in TS. I will keep it optional but mapping might fail if not in backend.
  // Actually, I should probably remove notes if I want to be strict, or keep it if I know backend ignores extras.
  // Let's keep it for now but mapped to 'notes' if it exists.

  final DateTime? createdAt; // Not in TS, making optional/nullable

  Feed({
    required this.id,
    required this.livestockId,
    required this.feedType,
    this.feedId,
    required this.quantityKg,
    this.pricePerKg,
    required this.date,
    this.notes,
    this.createdAt,
  });

  factory Feed.fromJson(Map<String, dynamic> json) {
    double parseDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is num) return value.toDouble();
      return double.tryParse(value.toString()) ?? 0.0;
    }

    int parseInt(dynamic value) {
      if (value == null) return 0;
      if (value is num) return value.toInt();
      return int.tryParse(value.toString()) ?? 0;
    }

    return Feed(
      id: parseInt(json['id']),
      livestockId: parseInt(json['livestock']),
      feedType: json['feed_type'] as String? ?? '',
      feedId: json['feed'] as int?,
      quantityKg: parseDouble(json['quantity_kg']),
      pricePerKg: parseDouble(json['price_per_kg']),
      date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
      notes: json['notes'] as String?,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'livestock': livestockId,
      'feed_type': feedType,
      if (feedId != null) 'feed': feedId,
      'quantity_kg': quantityKg,
      if (pricePerKg != null) 'price_per_kg': pricePerKg,
      'date': date.toIso8601String().split('T')[0],
      // 'notes': notes, // Backend FeedRecord does not support notes
    };
  }
}

/// Create Feed request
/// Create Feed request
class CreateFeedRequest {
  final int livestockId;
  final String feedType;
  final int? feedId;
  final double quantityKg;
  final double? pricePerKg; // Added
  final DateTime date;
  final String? notes;

  CreateFeedRequest({
    required this.livestockId,
    required this.feedType,
    this.feedId,
    required this.quantityKg,
    this.pricePerKg,
    required this.date,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'livestock': livestockId, // TS uses 'livestock'
      'feed_type': feedType,
      if (feedId != null) 'feed': feedId,
      'quantity_kg': quantityKg,
      if (pricePerKg != null) 'price_per_kg': pricePerKg,
      'date': date.toIso8601String().split('T')[0],
      // 'notes': notes, // Backend FeedRecord does not support notes
    };
  }
}

/// Feed types
class FeedTypes {
  static const List<String> types = [
    'Grass',
    'Hay',
    'Grain',
    'Silage',
    'Concentrate',
    'Supplement',
    'Custom',
  ];
}
