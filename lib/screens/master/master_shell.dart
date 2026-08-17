import 'package:flutter/material.dart';
import 'master_tabs.dart';

class MasterShell extends StatefulWidget {
  const MasterShell({super.key});

  @override
  State<MasterShell> createState() => _MasterShellState();
}

class _MasterShellState extends State<MasterShell> {
  int _index = 0;

  static const _tabs = [
    MasterRequestsTab(),
    MasterScheduleTab(),
    MasterProfileTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _tabs),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.inbox_rounded), label: 'Заявки'),
          BottomNavigationBarItem(icon: Icon(Icons.event_available_rounded), label: 'Расписание'),
          BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Профиль'),
        ],
      ),
    );
  }
}
