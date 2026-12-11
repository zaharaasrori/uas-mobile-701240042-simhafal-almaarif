
import 'package:flutter/material.dart';

import 'common.dart';
import 'placeholder.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  static const _judul = [
    'Dashboard',
    'Data Santri',
    'Presensi',
    'Tugas Rumah'
  ];

  @override
  Widget build(BuildContext context) {
    final halaman = switch (_index) {
      0 => const Center(
        child: Text("Assalamu'alaikum, Ustaz"),
      ),
      1 => const Segera(fitur: 'Data santri', hari: 'Hari 2'),
      2 => const Segera(fitur: 'Presensi', hari: 'Hari 3'),
      _ => const Segera(fitur: 'Tugas rumah', hari: 'Hari 5'),
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(_judul[_index]),
        actions: [
          IconButton(
            tooltip: 'Pengaturan',
            icon: const Icon(Icons.settings),
            onPressed: () => buka(
              context,
              const SettingsScreen(),
            ),
          ),
        ],
      ),
      body: halaman,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.people),
            label: 'Santri',
          ),
          NavigationDestination(
            icon: Icon(Icons.fact_check),
            label: 'Presensi',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment),
            label: 'Tugas',
          ),
        ],
      ),
    );
  }
}
