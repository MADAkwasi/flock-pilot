import 'package:flock_pilot/core/router/route_names.dart';
import 'package:flock_pilot/features/inventory/presentation/widgets/empty_inventory.dart';
import 'package:flock_pilot/features/inventory/presentation/widgets/inventory_card.dart';
import 'package:flock_pilot/features/inventory/presentation/widgets/inventory_heading_card.dart';
import 'package:flock_pilot/provider/farm_provider.dart';
import 'package:flock_pilot/provider/inventory_provider.dart';
import 'package:flock_pilot/shared/models/inventory_item_model.dart';
import 'package:flock_pilot/shared/utils/helpers.dart';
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

    final activeInventoriesAsync = ref.watch(farmInventoriesProvider(farm.id));
    final archivedInventoriesAsync = ref.watch(
      archivedInventoriesProvider(farm.id),
    );
    final inventoryAsync = _showArchived
        ? archivedInventoriesAsync
        : activeInventoriesAsync;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await Future.wait([
              ref.refresh(farmInventoriesProvider(farm.id).future),
              ref.refresh(archivedInventoriesProvider(farm.id).future),
            ]);
          },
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
                if (_category != null && item.category != _category) {
                  return false;
                }
                return query.isEmpty ||
                    item.name.toLowerCase().contains(query) ||
                    item.category.name.contains(query);
              }).toList();
              final activeItems = activeInventoriesAsync.asData?.value ??
                  (_showArchived ? const <InventoryModel>[] : items);
              final archivedItems = archivedInventoriesAsync.asData?.value ??
                  (_showArchived ? items : const <InventoryModel>[]);
              final lowStockCount = activeItems.where(isLowStock).length;
              final activeCount = activeItems.length;
              final archivedCount = archivedItems.length;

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
                                checkmarkColor: Theme.of(
                                  context,
                                ).primaryTextTheme.bodyMedium?.color,
                                labelStyle: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color: _category == null
                                          ? Theme.of(
                                              context,
                                            ).primaryTextTheme.bodyMedium?.color
                                          : Theme.of(
                                              context,
                                            ).textTheme.bodySmall?.color,
                                    ),
                                selectedColor: Theme.of(
                                  context,
                                ).colorScheme.primary,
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
                                        label: Text(titleCase(category.name)),
                                        selected: _category == category,
                                        onSelected: (_) => setState(
                                          () =>
                                              _category = _category == category
                                              ? null
                                              : category,
                                        ),
                                        selectedColor: Theme.of(
                                          context,
                                        ).colorScheme.primary,
                                        checkmarkColor: Theme.of(
                                          context,
                                        ).primaryTextTheme.bodyMedium?.color,
                                        labelStyle: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              color: _category == category
                                                  ? Theme.of(context)
                                                        .primaryTextTheme
                                                        .bodyMedium
                                                        ?.color
                                                  : Theme.of(context)
                                                        .textTheme
                                                        .bodySmall
                                                        ?.color,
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
                      child: EmptyInventory(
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
                        itemBuilder: (context, index) => InventoryCard(
                          item: visible[index],
                          isArchived: _showArchived,
                          onTap: () => context.push(
                            RouteNames.inventoryDetails.replaceFirst(
                              ':itemId',
                              visible[index].id,
                            ),
                            extra: {'isArchived': _showArchived},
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
