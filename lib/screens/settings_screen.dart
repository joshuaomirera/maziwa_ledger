import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maziwa_ledger/models/app_settings.dart';
import 'package:maziwa_ledger/providers/settings_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final TextEditingController milkPriceController = TextEditingController();
  final TextEditingController creditLimitController = TextEditingController();
  final TextEditingController lowBalanceThresholdController = TextEditingController();
  final TextEditingController creditWarningThresholdController = TextEditingController();
  bool _initialized = false;

  @override
  void dispose() {
    milkPriceController.dispose();
    creditLimitController.dispose();
    lowBalanceThresholdController.dispose();
    creditWarningThresholdController.dispose();
    super.dispose();
  }

  Future<void> _saveSettings(AppSettings currentSettings) async {
    final milkPrice = double.tryParse(milkPriceController.text.trim());
    final creditLimit = double.tryParse(creditLimitController.text.trim());
    final lowBalanceThreshold = double.tryParse(lowBalanceThresholdController.text.trim());
    final creditWarningThreshold = double.tryParse(creditWarningThresholdController.text.trim());

    if (milkPrice == null || creditLimit == null || lowBalanceThreshold == null || creditWarningThreshold == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter valid numeric values for all fields.')),
      );
      return;
    }

    final updatedSettings = AppSettings(
      id: currentSettings.id,
      milkPricePerLitre: milkPrice,
      creditLimit: creditLimit,
      lowBalanceThreshold: lowBalanceThreshold,
      creditWarningThreshold: creditWarningThreshold,
      lastSync: currentSettings.lastSync,
    );

    await ref.read(settingsProvider.notifier).updateSettings(updatedSettings);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Settings saved successfully.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: settingsAsync.when(
        data: (settings) {
          if (settings == null) {
            return const Center(child: Text('Settings not available.'));
          }

          if (!_initialized) {
            milkPriceController.text = settings.milkPricePerLitre.toStringAsFixed(2);
            creditLimitController.text = settings.creditLimit.toStringAsFixed(0);
            lowBalanceThresholdController.text = settings.lowBalanceThreshold.toStringAsFixed(0);
            creditWarningThresholdController.text = settings.creditWarningThreshold.toStringAsFixed(0);
            _initialized = true;
          }

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: milkPriceController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Milk price per litre (KES)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: creditLimitController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Credit limit (KES)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: lowBalanceThresholdController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Low balance warning threshold (KES)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: creditWarningThresholdController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Credit warning threshold (KES)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _saveSettings(settings),
                    child: const Text('Save Settings'),
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Failed to load settings: $error')),
      ),
    );
  }
}
