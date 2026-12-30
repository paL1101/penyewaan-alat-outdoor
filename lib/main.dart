import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'models/equipment.dart';
import 'models/exceptions.dart';
import 'screens/add_equipment.dart';
import 'screens/equipment_detail.dart';
import 'screens/login_screen.dart';
import 'services/auth_service.dart';
import 'services/equipment_api_service.dart';
import 'services/local_storage_service.dart';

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

/// Menentukan apakah user langsung masuk ke daftar alat atau ke layar Login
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

    return MyHomePage(
      title: 'Penyewaan Alat Outdoor',
      onSessionExpired: () => _onLoggedOut(
        notice: 'Sesi Anda telah berakhir. Silakan masuk kembali.',
      ),
      onLogout: () => _onLoggedOut(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  final String title;
  final VoidCallback onSessionExpired;
  final VoidCallback onLogout;

  const MyHomePage({
    super.key,
    required this.title,
    required this.onSessionExpired,
    required this.onLogout,
  });

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final _authService = AuthService();
  late final _apiService = EquipmentApiService(_authService);
  final _localStorage = LocalStorageService();

  List<Equipment> _items = [];
  bool _isLoading = false;
  int _pendingCount = 0;
  String? _bannerMessage;
  Color _bannerColor = Colors.amber.shade100;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    // 1. Tampilkan cache lokal terlebih dahulu agar tetap berguna saat offline
    final cached = await _localStorage.loadCache();
    final pending = await _localStorage.loadPendingOps();
    if (!mounted) return;
    setState(() {
      _items = List<Equipment>.from(cached);
      _pendingCount = pending.length;
    });

    // 2. Coba kirim antrean offline & ambil data terbaru dari server
    await _syncAndRefresh();
  }

  Future<void> _syncAndRefresh() async {
    setState(() => _isLoading = true);

    try {
      await _flushPendingOps();
      final remoteItems = await _apiService.fetchAll();
      await _localStorage.saveCache(remoteItems);
      final remaining = await _localStorage.loadPendingOps();

      if (!mounted) return;
      setState(() {
        _items = remoteItems;
        _pendingCount = remaining.length;
        _bannerMessage = null;
      });
    } on NetworkException catch (e) {
      final remaining = await _localStorage.loadPendingOps();
      if (!mounted) return;
      setState(() {
        _pendingCount = remaining.length;
        _bannerMessage =
            '${e.message} Menampilkan data lokal${_pendingCount > 0 ? ' ($_pendingCount perubahan menunggu sinkronisasi).' : '.'}';
        _bannerColor = Colors.amber.shade100;
      });
    } on UnauthorizedException {
      if (!mounted) return;
      widget.onSessionExpired();
    } on ServerRejectedException catch (e) {
      if (!mounted) return;
      setState(() {
        _bannerMessage = e.toString();
        _bannerColor = Colors.red.shade100;
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _flushPendingOps() async {
    final ops = await _localStorage.loadPendingOps();
    if (ops.isEmpty) return;

    final remaining = <PendingOp>[];
    for (final op in ops) {
      try {
        if (op['type'] == 'create') {
          final data = PendingOp.from(op['data'] as Map);
          await _apiService.create(Equipment.fromJson(data));
        } else if (op['type'] == 'delete') {
          await _apiService.delete(op['id'] as String);
        }
      } on NetworkException {
        remaining.add(op);
      } on UnauthorizedException {
        await _localStorage.savePendingOps(ops);
        rethrow;
      } on ServerRejectedException {
        // Lewati operasi yang ditolak server agar tidak menyumbat antrean
      }
    }
    await _localStorage.savePendingOps(remaining);
  }

  void _showSnack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _bukaFormTambah() async {
    final alatBaru = await Navigator.push<Equipment>(
      context,
      MaterialPageRoute(builder: (context) => const AddEquipmentScreen()),
    );

    if (alatBaru == null) return;

    setState(() {
      _items = [alatBaru, ..._items];
    });
    await _localStorage.saveCache(_items);

    try {
      await _apiService.create(alatBaru);
      _showSnack('Alat tersimpan ke server.');
    } on NetworkException {
      await _localStorage.addPendingOp({
        'type': 'create',
        'data': alatBaru.toSupabaseJson(),
      });
      final pending = await _localStorage.loadPendingOps();
      if (!mounted) return;
      setState(() {
        _pendingCount = pending.length;
        _bannerMessage =
            'Offline: perubahan disimpan lokal (${pending.length} menunggu dikirim).';
        _bannerColor = Colors.amber.shade100;
      });
      _showSnack('Tidak ada jaringan. Alat disimpan ke antrean offline.');
    } on UnauthorizedException {
      if (!mounted) return;
      widget.onSessionExpired();
    } on ServerRejectedException catch (e) {
      setState(() {
        _items = _items.where((item) => item.id != alatBaru.id).toList();
      });
      await _localStorage.saveCache(_items);
      _showSnack(e.toString());
    }
  }

  Future<void> _hapusAlat(Equipment alat) async {
    setState(() {
      _items = _items.where((item) => item.id != alat.id).toList();
    });
    await _localStorage.saveCache(_items);

    try {
      await _apiService.delete(alat.id);
      _showSnack('Alat dihapus dari server.');
    } on NetworkException {
      await _localStorage.addPendingOp({
        'type': 'delete',
        'id': alat.id,
      });
      final pending = await _localStorage.loadPendingOps();
      if (!mounted) return;
      setState(() {
        _pendingCount = pending.length;
        _bannerMessage =
            'Offline: $_pendingCount perubahan menunggu sinkronisasi.';
        _bannerColor = Colors.amber.shade100;
      });
      _showSnack('Tidak ada jaringan. Penghapusan disimpan ke antrean offline.');
    } on UnauthorizedException {
      if (!mounted) return;
      widget.onSessionExpired();
    } on ServerRejectedException catch (e) {
      _showSnack(e.toString());
      await _syncAndRefresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
        actions: [
          IconButton(
            onPressed: _isLoading ? null : _syncAndRefresh,
            tooltip: 'Sinkronkan dengan server',
            icon: const Icon(Icons.sync),
          ),
          IconButton(
            onPressed: () async {
              await _localStorage.clearAll();
              widget.onLogout();
            },
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_isLoading) const LinearProgressIndicator(),
          if (_bannerMessage != null)
            Container(
              width: double.infinity,
              color: _bannerColor,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Text(_bannerMessage!),
            ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: _items.isEmpty
                    ? const Center(
                        child: Text('Belum ada data alat. Tekan + untuk menambah.'),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        itemCount: _items.length,
                        itemBuilder: (context, index) {
                          final alat = _items[index];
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
                                  'Rp ${alat.dailyRate.toStringAsFixed(0)} / hari',
                                ),
                                onTap: () async {
                                  final shouldDelete = await Navigator.push<bool>(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          EquipmentDetailScreen(equipment: alat),
                                    ),
                                  );
                                  if (shouldDelete == true) {
                                    await _hapusAlat(alat);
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
        onPressed: _bukaFormTambah,
        tooltip: 'Tambah alat',
        child: const Icon(Icons.add),
      ),
    );
  }
}