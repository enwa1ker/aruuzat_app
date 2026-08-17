import 'package:flutter/material.dart';
import 'client_tabs.dart';

class ClientShell extends StatefulWidget {
  const ClientShell({super.key});

  @override
  State<ClientShell> createState() => _ClientShellState();
}

class _ClientShellState extends State<ClientShell> {
  int _index = 0;

  static const _tabs = [
    ClientHomeTab(),
    ClientServicesTab(),
    ClientMastersTab(),
    ClientProfileTab(),
  ];

  void goToTab(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ClientNav(
        goToTab: goToTab,
        child: IndexedStack(index: _index, children: _tabs),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Главная'),
          BottomNavigationBarItem(icon: Icon(Icons.grid_view_rounded), label: 'Услуги'),
          BottomNavigationBarItem(icon: Icon(Icons.people_alt_rounded), label: 'Мастера'),
          BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Профиль'),
        ],
      ),
    );
  }
}

/// Позволяет дочерним вкладкам переключаться (например, «Услуги» → «Все →»).
class ClientNav extends InheritedWidget {
  final void Function(int) goToTab;
  const ClientNav({super.key, required this.goToTab, required super.child});

  static ClientNav? of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<ClientNav>();

  @override
  bool updateShouldNotify(ClientNav oldWidget) => false;
}
