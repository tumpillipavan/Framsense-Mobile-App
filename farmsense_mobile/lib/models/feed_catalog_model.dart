
/// Feed Catalog Item (for Feeds List)
class FeedCatalogItem {
  final int id;
  final String name;
  final double? costPerKg;
  final String? notes;
  
  FeedCatalogItem({
    required this.id,
    required this.name,
    this.costPerKg,
    this.notes,
  });

  factory FeedCatalogItem.fromJson(Map<String, dynamic> json) {
    int parsedId;
    if (json['id'] is int) {
      parsedId = json['id'];
    } else if (json['id'] is String) {
      parsedId = int.tryParse(json['id']) ?? 0;
    } else {
      parsedId = 0;
    }

    double? parsedCost;
    if (json['cost_per_kg'] != null) {
      if (json['cost_per_kg'] is num) {
        parsedCost = (json['cost_per_kg'] as num).toDouble();
      } else if (json['cost_per_kg'] is String) {
        parsedCost = double.tryParse(json['cost_per_kg']);
      }
    }

    return FeedCatalogItem(
      id: parsedId,
      name: json['name'] as String? ?? 'Unknown Feed',
      costPerKg: parsedCost,
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'cost_per_kg': costPerKg,
      'notes': notes,
    };
  }
}

/// Create Feed Catalog Request
class CreateFeedCatalogItemRequest {
  final String name;
  final double? costPerKg;
  final String? notes;

  CreateFeedCatalogItemRequest({
    required this.name,
    this.costPerKg,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'cost_per_kg': costPerKg,
      'notes': notes ?? '',
    };
  }
}
