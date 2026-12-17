import 'package:flock_pilot/core/router/route_names.dart';
import 'package:flock_pilot/provider/auth_provider.dart';
import 'package:flock_pilot/provider/farm_provider.dart';
import 'package:flock_pilot/shared/widgets/dropdown_field.dart';
import 'package:flock_pilot/shared/widgets/form_input_text_field.dart';
import 'package:flock_pilot/shared/widgets/primary_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class FarmSetupScreen extends ConsumerStatefulWidget {
  const FarmSetupScreen({super.key});

  @override
  ConsumerState<FarmSetupScreen> createState() => _FarmSetupScreenState();
}

class _FarmSetupScreenState extends ConsumerState<FarmSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _farmType = ValueNotifier<String?>(null);
  String? _error;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    _farmType.dispose();
    super.dispose();
  }

  Future<void> _createFarm() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    try {
      final farm = await ref
          .read(farmProvider.notifier)
          .createFarm(
            name: _nameController.text.trim(),
            location: _locationController.text.trim(),
            description: _descriptionController.text.trim(),
            farmType: _farmType.value,
          );
      ref.read(authProvider.notifier).addFarmToUser(farm);
      if (mounted) {
        context.go(RouteNames.createBatch, extra: {'isOnboarding': true});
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

  @override
  Widget build(BuildContext context) {
    final hasExistingFarm =
        ref.watch(authProvider).user?.farms.isNotEmpty ?? false;

    return PopScope(
      canPop: hasExistingFarm,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: hasExistingFarm,
          title: Text(hasExistingFarm ? 'Add a farm' : 'Set up your farm'),
        ),
        body: SafeArea(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 18, 24, 32),
              children: [
                Icon(
                  Icons.agriculture_outlined,
                  size: 58,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 18),
                Text(
                  hasExistingFarm
                      ? 'Create another farm'
                      : 'Create your first farm',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  hasExistingFarm
                      ? 'Keep each farm’s flocks and records organized separately.'
                      : 'Add a farm to finish setting up your account and start tracking your poultry operation.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 22),
                FormInputTextField(
                  label: 'Farm name',
                  controller: _nameController,
                  validator: (value) => (value?.trim().length ?? 0) < 3
                      ? 'Enter at least 3 characters'
                      : null,
                ),
                FormInputTextField(
                  label: 'Location (optional)',
                  controller: _locationController,
                  validator: (value) {
                    final trimmed = value?.trim() ?? '';
                    if (trimmed.isNotEmpty && trimmed.length < 3) {
                      return 'Enter at least 3 characters';
                    }
                    return null;
                  },
                ),
                FormInputTextField(
                  label: 'Description (optional)',
                  controller: _descriptionController,
                  maxLines: 3,
                  validator: (value) {
                    final trimmed = value?.trim() ?? '';
                    if (trimmed.isNotEmpty && trimmed.length < 5) {
                      return 'Enter at least 5 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                DropdownField(
                  valueListenable: _farmType,
                  placeholder: 'Farm type (optional)',
                  options: const [
                    {'id': 'BROILER', 'name': 'Broiler'},
                    {'id': 'LAYER', 'name': 'Layer'},
                    {'id': 'MIXED', 'name': 'Mixed'},
                  ],
                ),
                if (_error != null) ...[
                  const SizedBox(height: 14),
                  Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
                const SizedBox(height: 22),
                PrimaryButton(
                  label: 'Create farm',
                  icon: Icon(Icons.add_business_outlined),
                  handlePress: _isSubmitting ? null : _createFarm,
                  isLoading: _isSubmitting,
                ),
                if (hasExistingFarm) ...[
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => context.go(RouteNames.home),
                    child: const Text('Cancel'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
