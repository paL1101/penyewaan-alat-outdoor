import 'dart:async';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';

import '../models/equipment.dart';
import '../services/device_feature_service.dart';

class AddEquipmentScreen extends StatefulWidget {
  const AddEquipmentScreen({super.key});

  @override
  State<AddEquipmentScreen> createState() => _AddEquipmentScreenState();
}

class _AddEquipmentScreenState extends State<AddEquipmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _rateController = TextEditingController();
  final _notesController = TextEditingController();
  final _deviceService = DeviceFeatureService();

  EquipmentCondition _condition = EquipmentCondition.good;
  String? _photoPath;
  String? _locationLabel;
  String? _deviceFeedback;
  bool _loadingLocation = false;

  Future<void> _ambilFoto(ImageSource source) async {
    final result = await _deviceService.pickEquipmentPhoto(source: source);
    if (!mounted) return;
    setState(() {
      if (result.isSuccess) {
        _photoPath = result.value;
        _deviceFeedback = 'Foto kondisi alat berhasil dilampirkan.';
      } else {
        _deviceFeedback = result.errorMessage;
      }
    });
  }

  Future<void> _ambilLokasi() async {
    setState(() {
      _loadingLocation = true;
      _deviceFeedback = null;
    });
    final result = await _deviceService.getCurrentLocationLabel();
    if (!mounted) return;
    setState(() {
      _loadingLocation = false;
      if (result.isSuccess) {
        _locationLabel = result.value;
        _deviceFeedback = 'Lokasi alat dicatat: ${result.value}';
      } else {
        _deviceFeedback = result.errorMessage;
      }
    });
  }

  void _simpanAlat() {
    if (!_formKey.currentState!.validate()) return;

    final bagianCatatan = <String>[];
    final catatanManual = _notesController.text.trim();
    if (catatanManual.isNotEmpty) {
      bagianCatatan.add(catatanManual);
    }
    if (_locationLabel != null) {
      bagianCatatan.add('Lokasi: $_locationLabel');
    }
    if (_photoPath != null) {
      bagianCatatan.add('Foto: $_photoPath');
    }

    final alatBaru = Equipment(
      id: 'EQ${DateTime.now().millisecondsSinceEpoch}',
      name: _nameController.text.trim(),
      dailyRate: double.parse(_rateController.text.trim()),
      condition: _condition,
      notes: bagianCatatan.isEmpty ? null : bagianCatatan.join('\n'),
    );

    Navigator.pop(context, alatBaru);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _rateController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Tambah Alat'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nama alat',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nama alat wajib diisi';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _rateController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Tarif per hari',
                    prefixText: 'Rp ',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Tarif wajib diisi';
                    }
                    final parsed = double.tryParse(value.trim());
                    if (parsed == null || !parsed.isFinite || parsed <= 0) {
                      return 'Tarif harus berupa angka lebih dari 0';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<EquipmentCondition>(
                  initialValue: _condition,
                  decoration: const InputDecoration(
                    labelText: 'Kondisi alat',
                    border: OutlineInputBorder(),
                  ),
                  items: EquipmentCondition.values.map((condition) {
                    return DropdownMenuItem<EquipmentCondition>(
                      value: condition,
                      child: Text(condition.label),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => _condition = value);
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _notesController,
                  decoration: const InputDecoration(
                    labelText: 'Catatan (opsional)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => _ambilFoto(ImageSource.camera),
                      icon: const Icon(Icons.photo_camera_outlined),
                      label: const Text('Foto Kamera'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _ambilFoto(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('Pilih Galeri'),
                    ),
                    OutlinedButton.icon(
                      onPressed: _loadingLocation ? null : _ambilLokasi,
                      icon: _loadingLocation
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.location_on_outlined),
                      label: const Text('Catat Lokasi'),
                    ),
                  ],
                ),
                if (_photoPath != null) ...[
                  const SizedBox(height: 8),
                  if (!kIsWeb)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        File(_photoPath!),
                        height: 180,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Text(
                          'Foto terlampir: ${_photoPath!.split(RegExp(r'[/\\]')).last}',
                        ),
                      ),
                    )
                  else
                    Text(
                      'Foto terlampir: ${_photoPath!.split(RegExp(r'[/\\]')).last}',
                    ),
                ],
                if (_locationLabel != null) ...[
                  const SizedBox(height: 4),
                  Text('Lokasi tersimpan: $_locationLabel'),
                ],
                if (_deviceFeedback != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _deviceFeedback!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _simpanAlat,
                  child: const Text('Simpan alat'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}