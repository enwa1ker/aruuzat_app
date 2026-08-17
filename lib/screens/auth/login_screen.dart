import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  String? _error;
  bool _loading = false;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _error = null;
      _loading = true;
    });
    await Future.delayed(const Duration(milliseconds: 250)); // имитация запроса
    if (!mounted) return;
    final error = context.read<AppState>().login(_phoneCtrl.text, _passCtrl.text);
    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = error;
    });
  }

  void _fill(String phone, String pass) {
    _phoneCtrl.text = phone;
    _passCtrl.text = pass;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(28, 40, 28, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 56, height: 56,
                decoration: BoxDecoration(color: AppColors.plumDeep, borderRadius: BorderRadius.circular(18)),
                child: const Icon(Icons.spa_rounded, color: AppColors.goldSoft, size: 28),
              ),
              const SizedBox(height: 24),
              const Text('Аруузат', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              const Text('Салон красоты — вход в аккаунт', style: TextStyle(color: AppColors.inkSoft, fontSize: 13.5)),
              const SizedBox(height: 32),
              const Text('Телефон', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              TextField(controller: _phoneCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(hintText: '0555123456')),
              const SizedBox(height: 16),
              const Text('Пароль', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              TextField(controller: _passCtrl, obscureText: true, decoration: const InputDecoration(hintText: '••••')),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: const TextStyle(color: AppColors.danger, fontSize: 12.5, fontWeight: FontWeight.w600)),
              ],
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loading ? null : _submit,
                  child: _loading
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Text('Войти'),
                ),
              ),
              const SizedBox(height: 14),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen())),
                  child: const Text('Нет аккаунта? Зарегистрироваться', style: TextStyle(color: AppColors.plum, fontWeight: FontWeight.w700, fontSize: 12.5)),
                ),
              ),
              const SizedBox(height: 28),
              _DemoAccountsCard(onPick: _fill),
            ],
          ),
        ),
      ),
    );
  }
}

/// Подсказка с демо-доступами — удобно для проверки всех трёх ролей.
class _DemoAccountsCard extends StatelessWidget {
  final void Function(String phone, String pass) onPick;
  const _DemoAccountsCard({required this.onPick});

  @override
  Widget build(BuildContext context) {
    Widget row(String role, String phone, String pass) => GestureDetector(
          onTap: () => onPick(phone, pass),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Expanded(child: Text(role, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700))),
                Text('$phone / $pass', style: const TextStyle(fontSize: 12, color: AppColors.inkSoft)),
              ],
            ),
          ),
        );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.line)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Демо-доступы (нажмите, чтобы подставить)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.plum)),
          const SizedBox(height: 6),
          row('Клиент', '0555123456', '1234'),
          row('Мастер', '0700111111', '1234'),
          row('Владелец', '0700000000', 'admin'),
        ],
      ),
    );
  }
}
