import 'package:flutter/material.dart';
import 'owner_bookings_tab.dart';
import 'owner_dashboard_tab.dart';
import 'owner_masters_tab.dart';
import 'owner_services_tab.dart';

class OwnerShell extends StatefulWidget {
  const OwnerShell({super.key});

  @override
  State<OwnerShell> createState() => _OwnerShellState();
}

class _OwnerShellState extends State<OwnerShell> {
  int _index = 0;

  static const _tabs = [
    OwnerDashboardTab(),
    OwnerMastersTab(),
    OwnerServicesTab(),
    OwnerBookingsTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _tabs),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard_rounded), label: 'Дашборд'),
          BottomNavigationBarItem(icon: Icon(Icons.people_alt_rounded), label: 'Мастера'),
          BottomNavigationBarItem(icon: Icon(Icons.grid_view_rounded), label: 'Услуги'),
          BottomNavigationBarItem(icon: Icon(Icons.event_note_rounded), label: 'Записи'),
        ],
      ),
    );
  }
}
