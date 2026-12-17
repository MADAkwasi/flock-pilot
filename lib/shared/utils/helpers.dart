import 'package:flock_pilot/shared/models/inventory_item_model.dart';
import 'package:flutter/material.dart';

bool isLowStock(InventoryModel item) =>
    item.currentStock != null &&
    item.reorderLevel != null &&
    item.currentStock! <= item.reorderLevel!;

String titleCase(String value) => value[0].toUpperCase() + value.substring(1);

IconData categoryIcon(InventoryCategory category) => switch (category) {
  InventoryCategory.feed => Icons.grass,
  InventoryCategory.eggs => Icons.egg_alt_outlined,
  InventoryCategory.medication => Icons.medical_services_outlined,
  InventoryCategory.crate => Icons.inventory_2_outlined,
  InventoryCategory.equipment => Icons.handyman_outlined,
  InventoryCategory.supplement => Icons.science_outlined,
  InventoryCategory.other => Icons.category_outlined,
};
