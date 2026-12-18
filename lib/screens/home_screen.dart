
import 'package:flutter/material.dart';

import '../data/db.dart';
import '../data/models.dart';
import 'santri_tab.dart';
import 'presensi_tab.dart';
import 'tugas_tab.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  final List<String> _judul = [
    'Dashboard',
    'Data Santri',
    'Presensi',
    'Tugas Rumah',
    'Pengaturan',
  ];

  @override
  Widget build(BuildContext context) {
    final halaman = [
      _DashboardTab(
        onNavigate: (index) {
          setState(() {
            _index = index;
          });
        },
      ),
      const SantriTab(),
      const PresensiTab(),
      const TugasTab(),
      const SettingsScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_judul[_index]),
        centerTitle: false,
      ),
      body: IndexedStack(
        index: _index,
        children: halaman,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) {
          setState(() {
            _index = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Santri',
          ),
          NavigationDestination(
            icon: Icon(Icons.fact_check_outlined),
            selectedIcon: Icon(Icons.fact_check),
            label: 'Presensi',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment),
            label: 'Tugas',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Pengaturan',
          ),
        ],
      ),
    );
  }
}

class _DashboardTab extends StatefulWidget {
  final ValueChanged<int> onNavigate;

  const _DashboardTab({
    required this.onNavigate,
  });

  @override
  State<_DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<_DashboardTab> {
  int _jumlahSantri = 0;
  int _jumlahTugas = 0;
  int _tugasBelumSelesai = 0;

  bool _memuat = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _muatRingkasan();
  }

  Future<void> _muatRingkasan() async {
    setState(() {
      _memuat = true;
      _error = null;
    });

    try {
      final List<Santri> santri =
      await Db.instance.daftarSantri();

      final List<TugasRumah> tugas =
      await Db.instance.daftarTugasRumah();

      if (!mounted) return;

      setState(() {
        _jumlahSantri = santri.length;
        _jumlahTugas = tugas.length;
        _tugasBelumSelesai =
            tugas.where((item) => item.status != 'Selesai').length;
        _memuat = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = 'Gagal memuat ringkasan dashboard.';
        _memuat = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final warnaUtama = Theme.of(context).colorScheme.primary;

    return RefreshIndicator(
      onRefresh: _muatRingkasan,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: warnaUtama,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.menu_book_rounded,
                  color: Colors.white,
                  size: 38,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Assalamu’alaikum!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Selamat datang di SIMAHFAL Al-Ma’arif.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Sistem Informasi Manajemen Hafalan Al-Qur’an',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          Text(
            'Ringkasan Data',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 14),

          if (_memuat)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: CircularProgressIndicator(),
              ),
            )
          else if (_error != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(_error!),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _muatRingkasan,
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            )
          else
            Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _KartuRingkasan(
                        judul: 'Jumlah Santri',
                        jumlah: _jumlahSantri,
                        ikon: Icons.people_alt_outlined,
                        warna: Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _KartuRingkasan(
                        judul: 'Jumlah Tugas',
                        jumlah: _jumlahTugas,
                        ikon: Icons.assignment_outlined,
                        warna: Colors.orange,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _KartuRingkasan(
                  judul: 'Tugas Belum Selesai',
                  jumlah: _tugasBelumSelesai,
                  ikon: Icons.pending_actions_outlined,
                  warna: Colors.deepOrange,
                  lebarPenuh: true,
                ),
              ],
            ),

          const SizedBox(height: 26),

          Text(
            'Menu Utama',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          _MenuDashboard(
            ikon: Icons.people_alt_outlined,
            judul: 'Data Santri',
            deskripsi: 'Kelola informasi dan data santri.',
            onTap: () => widget.onNavigate(1),
          ),

          _MenuDashboard(
            ikon: Icons.fact_check_outlined,
            judul: 'Presensi Santri',
            deskripsi: 'Catat dan pantau kehadiran santri.',
            onTap: () => widget.onNavigate(2),
          ),

          _MenuDashboard(
            ikon: Icons.menu_book_outlined,
            judul: 'Tugas Rumah',
            deskripsi: 'Kelola dan pantau tugas hafalan santri.',
            onTap: () => widget.onNavigate(3),
          ),

          const SizedBox(height: 20),

          const Center(
            child: Text(
              'SIMAHFAL Al-Ma’arif',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _KartuRingkasan extends StatelessWidget {
  final String judul;
  final int jumlah;
  final IconData ikon;
  final Color warna;
  final bool lebarPenuh;

  const _KartuRingkasan({
    required this.judul,
    required this.jumlah,
    required this.ikon,
    required this.warna,
    this.lebarPenuh = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: warna.withValues(alpha: 0.12),
              child: Icon(
                ikon,
                color: warna,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    judul,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    jumlah.toString(),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuDashboard extends StatelessWidget {
  final IconData ikon;
  final String judul;
  final String deskripsi;
  final VoidCallback onTap;

  const _MenuDashboard({
    required this.ikon,
    required this.judul,
    required this.deskripsi,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          child: Icon(ikon),
        ),
        title: Text(
          judul,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(deskripsi),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
