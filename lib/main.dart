import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'models/models.dart';
import 'screens/auth/login_screen.dart';
import 'screens/client/client_shell.dart';
import 'screens/master/master_shell.dart';
import 'screens/owner/owner_shell.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const AruuzatApp());
}

class AruuzatApp extends StatelessWidget {
  const AruuzatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppState(),
      child: MaterialApp(
        title: 'Аруузат',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        home: const AuthGate(),
      ),
    );
  }
}

/// Корневой переключатель интерфейса.
///
/// Пока никто не вошёл в аккаунт — показываем экран входа.
/// После входа показываем интерфейс, соответствующий роли пользователя:
/// клиент, мастер или владелец салона. Кнопка «Выйти» в любом из трёх
/// интерфейсов сбрасывает currentUser в AppState, и это дерево виджетов
/// само возвращает пользователя на экран входа — без ручной навигации.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AppState>().currentUser;
    if (user == null) return const LoginScreen();
    switch (user.role) {
      case UserRole.client:
        return const ClientShell();
      case UserRole.master:
        return const MasterShell();
      case UserRole.owner:
        return const OwnerShell();
    }
  }
}
