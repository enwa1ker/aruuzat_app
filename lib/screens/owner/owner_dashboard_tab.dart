import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/widgets.dart';

class OwnerDashboardTab extends StatelessWidget {
  const OwnerDashboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final recent = appState.appointments.take(5).toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Обзор салона', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              GestureDetector(
                onTap: () => appState.logout(),
                child: Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.line)),
                  child: const Icon(Icons.logout_rounded, size: 18, color: AppColors.danger),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: 1.5,
            children: [
              _StatCard(label: 'Выручка', value: '${appState.totalRevenue} сом', icon: Icons.payments_rounded, color: AppColors.plum),
              _StatCard(label: 'Ожидают решения', value: '${appState.pendingRequestsCount}', icon: Icons.pending_actions_rounded, color: AppColors.rose),
              _StatCard(label: 'Активных мастеров', value: '${appState.activeMastersCount}', icon: Icons.groups_rounded, color: AppColors.sage),
              _StatCard(label: 'Всего записей', value: '${appState.totalBookings}', icon: Icons.event_note_rounded, color: AppColors.gold),
            ],
          ),
          const SectionHeader(title: 'Последние записи'),
          if (recent.isEmpty)
            const EmptyState(icon: Icons.event_note_rounded, text: 'Записей пока нет — салон только открылся.')
          else
            ...recent.map((a) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 12, offset: Offset(0, 5))],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(a.serviceName, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                            const SizedBox(height: 3),
                            Text('${a.clientName} → ${a.masterName}', style: const TextStyle(fontSize: 11.5, color: AppColors.inkSoft)),
                            const SizedBox(height: 2),
                            Text('${formatDateLabel(a.dateTime)} · ${formatTime(a.dateTime)}', style: const TextStyle(fontSize: 11, color: AppColors.inkSoft)),
                          ],
                        ),
                      ),
                      StatusBadge(status: a.status),
                    ],
                  ),
                )),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _StatCard({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 14, offset: Offset(0, 6))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const Spacer(),
          Text(value, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 10.5, color: AppColors.inkSoft)),
        ],
      ),
    );
  }
}
