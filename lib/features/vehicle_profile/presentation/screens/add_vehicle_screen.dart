import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/vehicle_data.dart';
import '../../data/models/vehicle_profile.dart';
import '../providers/vehicle_providers.dart';

class AddVehicleScreen extends ConsumerStatefulWidget {
  const AddVehicleScreen({super.key});

  @override
  ConsumerState<AddVehicleScreen> createState() => _AddVehicleScreenState();
}

class _AddVehicleScreenState extends ConsumerState<AddVehicleScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedMake;
  String? _selectedModel;
  final _yearController = TextEditingController();
  final _vinController = TextEditingController();
  String _selectedEngineType = 'Petrol';

  final List<String> _engineTypes = ['Petrol', 'Diesel', 'Hybrid', 'EV'];
  bool _showMakeError = false;

  @override
  void dispose() {
    _yearController.dispose();
    _vinController.dispose();
    super.dispose();
  }

  void _saveVehicle() {
    setState(() {
      _showMakeError = _selectedMake == null;
    });

    if (_formKey.currentState!.validate() && !_showMakeError) {
      final newVehicle = VehicleProfile(
        id: const Uuid().v4(),
        make: _selectedMake!,
        model: _selectedModel!,
        year: int.parse(_yearController.text.trim()),
        vin: _vinController.text.trim(),
        engineType: _selectedEngineType,
      );

      ref.read(vehiclesProvider.notifier).addOrUpdateVehicle(newVehicle);
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register Vehicle')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Select Brand',
                style: TextStyle(
                  color: _showMakeError ? AppColors.error : Colors.grey,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 110,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: VehicleData.brandDomains.length,
                  itemBuilder: (context, index) {
                    final brand =
                        VehicleData.brandDomains.keys.elementAt(index);
                    final domain = VehicleData.brandDomains[brand]!;
                    final isSelected = _selectedMake == brand;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedMake = brand;
                          _selectedModel = null;
                          _showMakeError = false;
                        });
                      },
                      child: Container(
                        width: 90,
                        margin: const EdgeInsets.only(right: 12),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color:
                                isSelected
                                    ? AppColors.primary
                                    : (_showMakeError ? AppColors.error : Colors.grey.withValues(alpha: 0.3)),
                            width: isSelected ? 2 : 1,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          color:
                              isSelected
                                  ? AppColors.primary.withValues(alpha: 0.1)
                                  : const Color(0xFF1E1E1E),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Image.network(
                                'https://logo.clearbit.com/$domain',
                                width: 40,
                                height: 40,
                                errorBuilder:
                                    (context, error, stackTrace) =>
                                        const Icon(Icons.directions_car, color: Colors.black, size: 40),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              brand,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                color: isSelected ? Colors.white : Colors.grey,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              if (_showMakeError)
                const Padding(
                  padding: EdgeInsets.only(top: 8.0, left: 12.0),
                  child: Text(
                    'Please select a vehicle brand',
                    style: TextStyle(color: AppColors.error, fontSize: 12),
                  ),
                ),
              const SizedBox(height: 24),
              DropdownButtonFormField<String>(
                initialValue: _selectedModel,
                decoration: InputDecoration(
                  labelText: 'Model',
                  hintText: 'Select a model',
                  border: const OutlineInputBorder(),
                  enabled: _selectedMake != null,
                ),
                items:
                    _selectedMake != null
                        ? VehicleData.brandModels[_selectedMake]!.map((model) {
                          return DropdownMenuItem(
                            value: model,
                            child: Text(model),
                          );
                        }).toList()
                        : [],
                onChanged:
                    _selectedMake != null
                        ? (value) {
                          setState(() {
                            _selectedModel = value;
                          });
                        }
                        : null,
                validator: (value) => value == null ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _yearController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Year',
                  hintText: 'e.g., 2023',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Required';
                  if (int.tryParse(value) == null) {
                    return 'Must be a valid year';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _vinController,
                decoration: const InputDecoration(
                  labelText: 'VIN',
                  hintText: '17-character VIN',
                  border: OutlineInputBorder(),
                ),
                validator:
                    (value) => value == null || value.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _selectedEngineType,
                decoration: const InputDecoration(
                  labelText: 'Engine Type',
                  border: OutlineInputBorder(),
                ),
                items:
                    _engineTypes.map((type) {
                      return DropdownMenuItem(value: type, child: Text(type));
                    }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedEngineType = value!;
                  });
                },
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _saveVehicle,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: AppColors.primary,
                ),
                child: const Text(
                  'Save Vehicle',
                  style: TextStyle(fontSize: 16, color: Colors.black, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
