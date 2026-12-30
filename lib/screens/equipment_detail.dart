import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import '../models/equipment.dart';

class EquipmentDetailScreen extends StatelessWidget {
  final Equipment equipment;

  const EquipmentDetailScreen({
    super.key,
    required this.equipment,
  });

  String? _extractLocation(String? notes) {
    if (notes == null) return null;
    for (final line in notes.split('\n')) {
      if (line.startsWith('Lokasi: ')) {
        return line.substring(8).trim();
      }
    }
    return null;
  }

  String? _extractPhotoPath(String? notes) {
    if (notes == null) return null;
    for (final line in notes.split('\n')) {
      if (line.startsWith('Foto: ')) {
        return line.substring(6).trim();
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final photoPath = _extractPhotoPath(equipment.notes);
    final location = _extractLocation(equipment.notes);
    final cleanNotes = equipment.notes
        ?.split('\n')
        .where(
          (line) => !line.startsWith('Foto: ') && !line.startsWith('Lokasi: '),
        )
        .join('\n')
        .trim();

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
                if (photoPath != null && !kIsWeb) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      File(photoPath),
                      height: 220,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Text('Foto: $photoPath'),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                const SizedBox(height: 12),
                Text('Tarif: Rp ${equipment.dailyRate.toStringAsFixed(0)} / hari'),
                const SizedBox(height: 8),
                Text('Kondisi: ${equipment.condition.label}'),
                const SizedBox(height: 8),
                Text('Catatan: ${(cleanNotes == null || cleanNotes.isEmpty) ? 'Tidak ada catatan' : cleanNotes}',
                ),
                if (location != null) ...[
                  const SizedBox(height: 8),
                  Text('Lokasi: $location'),
                ],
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