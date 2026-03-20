import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/hydro_provider.dart';
import '../models/plant_cycle.dart';
import '../theme/app_theme.dart';
import '../services/notification_service.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _daysController = TextEditingController();
  DateTime? _selectedDate;

  @override
  void dispose() {
    _nameController.dispose();
    _daysController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final plantCycleAsync = ref.watch(plantCycleProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings & Plant Cycle')),
      body: plantCycleAsync.when(
        data: (cycle) {
          if (_nameController.text.isEmpty && _selectedDate == null) {
            _nameController.text = cycle.plantName;
            _daysController.text = cycle.expectedGrowthDays.toString();
            _selectedDate = cycle.startDate;
          }
          return _buildBody(context, cycle);
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildBody(BuildContext context, PlantCycle currentCycle) {
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        Text('Cultivation Tracking', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppTheme.primaryColor)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.cardColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Plant Name',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.eco, color: AppTheme.primaryColor),
                ),
                style: const TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Start Date', style: TextStyle(color: Colors.white)),
                subtitle: Text(
                  _selectedDate != null ? DateFormat('MMM dd, yyyy').format(_selectedDate!) : 'Select Date',
                  style: const TextStyle(color: AppTheme.accentColor),
                ),
                trailing: const Icon(Icons.calendar_today, color: Colors.white54),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate ?? DateTime.now(),
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                  );
                  if (date != null) setState(() => _selectedDate = date);
                },
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _daysController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Expected Growth Cycle (Days)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.timer, color: AppTheme.warningColor),
                ),
                style: const TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.save),
                  label: const Text('UPDATE CYCLE'),
                  onPressed: () async {
                    final newCycle = PlantCycle(
                      plantName: _nameController.text,
                      startDate: _selectedDate ?? DateTime.now(),
                      expectedGrowthDays: int.tryParse(_daysController.text) ?? 30,
                    );
                    await ref.read(firebaseServiceProvider).updatePlantCycle(newCycle);
                    
                    // Schedule local notification
                    await NotificationService().scheduleHarvestNotification(
                      id: newCycle.plantName.hashCode,
                      plantName: newCycle.plantName,
                      harvestDate: newCycle.harvestDate,
                    );

                    // invalidate provider to refresh
                    ref.invalidate(plantCycleProvider);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Plant cycle updated!')));
                    }
                  },
                ),
              )
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text('Current Progress', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppTheme.accentColor)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.cardColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Text(currentCycle.plantName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
              const SizedBox(height: 16),
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    height: 150,
                    width: 150,
                    child: CircularProgressIndicator(
                      value: currentCycle.progressPercentage,
                      strokeWidth: 12,
                      backgroundColor: Colors.white12,
                      color: currentCycle.isReadyForHarvest ? AppTheme.warningColor : AppTheme.primaryColor,
                    ),
                  ),
                  Column(
                    children: [
                      Text('${(currentCycle.progressPercentage * 100).toInt()}%', style: Theme.of(context).textTheme.displayMedium),
                      const Text('Grown', style: TextStyle(color: Colors.white54)),
                    ],
                  )
                ],
              ),
              const SizedBox(height: 16),
              Text(
                currentCycle.isReadyForHarvest 
                  ? 'Ready for Harvest!' 
                  : 'Estimated Harvest: ${DateFormat('MMM dd, yyyy').format(currentCycle.harvestDate)}',
                style: TextStyle(
                  color: currentCycle.isReadyForHarvest ? AppTheme.warningColor : Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              )
            ],
          ),
        ),
      ],
    );
  }
}
