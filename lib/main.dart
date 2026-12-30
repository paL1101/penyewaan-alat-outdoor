import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'models/equipment.dart';
import 'providers/equipment_provider.dart';
import 'screens/add_equipment.dart';
import 'screens/equipment_detail.dart';
import 'screens/login_screen.dart';
import 'services/auth_service.dart';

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
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final _authService = AuthService();
  bool _checking = true;
  bool _loggedIn = false;
  String? _sessionNotice;

  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    final active = await _authService.hasSession();
    if (!mounted) return;
    setState(() {
      _loggedIn = active;
      _checking = false;
    });
  }

  void _onAuthenticated() {
    setState(() {
      _loggedIn = true;
      _sessionNotice = null;
    });
  }

  Future<void> _onLoggedOut({String? notice}) async {
    await _authService.signOut();
    if (!mounted) return;
    setState(() {
      _loggedIn = false;
      _sessionNotice = notice;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (!_loggedIn) {
      return Scaffold(
        body: Column(
          children: [
            if (_sessionNotice != null)
              MaterialBanner(
                content: Text(_sessionNotice!),
                backgroundColor: Colors.amber.shade100,
                actions: [
                  TextButton(
                    onPressed: () => setState(() => _sessionNotice = null),
                    child: const Text('Tutup'),
                  ),
                ],
              ),
            Expanded(
              child: LoginScreen(onAuthenticated: _onAuthenticated),
            ),
          ],
        ),
      );
    }

    return ChangeNotifierProvider(
      create: (_) => EquipmentProvider()..loadInitialData(),
      child: MyHomePage(
        title: 'Penyewaan Alat Outdoor',
        onSessionExpired: () => _onLoggedOut(
          notice: 'Sesi Anda telah berakhir. Silakan masuk kembali.',
        ),
        onLogout: () => _onLoggedOut(),
      ),
    );
  }
}

class MyHomePage extends StatelessWidget {
  final String title;
  final VoidCallback onSessionExpired;
  final VoidCallback onLogout;

  const MyHomePage({
    super.key,
    required this.title,
    required this.onSessionExpired,
    required this.onLogout,
  });

  void _showSnack(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _bukaFormTambah(BuildContext context) async {
    final provider = context.read<EquipmentProvider>();
    final alatBaru = await Navigator.push<Equipment>(
      context,
      MaterialPageRoute(builder: (context) => const AddEquipmentScreen()),
    );
    if (alatBaru == null) return;

    final message = await provider.addEquipment(alatBaru);
    if (!context.mounted) return;
    if (message != null) {
      _showSnack(context, message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<EquipmentProvider>(
      builder: (context, provider, _) {
        if (provider.sessionExpired) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            provider.clearSessionExpiredFlag();
            onSessionExpired();
          });
        }

        final daftarTampil = provider.filteredItems;

        return Scaffold(
          appBar: AppBar(
            backgroundColor: Theme.of(context).colorScheme.inversePrimary,
            title: Text(title),
            actions: [
              IconButton(
                onPressed: provider.isLoading ? null : provider.syncAndRefresh,
                tooltip: 'Sinkronkan dengan server',
                icon: const Icon(Icons.sync),
              ),
              IconButton(
                onPressed: () async {
                  await provider.clearLocalOnLogout();
                  onLogout();
                },
                tooltip: 'Keluar',
                icon: const Icon(Icons.logout),
              ),
            ],
          ),
          body: Column(
            children: [
              if (provider.isLoading) const LinearProgressIndicator(),
              if (provider.bannerMessage != null)
                Container(
                  width: double.infinity,
                  color: provider.isErrorBanner
                      ? Colors.red.shade100
                      : Colors.amber.shade100,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Text(provider.bannerMessage!),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: const Text('Semua'),
                        selected: provider.filterCondition == null,
                        onSelected: (_) => provider.setFilter(null),
                      ),
                      const SizedBox(width: 8),
                      ...EquipmentCondition.values.map(
                        (condition) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(condition.label),
                            selected: provider.filterCondition == condition,
                            onSelected: (_) => provider.setFilter(condition),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: daftarTampil.isEmpty
                        ? const Center(
                            child: Text('Tidak ada alat pada filter ini.'),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            itemCount: daftarTampil.length,
                            itemBuilder: (context, index) {
                              final alat = daftarTampil[index];
                              return Container(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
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
                                    subtitle: Text(
                                      'Rp ${alat.dailyRate.toStringAsFixed(0)} / hari · ${alat.condition.label}',
                                    ),
                                    onTap: () async {
                                      final shouldDelete =
                                          await Navigator.push<bool>(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              EquipmentDetailScreen(equipment: alat),
                                        ),
                                      );
                                      if (shouldDelete == true && context.mounted) {
                                        final msg =
                                            await provider.deleteEquipment(alat);
                                        if (context.mounted && msg != null) {
                                          _showSnack(context, msg);
                                        }
                                      }
                                    },
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _bukaFormTambah(context),
            tooltip: 'Tambah alat',
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }
}