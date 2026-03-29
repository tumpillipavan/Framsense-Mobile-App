
/// Drug Catalog Item (for Drugs List)
class DrugCatalogItem {
  final int id;
  final String name;
  final String? activeIngredient;
  final String? unit;
  final String? notes;

  DrugCatalogItem({
    required this.id,
    required this.name,
    this.activeIngredient,
    this.unit,
    this.notes,
  });

  factory DrugCatalogItem.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic value) {
      if (value == null) return 0;
      if (value is num) return value.toInt();
      return int.tryParse(value.toString()) ?? 0;
    }

    return DrugCatalogItem(
      id: parseInt(json['id']),
      name: json['name'] as String? ?? 'Unknown Drug',
      activeIngredient: json['active_ingredient'] as String?,
      unit: json['unit'] as String?,
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'active_ingredient': activeIngredient,
      'unit': unit,
      'notes': notes,
    };
  }
}

/// Create Drug Catalog Request
class CreateDrugCatalogItemRequest {
  final String name;
  final String? activeIngredient;
  final String? unit;
  final String? notes;

  CreateDrugCatalogItemRequest({
    required this.name,
    this.activeIngredient,
    this.unit,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'active_ingredient': activeIngredient,
      'unit': unit,
      'notes': notes ?? '',
    };
  }
}
