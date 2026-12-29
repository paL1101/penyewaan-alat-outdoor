import 'package:material_ui/material_ui.dart';
import 'models/equipment.dart';
import 'screens/equipment_detail.dart';
import 'screens/add_equipment.dart';
import 'services/rental_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Penyewaan Alat Outdoor',
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: const Color.fromARGB(255, 225, 100, 0)),
      ),
      home: const MyHomePage(title: 'Penyewaan Alat Outdoor'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final RentalService _rentalService = RentalService();

  Future<void> _bukaFormTambah() async {
    final alatBaru = await Navigator.push<Equipment>(
      context,
      MaterialPageRoute(
        builder: (context) => const AddEquipmentScreen(),
      ),
    );

    if (alatBaru == null) return;

    setState(() {
      _rentalService.addEquipment(alatBaru);
    });
  }

  @override
  Widget build(BuildContext context) {
    final daftarAlat = _rentalService.inventory;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 6),
            itemCount: daftarAlat.length,
            itemBuilder: (context, index) {
              final alat = daftarAlat[index];
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: const Color.fromARGB(255, 0, 0, 0),
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Card(
                  margin: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    title: Text(alat.name),
                    subtitle: Text('Rp ${alat.dailyRate.toStringAsFixed(0)} / hari'),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => EquipmentDetailScreen(equipment: alat),
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _bukaFormTambah,
        tooltip: 'Tambah alat',
        child: const Icon(Icons.add),
      ),
    );
  }
}