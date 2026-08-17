import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/widgets.dart';

class BookingScreen extends StatefulWidget {
  final Service service;
  final String? preselectedMasterId;

  const BookingScreen({super.key, required this.service, this.preselectedMasterId});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  MasterProfile? _master;
  int _dayIndex = 0;
  String? _time;
  bool _confirmed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_master != null) return;
    final eligibleMasters = context.read<AppState>().mastersForCategory(widget.service.categoryId);
    if (eligibleMasters.isEmpty) return;
    _master = eligibleMasters.firstWhere(
      (m) => m.userId == (widget.preselectedMasterId ?? ''),
      orElse: () => eligibleMasters.first,
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final eligibleMasters = appState.mastersForCategory(widget.service.categoryId);
    if (_master == null && eligibleMasters.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.bg,
        appBar: AppBar(title: const Text('Запись на услугу')),
        body: const EmptyState(icon: Icons.event_busy_rounded, text: 'Нет доступных мастеров для этой услуги'),
      );
    }

    final master = _master!;
    final days = nextSevenDays();
    final selectedDay = days[_dayIndex];

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(title: const Text('Запись на услугу')),
      body: _confirmed ? _SuccessView(masterName: appState.userById(master.userId)!.name, dayLabel: formatDateLabel(selectedDay), time: _time!)
          : SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16),
                              boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 14, offset: Offset(0, 6))]),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(widget.service.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
                              const SizedBox(height: 4),
                              Text('${widget.service.durationMin} мин · ${widget.service.price} сом', style: const TextStyle(color: AppColors.inkSoft, fontSize: 12.5)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text('Мастер', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 10),
                        ...eligibleMasters.map((m) {
                          final mu = appState.userById(m.userId)!;
                          final selected = master.userId == m.userId;
                          return GestureDetector(
                            onTap: () => setState(() { _master = m; _time = null; }),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                color: selected ? const Color(0xFFFFF7EA) : AppColors.card,
                                border: Border.all(color: selected ? AppColors.gold : AppColors.line, width: 1.4),
                              ),
                              child: Row(children: [
                                InitialsAvatar(initials: mu.initials, color: m.color, size: 42),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(mu.name, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
                                      Text('★ ${m.rating} · ${m.specialty}', style: const TextStyle(fontSize: 11, color: AppColors.inkSoft)),
                                    ],
                                  ),
                                ),
                              ]),
                            ),
                          );
                        }),
                        const SizedBox(height: 10),
                        const Text('Дата', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 68,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: days.length,
                            itemBuilder: (context, i) {
                              final d = days[i];
                              final selected = _dayIndex == i;
                              return GestureDetector(
                                onTap: () => setState(() { _dayIndex = i; _time = null; }),
                                child: Container(
                                  width: 52,
                                  margin: const EdgeInsets.only(right: 9),
                                  decoration: BoxDecoration(
                                    color: selected ? AppColors.plumDeep : AppColors.card,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: selected ? AppColors.plumDeep : AppColors.line),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(weekdayShort(d), style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: selected ? Colors.white : AppColors.inkSoft)),
                                      const SizedBox(height: 3),
                                      Text('${d.day}', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: selected ? Colors.white : AppColors.ink)),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Text('Время', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 10),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, mainAxisSpacing: 9, crossAxisSpacing: 9, childAspectRatio: 2.1),
                          itemCount: workingTimeSlots.length,
                          itemBuilder: (context, i) {
                            final t = workingTimeSlots[i];
                            final dt = combineDayAndTime(selectedDay, t);
                            final taken = appState.isSlotTaken(masterId: master.userId, dateTime: dt);
                            final selected = _time == t;
                            return GestureDetector(
                              onTap: taken ? null : () => setState(() => _time = t),
                              child: Container(
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: selected ? AppColors.plumDeep : AppColors.card,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: selected ? AppColors.plumDeep : AppColors.line),
                                ),
                                child: Text(
                                  t,
                                  style: TextStyle(
                                    fontSize: 12.5, fontWeight: FontWeight.w700,
                                    color: taken ? AppColors.inkSoft.withOpacity(0.4) : (selected ? Colors.white : AppColors.ink),
                                    decoration: taken ? TextDecoration.lineThrough : null,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _time == null ? null : () {
                          appState.createAppointment(
                            service: widget.service,
                            master: master,
                            dateTime: combineDayAndTime(selectedDay, _time!),
                          );
                          setState(() => _confirmed = true);
                        },
                        child: Text(_time == null ? 'Выберите время' : 'Подтвердить запись · ${widget.service.price} сом'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _SuccessView extends StatelessWidget {
  final String masterName;
  final String dayLabel;
  final String time;
  const _SuccessView({required this.masterName, required this.dayLabel, required this.time});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84, height: 84,
              decoration: BoxDecoration(color: const Color(0xFFEAF0E5), borderRadius: BorderRadius.circular(42)),
              child: const Icon(Icons.check_rounded, color: AppColors.sage, size: 40),
            ),
            const SizedBox(height: 20),
            const Text('Запись отправлена!', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Text(
              '$masterName · $dayLabel, $time\nМастер подтвердит запись в ближайшее время',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AppColors.inkSoft, height: 1.55),
            ),
            const SizedBox(height: 26),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
                child: const Text('Готово'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
