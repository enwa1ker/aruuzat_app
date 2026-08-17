import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/mock_data.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/widgets.dart';

class OwnerMastersTab extends StatelessWidget {
  const OwnerMastersTab({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Мастера', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                TextButton.icon(
                  onPressed: () => _openAddMasterSheet(context),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Добавить'),
                ),
              ],
            ),
          ),
          Expanded(
            child: appState.masterProfiles.isEmpty
                ? const EmptyState(icon: Icons.groups_rounded, text: 'В салоне пока нет мастеров.')
                : ListView(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    children: appState.masterProfiles.map((m) {
                      final user = appState.userById(m.userId)!;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 12, offset: Offset(0, 5))],
                        ),
                        child: Row(
                          children: [
                            InitialsAvatar(initials: user.initials, color: m.color, size: 46),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(user.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                                  const SizedBox(height: 2),
                                  Text('${m.specialty} · ${user.phone}', style: const TextStyle(fontSize: 11, color: AppColors.inkSoft)),
                                  const SizedBox(height: 2),
                                  Row(children: [
                                    const Icon(Icons.star_rounded, size: 13, color: AppColors.gold),
                                    Text(' ${m.rating}', style: const TextStyle(fontSize: 11, color: AppColors.gold, fontWeight: FontWeight.w700)),
                                  ]),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => _confirmDelete(context, appState, m.userId, user.name),
                              icon: const Icon(Icons.delete_outline_rounded, color: AppColors.danger, size: 20),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, AppState appState, String masterId, String name) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Удалить мастера?'),
        content: Text('«$name» и все его услуги будут удалены из салона.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Отмена')),
          TextButton(
            onPressed: () {
              appState.deleteMaster(masterId);
              Navigator.pop(context);
            },
            child: const Text('Удалить', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
  }

  void _openAddMasterSheet(BuildContext context) {
    final name = TextEditingController();
    final phone = TextEditingController();
    final pass = TextEditingController();
    final specialty = TextEditingController();
    final bio = TextEditingController();
    String categoryId = serviceCategories.first.id;
    String? error;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setModalState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(sheetContext).viewInsets.bottom),
          child: Container(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 30),
            decoration: const BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Новый мастер', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 16),
                TextField(controller: name, decoration: const InputDecoration(labelText: 'Имя и фамилия')),
                const SizedBox(height: 12),
                TextField(controller: specialty, decoration: const InputDecoration(labelText: 'Специализация')),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: categoryId,
                  decoration: const InputDecoration(labelText: 'Категория услуг'),
                  items: serviceCategories.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
                  onChanged: (v) => setModalState(() => categoryId = v!),
                ),
                const SizedBox(height: 12),
                TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Номер телефона (логин)')),
                const SizedBox(height: 12),
                TextField(controller: pass, decoration: const InputDecoration(labelText: 'Пароль для входа')),
                const SizedBox(height: 12),
                TextField(controller: bio, maxLines: 2, decoration: const InputDecoration(labelText: 'О мастере (необязательно)')),
                if (error != null) ...[
                  const SizedBox(height: 10),
                  Text(error!, style: const TextStyle(color: AppColors.danger, fontSize: 12.5)),
                ],
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: () {
                    if (name.text.trim().isEmpty || phone.text.trim().isEmpty || pass.text.trim().isEmpty || specialty.text.trim().isEmpty) {
                      setModalState(() => error = 'Заполните имя, специализацию, телефон и пароль');
                      return;
                    }
                    context.read<AppState>().addMaster(
                          name: name.text.trim(),
                          phone: phone.text.trim(),
                          password: pass.text.trim(),
                          specialty: specialty.text.trim(),
                          categoryId: categoryId,
                          bio: bio.text.trim(),
                        );
                    Navigator.pop(sheetContext);
                  },
                  child: const Text('Добавить мастера'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
