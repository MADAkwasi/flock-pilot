class FeedLogModel {
  final String? id;
  final String? flockId;
  final String? inventoryItemId;
  final double quantityKg;
  final String? notes;
  final DateTime? recordedAt;

  FeedLogModel({
    this.id,
    this.flockId,
    this.inventoryItemId,
    required this.quantityKg,
    this.recordedAt,
    this.notes,
  });

  factory FeedLogModel.fromJson(Map<String, dynamic> json) {
    return FeedLogModel(
      id: json['id']?.toString(),
      flockId: (json['flockId'] ?? json['flock_id'])?.toString(),
      inventoryItemId:
          (json['inventoryItemId'] ?? json['inventory_item_id'])?.toString(),
      quantityKg: ((json['quantityKg'] ?? json['quantity_kg'] ?? 0) as num)
          .toDouble(),
      notes: (json['notes'] ?? json['note'])?.toString(),
      recordedAt: DateTime.tryParse(
        (json['recordedAt'] ?? json['recorded_at'] ?? '').toString(),
      ),
    );
  }
}
