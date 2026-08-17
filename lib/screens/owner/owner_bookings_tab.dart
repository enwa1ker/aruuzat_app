import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/widgets.dart';

class OwnerBookingsTab extends StatefulWidget {
  const OwnerBookingsTab({super.key});

  @override
  State<OwnerBookingsTab> createState() => _OwnerBookingsTabState();
}

class _OwnerBookingsTabState extends State<OwnerBookingsTab> {
  AppointmentStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final all = List<Appointment>.from(appState.appointments)..sort((a, b) => b.dateTime.compareTo(a.dateTime));
    final list = _filter == null ? all : all.where((a) => a.status == _filter).toList();

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 18, 20, 10),
            child: Text('Все записи', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          ),
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                _chip('Все', null),
                _chip('Ожидают', AppointmentStatus.pending),
                _chip('Подтверждены', AppointmentStatus.confirmed),
                _chip('Завершены', AppointmentStatus.completed),
                _chip('Отменены', AppointmentStatus.cancelled),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: list.isEmpty
                ? const EmptyState(icon: Icons.event_note_rounded, text: 'В этой категории записей нет.')
                : ListView(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    children: list.map((a) => AppointmentCard(
                          appointment: a,
                          subtitle: '${a.clientName} → ${a.masterName}',
                          actions: a.status == AppointmentStatus.pending
                              ? [
                                  SmallActionButton(label: 'Подтвердить', onTap: () => appState.confirmAppointment(a.id)),
                                  SmallActionButton(label: 'Отклонить', filled: false, color: AppColors.danger, onTap: () => appState.declineAppointment(a.id)),
                                ]
                              : a.status == AppointmentStatus.confirmed
                                  ? [SmallActionButton(label: 'Завершить', onTap: () => appState.completeAppointment(a.id))]
                                  : [],
                        )).toList(),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, AppointmentStatus? status) {
    final active = _filter == status;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () => setState(() => _filter = status),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? AppColors.plumDeep : AppColors.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: active ? AppColors.plumDeep : AppColors.line),
          ),
          child: Text(label, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: active ? Colors.white : AppColors.inkSoft)),
        ),
      ),
    );
  }
}
