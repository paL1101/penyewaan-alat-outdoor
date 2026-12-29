import 'package:material_ui/material_ui.dart';
import '../models/equipment.dart';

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

  void _simpanAlat() {
    if (!_formKey.currentState!.validate()) return;

    final alatBaru = Equipment(
      id: 'EQ${DateTime.now().millisecondsSinceEpoch}',
      name: _nameController.text.trim(),
      dailyRate: double.parse(_rateController.text.trim()),
      condition: _condition,
      notes: _notesController.text.trim().isEmpty
      ? null
      : _notesController.text.trim(),
    );

    Navigator.pop(context, alatBaru);
  }

  EquipmentCondition _condition = EquipmentCondition.good;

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

                    setState(() {
                      _condition = value;
                    });
                  },
                ),
                
                const SizedBox(height: 16,),
                TextFormField(
                  controller: _notesController,
                  decoration: const InputDecoration(
                    labelText: 'Catatan (opsional)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),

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