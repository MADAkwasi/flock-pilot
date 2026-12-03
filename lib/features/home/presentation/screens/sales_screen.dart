import 'package:flock_pilot/provider/farm_provider.dart';
import 'package:flock_pilot/provider/sales_provider.dart';
import 'package:flock_pilot/shared/utils/toast.dart';
import 'package:flock_pilot/shared/widgets/form_input_text_field.dart';
import 'package:flock_pilot/shared/widgets/primary_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class SalesScreen extends ConsumerStatefulWidget {
  const SalesScreen({super.key});

  @override
  ConsumerState<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends ConsumerState<SalesScreen> {
  final amountController = TextEditingController();
  final quantityController = TextEditingController();
  final descriptionController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final selectedFlock = ValueNotifier<String?>(null);

  @override
  void dispose() {
    amountController.dispose();
    quantityController.dispose();
    descriptionController.dispose();
    selectedFlock.dispose();
    super.dispose();
  }

  Map<String, dynamic> _buildPayload() {
    final payload = <String, dynamic>{
      'type': 'EGG_SALE',
      'quantity': double.tryParse(quantityController.text) ?? 0,
      'unitPrice': double.tryParse(amountController.text) ?? 0,
      'totalAmount': (double.tryParse(amountController.text) ?? 0) *
          (double.tryParse(quantityController.text) ?? 0),
    };

    final description = descriptionController.text.trim();
    if (description.isNotEmpty) {
      payload['description'] = description;
    }

    if (selectedFlock.value != null && selectedFlock.value!.isNotEmpty) {
      payload['flockId'] = selectedFlock.value;
    }

    return payload;
  }

  void _resetForm() {
    amountController.clear();
    quantityController.clear();
    descriptionController.clear();
    selectedFlock.value = null;
  }

  @override
  Widget build(BuildContext context) {
    final farm = ref.watch(farmProvider).farm;
    final sales = farm?.sales ?? const <dynamic>[];
    final totalSales = sales.fold<double>(
      0,
      (sum, sale) => sum + (sale.totalAmount),
    );
    final flocks = farm?.flocks ?? const <dynamic>[];
    final saleState = ref.watch(salesControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Sales')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: Colors.green.withValues(alpha: 0.1),
                ),
                child: Text(
                  'Total Sales: GHS ${totalSales.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              const SizedBox(height: 20),
              if (flocks.isNotEmpty)
                ValueListenableBuilder<String?>(
                  valueListenable: selectedFlock,
                  builder: (_, value, _) {
                    return DropdownButtonFormField<String>(
                      initialValue: value,
                      decoration: InputDecoration(
                        labelText: 'Select flock',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: flocks
                          .map(
                            (flock) => DropdownMenuItem<String>(
                              value: flock.id,
                              child: Text(flock.name),
                            ),
                          )
                          .toList(),
                      onChanged: (selected) => selectedFlock.value = selected,
                    );
                  },
                ),
              if (flocks.isNotEmpty) const SizedBox(height: 16),
              FormInputTextField(
                label: 'Quantity sold',
                controller: quantityController,
                inputType: TextInputType.number,
                icon: const FaIcon(FontAwesomeIcons.weightScale),
                validator: (value) {
                  if ((double.tryParse(value ?? '') ?? 0) <= 0) {
                    return 'Please enter a valid quantity';
                  }
                  return null;
                },
              ),
              FormInputTextField(
                label: 'Unit price',
                controller: amountController,
                inputType: TextInputType.number,
                icon: const FaIcon(FontAwesomeIcons.moneyBillWave),
                validator: (value) {
                  if ((double.tryParse(value ?? '') ?? 0) <= 0) {
                    return 'Please enter a valid unit price';
                  }
                  return null;
                },
              ),
              FormInputTextField(
                label: 'Description',
                placeholder: 'Optional notes about this sale',
                controller: descriptionController,
                maxLines: 4,
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: 'Record Sale',
                isLoading: saleState.isLoading,
                handlePress: () async {
                  if (!_formKey.currentState!.validate()) return;

                  try {
                    await ref
                        .read(salesControllerProvider.notifier)
                        .createSale(_buildPayload());

                    if (!context.mounted) return;

                    ToastUtils.success(context, 'Sale recorded successfully');
                    _resetForm();
                  } catch (e) {
                    if (!context.mounted) return;
                    ToastUtils.error(context, e.toString());
                  }
                },
              ),
              const SizedBox(height: 30),
              Text(
                'Sales History',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              if (sales.isEmpty)
                const Text('No sales recorded yet.')
              else
                ...sales.map((sale) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: Theme.of(context).colorScheme.surface,
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.green.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: const FaIcon(
                            FontAwesomeIcons.arrowTrendUp,
                            color: Colors.green,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'GHS ${sale.totalAmount.toStringAsFixed(2)}',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                sale.description ?? 'Egg sales',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        Text(
                          sale.type,
                          style: const TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }
}
