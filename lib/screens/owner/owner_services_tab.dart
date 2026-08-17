import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/mock_data.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/widgets.dart';

class OwnerServicesTab extends StatelessWidget {
  const OwnerServicesTab({super.key});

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
                const Text('Услуги', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                TextButton.icon(
                  onPressed: appState.masterProfiles.isEmpty ? null : () => _openAddServiceSheet(context),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Добавить'),
                ),
              ],
            ),
          ),
          Expanded(
            child: appState.services.isEmpty
                ? const EmptyState(icon: Icons.grid_view_rounded, text: 'Услуг пока нет — добавьте первую.')
                : ListView(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    children: appState.services.map((s) {
                      final master = appState.userById(s.masterId);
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
                            Container(
                              width: 42, height: 42,
                              decoration: BoxDecoration(color: const Color(0xFFF3E9DC), borderRadius: BorderRadius.circular(12)),
                              child: Icon(categoryById(s.categoryId).icon, color: AppColors.plum, size: 20),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(s.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${s.durationMin} мин · ${master?.name.split(' ').first ?? '—'} · ${s.price} сом',
                                    style: const TextStyle(fontSize: 11, color: AppColors.inkSoft),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => appState.deleteService(s.id),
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

  void _openAddServiceSheet(BuildContext context) {
    final appState = context.read<AppState>();
    final name = TextEditingController();
    final duration = TextEditingController();
    final price = TextEditingController();
    String categoryId = serviceCategories.first.id;
    String masterId = appState.masterProfiles.first.userId;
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
                const Text('Новая услуга', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 16),
                TextField(controller: name, decoration: const InputDecoration(labelText: 'Название услуги')),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: categoryId,
                  decoration: const InputDecoration(labelText: 'Категория'),
                  items: serviceCategories.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
                  onChanged: (v) => setModalState(() => categoryId = v!),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: masterId,
                  decoration: const InputDecoration(labelText: 'Мастер'),
                  items: appState.masterProfiles.map((m) {
                    final u = appState.userById(m.userId)!;
                    return DropdownMenuItem(value: m.userId, child: Text(u.name));
                  }).toList(),
                  onChanged: (v) => setModalState(() => masterId = v!),
                ),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: TextField(controller: duration, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Минуты'))),
                  const SizedBox(width: 12),
                  Expanded(child: TextField(controller: price, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Цена, сом'))),
                ]),
                if (error != null) ...[
                  const SizedBox(height: 10),
                  Text(error!, style: const TextStyle(color: AppColors.danger, fontSize: 12.5)),
                ],
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: () {
                    final d = int.tryParse(duration.text.trim()) ?? 0;
                    final p = int.tryParse(price.text.trim()) ?? 0;
                    if (name.text.trim().isEmpty || d <= 0 || p <= 0) {
                      setModalState(() => error = 'Укажите название, минуты и цену больше нуля');
                      return;
                    }
                    appState.addService(name: name.text.trim(), categoryId: categoryId, masterId: masterId, duration: d, price: p);
                    Navigator.pop(sheetContext);
                  },
                  child: const Text('Добавить услугу'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
