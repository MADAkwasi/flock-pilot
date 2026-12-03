import 'package:flock_pilot/shared/models/expense_model.dart';
import 'package:flock_pilot/shared/models/feed_log_model.dart';

enum InventoryCategory {
  feed,
  eggs,
  medication,
  crate,
  equipment,
  supplement,
  other,
}

InventoryCategory _parseInventoryCategory(dynamic value) {
  final categoryName = value?.toString().trim().toLowerCase();
  return InventoryCategory.values.firstWhere(
    (category) => category.name == categoryName,
    orElse: () => InventoryCategory.other,
  );
}

class InventoryModel {
  final String id;
  final String? farmId;
  final String name;
  final InventoryCategory category;
  final String unit;
  final double? reorderLevel;
  final double? costPerUnit;
  final double? currentStock;
  final bool isArchived;

  InventoryModel({
    required this.id,
    this.farmId,
    required this.name,
    required this.category,
    required this.unit,
    this.reorderLevel,
    this.costPerUnit,
    this.currentStock,
    this.isArchived = false,
  });

  factory InventoryModel.fromJson(Map<String, dynamic> json) {
    return InventoryModel(
      id: json['id'],
      farmId: json['farmId'],
      name: json['name'],
      category: _parseInventoryCategory(json['category']),
      unit: json['unit'],
      reorderLevel: (json['reorderLevel'] as num?)?.toDouble(),
      costPerUnit: (json['costPerUnit'] as num?)?.toDouble(),
      currentStock: _readStock(json),
      isArchived: json['isArchived'] == true || json['status'] == 'ARCHIVED',
    );
  }
}

class InventoryItemModel extends InventoryModel {
  final DateTime? createdAt;
  final List<FeedLogModel> feedLog;
  final List<ExpenseModel> expense;
  final List<InventoryTransactionModel> transactions;

  InventoryItemModel({
    required super.id,
    super.farmId,
    required super.name,
    required super.category,
    required super.unit,
    super.reorderLevel,
    super.costPerUnit,
    super.currentStock,
    super.isArchived,
    this.createdAt,
    this.feedLog = const [],
    this.expense = const [],
    this.transactions = const [],
  });

  factory InventoryItemModel.fromJson(Map<String, dynamic> json) {
    return InventoryItemModel(
      id: json['id'],
      farmId: json['farmId'],
      name: json['name'],
      category: _parseInventoryCategory(json['category']),
      unit: json['unit'],
      reorderLevel: (json['reorderLevel'] as num?)?.toDouble(),
      costPerUnit: (json['costPerUnit'] as num?)?.toDouble(),
      currentStock: _readStock(json),
      isArchived: json['isArchived'] == true || json['status'] == 'ARCHIVED',
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt']),
      feedLog: (json['feedLog'] as List? ?? [])
          .map((entry) => FeedLogModel.fromJson(entry))
          .toList(),
      expense: (json['expense'] as List? ?? [])
          .map((entry) => ExpenseModel.fromJson(entry))
          .toList(),
      transactions: (json['transactions'] as List? ?? [])
          .map((entry) => InventoryTransactionModel.fromJson(entry))
          .toList(),
    );
  }
}

double? _readStock(Map<String, dynamic> json) {
  final value =
      json['currentStock'] ??
      json['quantityOnHand'] ??
      json['availableQuantity'] ??
      json['stockQuantity'] ??
      json['stock'] ??
      json['quantity'];
  return (value as num?)?.toDouble();
}

class InventoryTransactionModel {
  final String type;
  final double quantity;
  final String? notes;

  const InventoryTransactionModel({
    required this.type,
    required this.quantity,
    this.notes,
  });

  factory InventoryTransactionModel.fromJson(Map<String, dynamic> json) {
    return InventoryTransactionModel(
      type: json['type'],
      quantity: (json['quantity'] as num).toDouble(),
      notes: json['notes'],
    );
  }
}
