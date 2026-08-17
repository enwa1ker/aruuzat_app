import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/widgets.dart';

// =========================================================== REQUESTS
/// Новые заявки на запись — мастер подтверждает или отклоняет.
class MasterRequestsTab extends StatelessWidget {
  const MasterRequestsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final me = appState.currentUser!;
    final pending = appState.appointmentsForMaster(me.id).where((a) => a.status == AppointmentStatus.pending).toList();

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 18, 20, 4),
            child: Text('Новые заявки', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
            child: Text('${pending.length} ожидают вашего решения', style: const TextStyle(fontSize: 12.5, color: AppColors.inkSoft)),
          ),
          Expanded(
            child: pending.isEmpty
                ? const EmptyState(icon: Icons.inbox_rounded, text: 'Новых заявок пока нет. Загляните позже.')
                : ListView(
                    padding: const EdgeInsets.only(top: 6, bottom: 24),
                    children: pending.map((a) => AppointmentCard(
                          appointment: a,
                          subtitle: 'Клиент: ${a.clientName}',
                          actions: [
                            SmallActionButton(label: 'Подтвердить', onTap: () => appState.confirmAppointment(a.id)),
                            SmallActionButton(label: 'Отклонить', filled: false, color: AppColors.danger, onTap: () => appState.declineAppointment(a.id)),
                          ],
                        )).toList(),
                  ),
          ),
        ],
      ),
    );
  }
}

// =========================================================== SCHEDULE
class MasterScheduleTab extends StatelessWidget {
  const MasterScheduleTab({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final me = appState.currentUser!;
    final upcoming = appState.appointmentsForMaster(me.id).where((a) => a.status == AppointmentStatus.confirmed).toList();
    final past = appState.appointmentsForMaster(me.id).where((a) => a.status == AppointmentStatus.completed).toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          const Padding(padding: EdgeInsets.fromLTRB(20, 18, 20, 12), child: Text('Расписание', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700))),
          const SectionHeader(title: 'Подтверждённые записи'),
          if (upcoming.isEmpty)
            const EmptyState(icon: Icons.event_available_rounded, text: 'Подтверждённых записей пока нет')
          else
            ...upcoming.map((a) => AppointmentCard(
                  appointment: a,
                  subtitle: 'Клиент: ${a.clientName}',
                  actions: [
                    SmallActionButton(label: 'Отметить как завершено', onTap: () => appState.completeAppointment(a.id)),
                  ],
                )),
          if (past.isNotEmpty) ...[
            const SectionHeader(title: 'Завершённые'),
            ...past.map((a) => AppointmentCard(appointment: a, subtitle: 'Клиент: ${a.clientName}')),
          ],
        ],
      ),
    );
  }
}

// =========================================================== PROFILE
class MasterProfileTab extends StatelessWidget {
  const MasterProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final me = appState.currentUser!;
    final profile = appState.masterProfileById(me.id)!;
    final myAppointments = appState.appointmentsForMaster(me.id);
    final completed = myAppointments.where((a) => a.status == AppointmentStatus.completed).length;
    final earned = myAppointments.where((a) => a.status == AppointmentStatus.completed).fold(0, (s, a) => s + a.price);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          const Padding(padding: EdgeInsets.fromLTRB(20, 18, 20, 14), child: Text('Профиль мастера', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700))),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: AppColors.plumDeep, borderRadius: BorderRadius.circular(22)),
            child: Row(children: [
              InitialsAvatar(initials: me.initials, color: profile.color, size: 58),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(me.name, style: const TextStyle(color: Colors.white, fontSize: 15.5, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 3),
                    Text(profile.specialty, style: const TextStyle(color: Color(0xFFDCC7D3), fontSize: 12)),
                    const SizedBox(height: 5),
                    Row(children: [
                      const Icon(Icons.star_rounded, size: 15, color: AppColors.gold),
                      Text(' ${profile.rating}', style: const TextStyle(color: AppColors.goldSoft, fontSize: 12, fontWeight: FontWeight.w700)),
                    ]),
                  ],
                ),
              ),
            ]),
          ),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: _StatCard(label: 'Завершено услуг', value: '$completed')),
            const SizedBox(width: 12),
            Expanded(child: _StatCard(label: 'Заработано', value: '$earned сом')),
          ]).padded(),
          const SectionHeader(title: 'О себе'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(profile.bio, style: const TextStyle(fontSize: 13, color: AppColors.inkSoft, height: 1.55)),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.danger,
                  side: const BorderSide(color: AppColors.danger),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () => appState.logout(),
                child: const Text('Выйти', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  const _StatCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16),
          boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 14, offset: Offset(0, 6))]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.plum)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.inkSoft)),
        ],
      ),
    );
  }
}

extension _PaddedRow on Row {
  Widget padded() => Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: this);
}
