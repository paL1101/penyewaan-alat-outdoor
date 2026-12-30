import 'package:material_ui/material_ui.dart';
import '../models/equipment.dart';

class EquipmentDetailScreen extends StatelessWidget {
  final Equipment equipment;

  const EquipmentDetailScreen({
    super.key,
    required this.equipment,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Detail Alat'),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  equipment.name,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                Text('Tarif: Rp ${equipment.dailyRate.toStringAsFixed(0)} / hari'),
                const SizedBox(height: 8),
                Text('Kondisi: ${equipment.condition.label}'),
                const SizedBox(height: 8),
                Text('Catatan: ${equipment.notes ?? 'Tidak ada catatan'}'),
                
                const SizedBox(height: 24),
                OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context, true),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Hapus alat'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}