import 'package:flock_pilot/core/router/route_names.dart';
import 'package:flock_pilot/features/inventory/presentation/widgets/inventory_heading_card.dart';
import 'package:flock_pilot/provider/farm_provider.dart';
import 'package:flock_pilot/provider/inventory_provider.dart';
import 'package:flock_pilot/shared/models/inventory_item_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class InventoryScreen extends ConsumerStatefulWidget {
  const InventoryScreen({super.key});

  @override
  ConsumerState<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends ConsumerState<InventoryScreen> {
  final _searchController = TextEditingController();
  InventoryCategory? _category;
  bool _showArchived = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final farm = ref.watch(farmProvider).farm;
    if (farm == null) {
      return const Scaffold(
        body: Center(child: Text('Select a farm to view inventory.')),
      );
    }

    final inventoryAsync = ref.watch(farmInventoriesProvider(farm.id));

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(farmInventoriesProvider(farm.id).future),
          child: inventoryAsync.when(
            loading: () => ListView(
              physics: AlwaysScrollableScrollPhysics(),
              children: [
                SizedBox(height: 280),
                Center(child: CircularProgressIndicator()),
              ],
            ),
            error: (error, _) => ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(24),
              children: [
                const SizedBox(height: 140),
                const Icon(Icons.inventory_2_outlined, size: 48),
                const SizedBox(height: 12),
                Text(
                  'Could not load inventory',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text('$error', textAlign: TextAlign.center),
                const SizedBox(height: 16),
                Center(
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        ref.invalidate(farmInventoriesProvider(farm.id)),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Try again'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            data: (items) {
              final query = _searchController.text.trim().toLowerCase();
              final visible = items.where((item) {
                if (!_showArchived && item.isArchived) return false;
                if (_showArchived && !item.isArchived) return false;
                if (_category != null && item.category != _category) {
                  return false;
                }
                return query.isEmpty ||
                    item.name.toLowerCase().contains(query) ||
                    item.category.name.contains(query);
              }).toList();
              final lowStockCount = items
                  .where((item) => !item.isArchived && _isLowStock(item))
                  .length;
              final activeCount = items
                  .where((item) => !item.isArchived)
                  .length;
              final archivedCount = items
                  .where((item) => item.isArchived)
                  .length;

              return CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                    sliver: SliverList.list(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Inventory',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.headlineLarge,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    farm.name,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        InventoryHeadingCard(
                          activeCount: activeCount,
                          archivedCount: archivedCount,
                          lowStockCount: lowStockCount,
                        ),
                        const SizedBox(height: 18),
                        TextField(
                          controller: _searchController,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            hintText: 'Search name or category',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: _searchController.text.isEmpty
                                ? null
                                : IconButton(
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() {});
                                    },
                                    icon: const Icon(Icons.close),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 42,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: [
                              FilterChip(
                                label: const Text('All categories'),
                                selected: _category == null,
                                onSelected: (_) =>
                                    setState(() => _category = null),
                              ),
                              ...InventoryCategory.values
                                  .where((c) => c != InventoryCategory.other)
                                  .map(
                                    (category) => Padding(
                                      padding: const EdgeInsets.only(left: 8),
                                      child: FilterChip(
                                        label: Text(_titleCase(category.name)),
                                        selected: _category == category,
                                        onSelected: (_) => setState(
                                          () =>
                                              _category = _category == category
                                              ? null
                                              : category,
                                        ),
                                      ),
                                    ),
                                  ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Text(
                              _showArchived ? 'Archived' : 'Stock items',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const Spacer(),
                            TextButton.icon(
                              onPressed: () => setState(
                                () => _showArchived = !_showArchived,
                              ),
                              icon: Icon(
                                _showArchived
                                    ? Icons.inventory_2_outlined
                                    : Icons.archive_outlined,
                                size: 18,
                              ),
                              label: Text(
                                _showArchived ? 'Show active' : 'Archived',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (visible.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _EmptyInventory(
                        archived: _showArchived,
                        hasItems: items.isNotEmpty,
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                      sliver: SliverList.separated(
                        itemCount: visible.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) => _InventoryCard(
                          item: visible[index],
                          onTap: () => context.push(
                            RouteNames.inventoryDetails.replaceFirst(
                              ':itemId',
                              visible[index].id,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

bool _isLowStock(InventoryModel item) =>
    item.currentStock != null &&
    item.reorderLevel != null &&
    item.currentStock! <= item.reorderLevel!;

String _titleCase(String value) => value[0].toUpperCase() + value.substring(1);

class _InventoryCard extends StatelessWidget {
  const _InventoryCard({required this.item, required this.onTap});
  final InventoryModel item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final low = _isLowStock(item);
    final unknown = item.currentStock == null;
    final color = low
        ? Theme.of(context).colorScheme.error
        : Theme.of(context).colorScheme.primary;
    final status = item.isArchived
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
                    child: Icon(_categoryIcon(item.category), color: color),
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
                          '${_titleCase(item.category.name)} · ${item.unit}',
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
                    child: _Metric(
                      label: 'Current stock',
                      value: item.currentStock == null
                          ? 'Not provided'
                          : '${_formatNumber(item.currentStock!)} ${item.unit}',
                    ),
                  ),
                  Expanded(
                    child: _Metric(
                      label: 'Reorder level',
                      value: item.reorderLevel == null
                          ? 'Not set'
                          : '${_formatNumber(item.reorderLevel!)} ${item.unit}',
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

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: Theme.of(context).textTheme.bodySmall),
      const SizedBox(height: 4),
      Text(
        value,
        style: Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
    ],
  );
}

class _EmptyInventory extends StatelessWidget {
  const _EmptyInventory({required this.archived, required this.hasItems});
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

IconData _categoryIcon(InventoryCategory category) => switch (category) {
  InventoryCategory.feed => Icons.grass,
  InventoryCategory.eggs => Icons.egg_alt_outlined,
  InventoryCategory.medication => Icons.medical_services_outlined,
  InventoryCategory.crate => Icons.inventory_2_outlined,
  InventoryCategory.equipment => Icons.handyman_outlined,
  InventoryCategory.supplement => Icons.science_outlined,
  InventoryCategory.other => Icons.category_outlined,
};

String _formatNumber(double value) => value == value.roundToDouble()
    ? value.toStringAsFixed(0)
    : value.toStringAsFixed(2);
