import 'package:flock_pilot/core/router/route_names.dart';
import 'package:flock_pilot/provider/batch_provider.dart';
import 'package:flock_pilot/provider/farm_provider.dart';
import 'package:flock_pilot/shared/widgets/dropdown_field.dart';
import 'package:flock_pilot/shared/widgets/form_input_text_field.dart';
import 'package:flock_pilot/shared/widgets/primary_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class CreateBatchScreen extends ConsumerStatefulWidget {
  const CreateBatchScreen({this.isOnboarding = false, super.key});
  final bool isOnboarding;

  @override
  ConsumerState<CreateBatchScreen> createState() => _CreateBatchScreenState();
}

class _CreateBatchScreenState extends ConsumerState<CreateBatchScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _breedController = TextEditingController();
  final _initialCountController = TextEditingController();
  final _sourceController = TextEditingController();
  final _flockType = ValueNotifier<String?>(null);
  DateTime _startDate = DateTime.now();
  String? _error;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _breedController.dispose();
    _initialCountController.dispose();
    _sourceController.dispose();
    super.dispose();
  }

  Future<void> _createBatch() async {
    if (!_formKey.currentState!.validate()) return;
    final farm = ref.read(farmProvider).farm;
    if (farm == null || _flockType.value == null) return;

    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    try {
      await ref
          .read(flockRepositoryProvider)
          .createBatch(
            farmId: farm.id,
            name: _nameController.text.trim(),
            flockType: _flockType.value!,
            initialCount: int.parse(_initialCountController.text.trim()),
            startDate: _startDate,
            breed: _breedController.text.trim(),
            source: _sourceController.text.trim(),
          );
      await ref.read(farmProvider.notifier).loadFarm(farm.id);
      if (mounted) {
        context.go(widget.isOnboarding ? RouteNames.home : RouteNames.batches);
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _error = error.toString();
          _isSubmitting = false;
        });
      }
    }
  }

  Future<void> _selectStartDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (selected != null) setState(() => _startDate = selected);
  }

  @override
  Widget build(BuildContext context) {
    final farm = ref.watch(farmProvider).farm;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !widget.isOnboarding,
        title: Text(widget.isOnboarding ? 'Add your first batch' : 'Add batch'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 14, 24, 30),
            children: [
              Text(
                widget.isOnboarding
                    ? 'Start tracking your flock'
                    : 'Enter the batch details',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (farm != null) ...[
                const SizedBox(height: 5),
                Text('Farm: ${farm.name}'),
              ],
              const SizedBox(height: 18),
              FormInputTextField(
                label: 'Batch name',
                controller: _nameController,
                validator: (value) => (value?.trim().length ?? 0) < 3
                    ? 'Enter at least 3 characters'
                    : null,
              ),
              const SizedBox(height: 6),
              DropdownField(
                valueListenable: _flockType,
                placeholder: 'Batch type',
                options: const [
                  {'id': 'BROILER', 'name': 'Broiler'},
                  {'id': 'LAYER', 'name': 'Layer'},
                ],
              ),
              FormInputTextField(
                label: 'Number of birds',
                controller: _initialCountController,
                inputType: TextInputType.number,
                validator: (value) {
                  final count = int.tryParse(value?.trim() ?? '');
                  return count == null || count < 1
                      ? 'Enter at least 1 bird'
                      : null;
                },
              ),
              FormInputTextField(
                label: 'Breed (optional)',
                controller: _breedController,
              ),
              FormInputTextField(
                label: 'Source (optional)',
                controller: _sourceController,
                validator: (value) {
                  final source = value?.trim() ?? '';
                  if (source.isNotEmpty && source.length < 3) {
                    return 'Enter at least 3 characters';
                  }
                  return null;
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Start date'),
                subtitle: Text(
                  MaterialLocalizations.of(
                    context,
                  ).formatMediumDate(_startDate),
                ),
                trailing: const Icon(Icons.calendar_today_outlined),
                onTap: _isSubmitting ? null : _selectStartDate,
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 18),
              PrimaryButton(
                label: "Create Batch",
                handlePress: _createBatch,
                isLoading: _isSubmitting,
                icon: const Icon(Icons.add),
              ),

              if (widget.isOnboarding) ...[
                const SizedBox(height: 8),
                TextButton(
                  onPressed: _isSubmitting
                      ? null
                      : () => context.go(RouteNames.home),
                  child: const Text('Skip for now'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
