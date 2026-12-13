
import 'package:flutter/material.dart';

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
      const _DashboardTab(),
      const SantriTab(),
      const PresensiTab(),
      const TugasTab(),
      const SettingsScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_judul[_index]),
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

class _DashboardTab extends StatelessWidget {
  const _DashboardTab();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Selamat Datang!',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        const Text(
          "Sistem Informasi Manajemen Hafalan "
              "Al-Qur'an Al-Ma'arif.",
        ),
        const SizedBox(height: 24),
        const Card(
          child: ListTile(
            leading: Icon(Icons.people_alt_outlined),
            title: Text('Data Santri'),
            subtitle: Text('Kelola data santri pesantren'),
          ),
        ),
        const Card(
          child: ListTile(
            leading: Icon(Icons.fact_check_outlined),
            title: Text('Presensi'),
            subtitle: Text('Catat kehadiran santri'),
          ),
        ),
        const Card(
          child: ListTile(
            leading: Icon(Icons.menu_book_outlined),
            title: Text('Tugas Rumah'),
            subtitle: Text('Pantau tugas hafalan santri'),
          ),
        ),
      ],
    );
  }
}
