import 'package:flutter/material.dart';

class EmptyInventory extends StatelessWidget {
  const EmptyInventory({
    required this.archived,
    required this.hasItems,
    super.key,
  });
  final bool archived;
  final bool hasItems;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            archived ? Icons.archive_outlined : Icons.inventory_2_outlined,
            size: 52,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 12),
          Text(
            hasItems
                ? 'No matching items'
                : archived
                ? 'Nothing archived'
                : 'Your inventory is empty',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            hasItems
                ? 'Try another search or category.'
                : 'Inventory items added to this farm will appear here.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}
