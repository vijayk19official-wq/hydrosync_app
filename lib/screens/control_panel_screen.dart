import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/hydro_provider.dart';
import '../models/system_config.dart';
import '../widgets/control_switch.dart';
import '../theme/app_theme.dart';

class ControlPanelScreen extends ConsumerWidget {
  const ControlPanelScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final configAsync = ref.watch(configProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('System Controls')),
      body: configAsync.when(
        data: (config) => _buildBody(context, ref, config),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err', style: const TextStyle(color: Colors.red))),
      ),
    );
  }

  Widget _buildBody(BuildContext context, WidgetRef ref, SystemConfig config) {
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        Text('Automation Settings', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppTheme.primaryColor)),
        const SizedBox(height: 16),
        ControlSwitch(
          title: 'Auto Nutrient Delivery',
          subtitle: 'Maintains EC/TDS level automatically',
          icon: Icons.science,
          value: config.autoNutrientDelivery,
          onChanged: (val) {
            ref.read(configProvider.notifier).updateConfig(SystemConfig(
              autoNutrientDelivery: val,
              autoPhAdjustment: config.autoPhAdjustment,
              autoWaterCirculation: config.autoWaterCirculation,
              targetPhMin: config.targetPhMin,
              targetPhMax: config.targetPhMax,
              targetEcMin: config.targetEcMin,
              targetEcMax: config.targetEcMax,
              lightEnabled: config.lightEnabled,
              lightIntensity: config.lightIntensity,
              lightSpectrum: config.lightSpectrum,
            ));
          },
        ),
        ControlSwitch(
          title: 'Auto pH Adjustment',
          subtitle: 'Dispenses pH Up/Down safely',
          icon: Icons.water_drop,
          value: config.autoPhAdjustment,
          onChanged: (val) {
             ref.read(configProvider.notifier).updateConfig(SystemConfig(
              autoNutrientDelivery: config.autoNutrientDelivery,
              autoPhAdjustment: val,
              autoWaterCirculation: config.autoWaterCirculation,
              targetPhMin: config.targetPhMin,
              targetPhMax: config.targetPhMax,
              targetEcMin: config.targetEcMin,
              targetEcMax: config.targetEcMax,
              lightEnabled: config.lightEnabled,
              lightIntensity: config.lightIntensity,
              lightSpectrum: config.lightSpectrum,
            ));
          },
        ),
        ControlSwitch(
          title: 'Auto Water Circulation',
          subtitle: 'Cycles pump every 15 minutes',
          icon: Icons.cyclone,
          value: config.autoWaterCirculation,
          onChanged: (val) {
             ref.read(configProvider.notifier).updateConfig(SystemConfig(
              autoNutrientDelivery: config.autoNutrientDelivery,
              autoPhAdjustment: config.autoPhAdjustment,
              autoWaterCirculation: val,
              targetPhMin: config.targetPhMin,
              targetPhMax: config.targetPhMax,
              targetEcMin: config.targetEcMin,
              targetEcMax: config.targetEcMax,
              lightEnabled: config.lightEnabled,
              lightIntensity: config.lightIntensity,
              lightSpectrum: config.lightSpectrum,
            ));
          },
        ),

        const SizedBox(height: 24),
        Text('Grow Light Control', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppTheme.primaryColor)),
        const SizedBox(height: 16),
        ControlSwitch(
          title: 'LED Grow Lights',
          subtitle: 'Spectrum: ${config.lightSpectrum}',
          icon: Icons.lightbulb,
          value: config.lightEnabled,
          onChanged: (val) {
             ref.read(configProvider.notifier).updateConfig(SystemConfig(
              autoNutrientDelivery: config.autoNutrientDelivery,
              autoPhAdjustment: config.autoPhAdjustment,
              autoWaterCirculation: config.autoWaterCirculation,
              targetPhMin: config.targetPhMin,
              targetPhMax: config.targetPhMax,
              targetEcMin: config.targetEcMin,
              targetEcMax: config.targetEcMax,
              lightEnabled: val,
              lightIntensity: config.lightIntensity,
              lightSpectrum: config.lightSpectrum,
            ));
          },
        ),
        if (config.lightEnabled) _buildLightControls(context, ref, config),

        const SizedBox(height: 24),
        Text('Manual Overrides', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppTheme.dangerColor)),
        const SizedBox(height: 16),
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            _buildActionCard(context, Icons.opacity, 'Add Water', 'Runs pump 30s', AppTheme.accentColor),
            _buildActionCard(context, Icons.invert_colors, 'Add Nutrients', 'Doses 10ml', Colors.green),
            _buildActionCard(context, Icons.arrow_upward, 'pH UP', 'Doses 5ml', Colors.purpleAccent),
            _buildActionCard(context, Icons.arrow_downward, 'pH DOWN', 'Doses 5ml', Colors.orangeAccent),
          ],
        )
      ],
    );
  }

  Widget _buildLightControls(BuildContext context, WidgetRef ref, SystemConfig config) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Intensity', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              Text('${(config.lightIntensity * 100).toInt()}%', style: const TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold)),
            ],
          ),
          Slider(
            value: config.lightIntensity,
            onChanged: (val) {
              ref.read(configProvider.notifier).updateConfig(SystemConfig(
                autoNutrientDelivery: config.autoNutrientDelivery,
                autoPhAdjustment: config.autoPhAdjustment,
                autoWaterCirculation: config.autoWaterCirculation,
                targetPhMin: config.targetPhMin,
                targetPhMax: config.targetPhMax,
                targetEcMin: config.targetEcMin,
                targetEcMax: config.targetEcMax,
                lightEnabled: config.lightEnabled,
                lightIntensity: val,
                lightSpectrum: config.lightSpectrum,
              ));
            },
            activeColor: AppTheme.primaryColor,
          ),
          const SizedBox(height: 8),
          const Text('Spectrum Mode', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'Vegetative', label: Text('Veg')),
              ButtonSegment(value: 'Flowering', label: Text('Flower')),
              ButtonSegment(value: 'Full', label: Text('Full')),
            ],
            selected: {config.lightSpectrum},
            onSelectionChanged: (Set<String> newSelection) {
              ref.read(configProvider.notifier).updateConfig(SystemConfig(
                autoNutrientDelivery: config.autoNutrientDelivery,
                autoPhAdjustment: config.autoPhAdjustment,
                autoWaterCirculation: config.autoWaterCirculation,
                targetPhMin: config.targetPhMin,
                targetPhMax: config.targetPhMax,
                targetEcMin: config.targetEcMin,
                targetEcMax: config.targetEcMax,
                lightEnabled: config.lightEnabled,
                lightIntensity: config.lightIntensity,
                lightSpectrum: newSelection.first,
              ));
            },
          )
        ],
      ),
    );
  }

  Widget _buildActionCard(BuildContext context, IconData icon, String title, String subtitle, Color color) {
    return GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Executed: $title')));
      },
      child: Container(
        width: MediaQuery.of(context).size.width / 2 - 24,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.5)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
