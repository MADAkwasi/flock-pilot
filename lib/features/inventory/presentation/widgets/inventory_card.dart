import 'package:flock_pilot/shared/models/inventory_item_model.dart';
import 'package:flock_pilot/shared/utils/helpers.dart';
import 'package:flock_pilot/shared/utils/numerics.dart';
import 'package:flock_pilot/shared/widgets/metric.dart';
import 'package:flutter/material.dart';

class InventoryCard extends StatelessWidget {
  const InventoryCard({
    required this.item,
    required this.onTap,
    this.isArchived = false,
    super.key,
  });
  final InventoryModel item;
  final VoidCallback onTap;
  final bool isArchived;

  @override
  Widget build(BuildContext context) {
    final low = isLowStock(item);
    final unknown = item.currentStock == null;
    final color = low
        ? Theme.of(context).colorScheme.error
        : Theme.of(context).colorScheme.primary;
    final status = isArchived
        ? 'Archived'
        : low
        ? 'Reorder'
        : unknown
        ? 'Stock unknown'
        : 'In stock';
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: Theme.of(context).dividerColor),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: .10),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(categoryIcon(item.category), color: color),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.name,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${titleCase(item.category.name)} · ${item.unit}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Metric(
                      label: 'Current stock',
                      value: item.currentStock == null
                          ? 'Not provided'
                          : '${formatNumber(item.currentStock!)} ${item.unit}',
                    ),
                  ),
                  Expanded(
                    child: Metric(
                      label: 'Reorder level',
                      value: item.reorderLevel == null
                          ? 'Not set'
                          : '${formatNumber(item.reorderLevel!)} ${item.unit}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    low
                        ? Icons.warning_amber_rounded
                        : unknown
                        ? Icons.help_outline
                        : Icons.check_circle_outline,
                    size: 16,
                    color: low
                        ? Theme.of(context).colorScheme.error
                        : Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    status,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: low ? Theme.of(context).colorScheme.error : null,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'View details',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
