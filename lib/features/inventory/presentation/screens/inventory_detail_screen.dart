import 'package:flock_pilot/provider/farm_provider.dart';
import 'package:flock_pilot/provider/inventory_provider.dart';
import 'package:flock_pilot/shared/models/inventory_item_model.dart';
import 'package:flock_pilot/shared/utils/helpers.dart';
import 'package:flock_pilot/shared/utils/numerics.dart';
import 'package:flock_pilot/shared/widgets/notification_alert_card.dart';
import 'package:flock_pilot/shared/widgets/primary_button.dart';
import 'package:flock_pilot/shared/widgets/secondary_button.dart';
import 'package:flock_pilot/shared/widgets/summary_tiles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';

class InventoryDetailScreen extends ConsumerWidget {
  const InventoryDetailScreen({
    required this.itemId,
    this.isArchived = false,
    super.key,
  });
  final String itemId;
  final bool isArchived;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final farm = ref.watch(farmProvider).farm;
    if (farm == null) {
      return const Scaffold(
        body: Center(child: Text('Select a farm to view this item.')),
      );
    }

    final itemAsync = ref.watch(
      inventoryItemProvider((farmId: farm.id, itemId: itemId)),
    );

    return Scaffold(
      body: itemAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.inventory_2_outlined, size: 48),
                const SizedBox(height: 12),
                Text(
                  'Could not load this item',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text('$error', textAlign: TextAlign.center),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () => ref.invalidate(
                    inventoryItemProvider((farmId: farm.id, itemId: itemId)),
                  ),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Try again'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        data: (item) => RefreshIndicator(
          onRefresh: () => ref.refresh(
            inventoryItemProvider((farmId: farm.id, itemId: itemId)).future,
          ),
          child: _InventoryDetailContent(
            item: item,
            farmId: farm.id,
            isArchived: isArchived,
          ),
        ),
      ),
    );
  }
}

class _InventoryDetailContent extends ConsumerWidget {
  const _InventoryDetailContent({
    required this.item,
    required this.farmId,
    required this.isArchived,
  });
  final InventoryItemModel item;
  final String farmId;
  final bool isArchived;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currency = NumberFormat.currency(
      name: 'GHS',
      symbol: 'GH₵',
      decimalDigits: 2,
    );
    final totalExpense = item.expense.fold<double>(
      0,
      (total, expense) => total + expense.amount,
    );
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverAppBar(
          expandedHeight: 260,
          pinned: true,
          elevation: 0,
          flexibleSpace: FlexibleSpaceBar(
            background: _Header(item: item, isArchived: isArchived),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Text(
                'Inventory Overview',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: SummaryTiles(
                      label: 'Current stock',
                      value: item.currentStock == null
                          ? 'Not provided'
                          : '${formatNumber(item.currentStock!)} ${item.unit}',
                      icon: FaIcon(
                        FontAwesomeIcons.warehouse,
                        size: 18,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SummaryTiles(
                      label: 'Reorder level',
                      value: item.reorderLevel == null
                          ? 'Not set'
                          : '${formatNumber(item.reorderLevel!)} ${item.unit}',
                      icon: FaIcon(
                        FontAwesomeIcons.bell,
                        size: 18,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: SummaryTiles(
                      label: 'Cost per unit',
                      value: item.costPerUnit == null
                          ? 'Not set'
                          : currency.format(item.costPerUnit),
                      icon: FaIcon(
                        FontAwesomeIcons.moneyBills,
                        size: 18,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SummaryTiles(
                      label: 'Expenses linked',
                      value: currency.format(totalExpense),
                      icon: FaIcon(
                        FontAwesomeIcons.receipt,
                        size: 18,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _SectionTitle(title: 'Manage item'),
              Row(
                children: [
                  Expanded(
                    child: PrimaryButton(
                      handlePress: () =>
                          _adjustStock(context, ref, item, farmId),
                      icon: const Icon(Icons.tune),
                      label: 'Adjust stock',
                      borderRadius: 40,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SecondaryButton(
                      handlePress: () => _editItem(context, ref, item, farmId),
                      icon: const Icon(Icons.edit_outlined),
                      label: 'Update info',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: SecondaryButton(
                      handlePress: () =>
                          _clearStock(context, ref, item, farmId),
                      icon: const Icon(Icons.remove_circle_outline),
                      label: 'Clear stock',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SecondaryButton(
                      handlePress: () =>
                          _toggleArchive(
                            context,
                            ref,
                            item,
                            farmId,
                            isArchived,
                          ),
                      icon: Icon(
                        isArchived
                            ? Icons.unarchive_outlined
                            : Icons.archive_outlined,
                      ),
                      label: isArchived ? 'Restore item' : 'Archive',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              PrimaryButton(
                handlePress: () => _deleteItem(context, ref, item, farmId),
                icon: const Icon(Icons.delete_outline, color: Colors.white),
                label: 'Delete item',
                bgColor: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 24),
              _SectionTitle(
                title: 'Stock activity',
                count: item.transactions.length,
              ),
              if (item.transactions.isEmpty)
                const _EmptySection(
                  message:
                      'No stock transactions have been recorded for this item.',
                )
              else
                _HistoryCard(
                  children: [
                    for (final transaction in item.transactions.reversed)
                      NotificationAlertCard(
                        icon: _transactionIcon(transaction.type),
                        title: titleCase(
                          transaction.type.toLowerCase().replaceAll('_', ' '),
                        ),
                        isNotification: false,
                        message: transaction.notes?.isNotEmpty == true
                            ? transaction.notes!
                            : 'Stock transaction',
                        amount:
                            '${formatNumber(transaction.quantity)} ${item.unit}',
                        type: 'default',
                      ),
                  ],
                ),
              const SizedBox(height: 24),
              _SectionTitle(
                title: 'Related expenses',
                count: item.expense.length,
              ),
              if (item.expense.isEmpty)
                const _EmptySection(
                  message: 'No expenses are linked to this inventory item.',
                )
              else
                _HistoryCard(
                  children: [
                    for (final expense in item.expense.reversed)
                      NotificationAlertCard(
                        icon: FontAwesomeIcons.receipt,
                        title:
                            '${titleCase(expense.type.toLowerCase())} · ${titleCase(expense.category.toLowerCase())}',
                        message: [
                          if (expense.description?.isNotEmpty == true)
                            expense.description!,
                          DateFormat.yMMMd().format(
                            expense.createdAt.toLocal(),
                          ),
                        ].join(' · '),
                        type: "default",
                        isNotification: false,
                        amount: currency.format(expense.amount),
                      ),
                  ],
                ),
              const SizedBox(height: 24),
              _SectionTitle(title: 'Feed logs', count: item.feedLog.length),
              if (item.feedLog.isEmpty)
                const _EmptySection(
                  message: 'No feed logs are linked to this item.',
                )
              else
                _HistoryCard(
                  children: [
                    for (final log in item.feedLog.reversed)
                      NotificationAlertCard(
                        icon: FontAwesomeIcons.wheatAwn,
                        title: '${formatNumber(log.quantityKg)} kg recorded',
                        message: [
                          if (log.notes?.isNotEmpty == true) log.notes!,
                          if (log.recordedAt != null)
                            DateFormat.yMMMd().format(
                              log.recordedAt!.toLocal(),
                            ),
                        ].join(' · '),
                        type: 'default',
                        isNotification: false,
                        amount: 'Feed',
                      ),
                  ],
                ),
            ]),
          ),
        ),
      ],
    );
  }
}

Future<void> _runItemMutation(
  BuildContext context,
  WidgetRef ref, {
  required String farmId,
  required String itemId,
  required String successMessage,
  required Future<void> Function() mutation,
  bool deleteItem = false,
  bool popAfterMutation = false,
}) async {
  try {
    await mutation();
    ref.invalidate(farmInventoriesProvider(farmId));
    ref.invalidate(archivedInventoriesProvider(farmId));
    if (deleteItem) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(successMessage)));
        Navigator.of(context).pop();
      }
      return;
    }
    ref.invalidate(inventoryItemProvider((farmId: farmId, itemId: itemId)));
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(successMessage)));
      if (popAfterMutation) Navigator.of(context).pop();
    }
  } catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }
}

Future<void> _editItem(
  BuildContext context,
  WidgetRef ref,
  InventoryItemModel item,
  String farmId,
) async {
  final payload = await showDialog<Map<String, dynamic>>(
    context: context,
    builder: (_) => _EditInventoryDialog(item: item),
  );
  if (payload == null || !context.mounted) return;
  await _runItemMutation(
    context,
    ref,
    farmId: farmId,
    itemId: item.id,
    successMessage: 'Inventory item updated',
    mutation: () => ref
        .read(inventoryApiProvider)
        .updateInventoryItem(farmId: farmId, itemId: item.id, payload: payload),
  );
}

Future<void> _adjustStock(
  BuildContext context,
  WidgetRef ref,
  InventoryItemModel item,
  String farmId,
) async {
  final adjustment = await showDialog<({double quantity, String? reason})>(
    context: context,
    builder: (_) => _StockAdjustmentDialog(item: item),
  );
  if (adjustment == null || !context.mounted) return;
  await _runItemMutation(
    context,
    ref,
    farmId: farmId,
    itemId: item.id,
    successMessage: 'Stock level updated',
    mutation: () => ref
        .read(inventoryApiProvider)
        .adjustInventoryStock(
          farmId: farmId,
          itemId: item.id,
          newQuantity: adjustment.quantity,
          reason: adjustment.reason,
        ),
  );
}

Future<void> _clearStock(
  BuildContext context,
  WidgetRef ref,
  InventoryItemModel item,
  String farmId,
) async {
  final reason = await showDialog<String>(
    context: context,
    builder: (_) => _ClearStockDialog(item: item),
  );
  if (reason == null || !context.mounted) return;
  await _runItemMutation(
    context,
    ref,
    farmId: farmId,
    itemId: item.id,
    successMessage: 'Stock cleared',
    mutation: () => ref
        .read(inventoryApiProvider)
        .clearInventoryStock(
          farmId: farmId,
          itemId: item.id,
          reason: reason.isEmpty ? null : reason,
        ),
  );
}

Future<void> _toggleArchive(
  BuildContext context,
  WidgetRef ref,
  InventoryItemModel item,
  String farmId,
  bool isArchived,
) async {
  final restoring = isArchived;
  final confirmed = await _confirmItemAction(
    context,
    title: restoring ? 'Restore item?' : 'Archive item?',
    message: restoring
        ? '${item.name} will return to active inventory.'
        : '${item.name} will be hidden from active inventory. You can restore it later.',
    confirmLabel: restoring ? 'Restore item' : 'Archive item',
  );
  if (!confirmed || !context.mounted) return;
  await _runItemMutation(
    context,
    ref,
    farmId: farmId,
    itemId: item.id,
    successMessage: restoring ? 'Item restored' : 'Item archived',
    popAfterMutation: true,
    mutation: () => restoring
        ? ref
              .read(inventoryApiProvider)
              .restoreInventoryItem(farmId: farmId, itemId: item.id)
        : ref
              .read(inventoryApiProvider)
              .archiveInventoryItem(farmId: farmId, itemId: item.id),
  );
}

Future<void> _deleteItem(
  BuildContext context,
  WidgetRef ref,
  InventoryItemModel item,
  String farmId,
) async {
  final confirmed = await _confirmItemAction(
    context,
    title: 'Delete ${item.name}?',
    message: 'This permanently deletes the item and cannot be undone.',
    confirmLabel: 'Delete item',
    destructive: true,
  );
  if (!confirmed || !context.mounted) return;
  await _runItemMutation(
    context,
    ref,
    farmId: farmId,
    itemId: item.id,
    successMessage: 'Inventory item deleted',
    deleteItem: true,
    mutation: () => ref
        .read(inventoryApiProvider)
        .deleteInventoryItem(farmId: farmId, itemId: item.id),
  );
}

Future<bool> _confirmItemAction(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool destructive = false,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: destructive
                ? FilledButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.error,
                    foregroundColor: Theme.of(context).colorScheme.onError,
                  )
                : null,
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    ) ??
    false;

class _StockAdjustmentDialog extends StatefulWidget {
  const _StockAdjustmentDialog({required this.item});
  final InventoryItemModel item;

  @override
  State<_StockAdjustmentDialog> createState() => _StockAdjustmentDialogState();
}

class _StockAdjustmentDialogState extends State<_StockAdjustmentDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _quantityController;
  late final TextEditingController _reasonController;

  @override
  void initState() {
    super.initState();
    _quantityController = TextEditingController(
      text: widget.item.currentStock?.toString() ?? '',
    );
    _reasonController = TextEditingController();
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Adjust stock'),
    content: Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            controller: _quantityController,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'New stock quantity',
              suffixText: widget.item.unit,
              helperText: 'Enter the new total quantity on hand.',
            ),
            validator: (value) {
              final quantity = double.tryParse(value?.trim() ?? '');
              if (quantity == null || !quantity.isFinite || quantity < 0) {
                return 'Enter a valid quantity of zero or more';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _reasonController,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Reason (optional)',
              alignLabelWithHint: true,
              labelStyle: TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          if (!_formKey.currentState!.validate()) return;
          Navigator.pop(context, (
            quantity: double.parse(_quantityController.text.trim()),
            reason: _reasonController.text.trim().isEmpty
                ? null
                : _reasonController.text.trim(),
          ));
        },
        child: const Text('Save stock'),
      ),
    ],
  );
}

class _ClearStockDialog extends StatefulWidget {
  const _ClearStockDialog({required this.item});
  final InventoryItemModel item;

  @override
  State<_ClearStockDialog> createState() => _ClearStockDialogState();
}

class _ClearStockDialogState extends State<_ClearStockDialog> {
  late final TextEditingController _reasonController;

  @override
  void initState() {
    super.initState();
    _reasonController = TextEditingController();
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Clear stock?'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('This will set ${widget.item.name} stock to zero.'),
        const SizedBox(height: 12),
        TextField(
          controller: _reasonController,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'Reason (optional)',
            alignLabelWithHint: true,
            labelStyle: TextStyle(fontSize: 12),
          ),
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.error,
          foregroundColor: Theme.of(context).colorScheme.onError,
        ),
        onPressed: () => Navigator.pop(context, _reasonController.text.trim()),
        child: const Text('Clear stock'),
      ),
    ],
  );
}

class _EditInventoryDialog extends StatefulWidget {
  const _EditInventoryDialog({required this.item});
  final InventoryItemModel item;

  @override
  State<_EditInventoryDialog> createState() => _EditInventoryDialogState();
}

class _EditInventoryDialogState extends State<_EditInventoryDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _unitController;
  late final TextEditingController _costController;
  late final TextEditingController _reorderController;
  late InventoryCategory _category;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _nameController = TextEditingController(text: item.name);
    _unitController = TextEditingController(text: item.unit);
    _costController = TextEditingController(
      text: item.costPerUnit?.toString() ?? '',
    );
    _reorderController = TextEditingController(
      text: item.reorderLevel?.toString() ?? '',
    );
    _category = item.category;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _unitController.dispose();
    _costController.dispose();
    _reorderController.dispose();
    super.dispose();
  }

  String? _validateOptionalNumber(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final number = double.tryParse(value.trim());
    if (number == null || !number.isFinite || number < 0) {
      return 'Enter a number of zero or more';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Update item information'),
    scrollable: true,
    content: Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Item name'),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Enter an item name'
                : null,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<InventoryCategory>(
            initialValue: _category,
            decoration: const InputDecoration(labelText: 'Category'),
            items: InventoryCategory.values
                .map(
                  (category) => DropdownMenuItem(
                    value: category,
                    child: Text(titleCase(category.name)),
                  ),
                )
                .toList(),
            onChanged: (category) {
              if (category != null) setState(() => _category = category);
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _unitController,
            decoration: const InputDecoration(labelText: 'Unit'),
            validator: (value) =>
                value == null || value.trim().isEmpty ? 'Enter a unit' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _costController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Cost per unit'),
            validator: _validateOptionalNumber,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _reorderController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Reorder level'),
            validator: _validateOptionalNumber,
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          if (!_formKey.currentState!.validate()) return;
          Navigator.pop(context, <String, dynamic>{
            'name': _nameController.text.trim(),
            'category': _category.name.toUpperCase(),
            'unit': _unitController.text.trim(),
            'costPerUnit': double.tryParse(_costController.text.trim()),
            'reorderLevel': double.tryParse(_reorderController.text.trim()),
          });
        },
        child: const Text('Save changes'),
      ),
    ],
  );
}

class _Header extends StatelessWidget {
  const _Header({required this.item, required this.isArchived});
  final InventoryItemModel item;
  final bool isArchived;

  @override
  Widget build(BuildContext context) {
    final stockText = item.currentStock == null
        ? 'Stock level unavailable'
        : '${formatNumber(item.currentStock!)} ${item.unit} in stock';
    final addedText = item.createdAt == null
        ? 'Added date unavailable'
        : 'Added ${DateFormat.yMMMd().format(item.createdAt!.toLocal())}';
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset('assets/images/carousel.png', fit: BoxFit.cover),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.2),
                Colors.black.withValues(alpha: 0.75),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 120, 20, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Row(
                children: [
                  _HeaderBadge(label: titleCase(item.category.name)),
                  const SizedBox(width: 10),
                  _HeaderBadge(label: isArchived ? 'ARCHIVED' : 'ACTIVE'),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                item.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    stockText,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                  Text(
                    addedText,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.78),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HeaderBadge extends StatelessWidget {
  const _HeaderBadge({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(30),
      border: Border.all(color: Colors.white.withValues(alpha: 0.55)),
    ),
    child: Text(
      label,
      style: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.bold,
        fontSize: 12,
      ),
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.count});
  final String title;
  final int? count;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        if (count != null) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: Theme.of(context).dividerColor.withValues(alpha: .45),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$count',
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ),
        ],
      ],
    ),
  );
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 0; i < children.length; i++) ...[
        if (i > 0) const SizedBox(height: 10),
        children[i],
      ],
    ],
  );
}

class _EmptySection extends StatelessWidget {
  const _EmptySection({required this.message});
  final String message;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: Theme.of(context).dividerColor),
    ),
    child: Text(message, style: Theme.of(context).textTheme.bodyMedium),
  );
}

FaIconData _transactionIcon(String type) => switch (type.toUpperCase()) {
  'PURCHASE' || 'RESTOCK' || 'ADDITION' => FontAwesomeIcons.circlePlus,
  'CONSUMPTION' || 'USAGE' || 'REMOVAL' => FontAwesomeIcons.circleMinus,
  _ => FontAwesomeIcons.rightLeft,
};
