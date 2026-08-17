import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/mock_data.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/widgets.dart';
import 'booking_screen.dart';
import 'client_shell.dart';
import 'master_detail_screen.dart';

// =========================================================== HOME
class ClientHomeTab extends StatelessWidget {
  const ClientHomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final user = appState.currentUser!;
    final firstName = user.name.split(' ').first;
    final upcoming = appState
        .appointmentsForClient(user.id)
        .where((a) => a.status == AppointmentStatus.pending || a.status == AppointmentStatus.confirmed)
        .toList();
    upcoming.sort((a, b) => a.dateTime.compareTo(b.dateTime));
    final nextAppt = upcoming.isNotEmpty ? upcoming.first : null;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          _Hero(firstName: firstName),
          const SizedBox(height: 20),
          _Promo(),
          const SectionHeader(title: 'Категории'),
          SizedBox(
            height: 96,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: serviceCategories.length,
              itemBuilder: (context, i) {
                final c = serviceCategories[i];
                return GestureDetector(
                  onTap: () {
                    appState.setPendingCategoryFilter(c.id);
                    ClientNav.of(context)?.goToTab(1);
                  },
                  child: Container(
                    width: 74,
                    margin: const EdgeInsets.only(right: 10),
                    child: Column(
                      children: [
                        Container(
                          width: 56, height: 56,
                          decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(18),
                              boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 14, offset: Offset(0, 6))]),
                          child: Icon(c.icon, color: AppColors.plum, size: 24),
                        ),
                        const SizedBox(height: 7),
                        Text(c.name, textAlign: TextAlign.center, maxLines: 2, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: AppColors.inkSoft)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          if (nextAppt != null) ...[
            const SectionHeader(title: 'Ближайшая запись'),
            _NextApptCard(appointment: nextAppt),
          ],
          SectionHeader(title: 'Мастера салона', onSeeAll: () => ClientNav.of(context)?.goToTab(2)),
          SizedBox(
            height: 172,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: appState.masterProfiles.length > 4 ? 4 : appState.masterProfiles.length,
              itemBuilder: (context, i) {
                final m = appState.masterProfiles[i];
                final mu = appState.userById(m.userId)!;
                return Padding(
                  padding: const EdgeInsets.only(right: 14),
                  child: MasterCardTile(
                    name: mu.name.split(' ').first,
                    role: m.specialty,
                    rating: m.rating,
                    color: m.color,
                    initials: mu.initials,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MasterDetailScreen(masterId: m.userId))),
                  ),
                );
              },
            ),
          ),
          SectionHeader(title: 'Популярные услуги', onSeeAll: () => ClientNav.of(context)?.goToTab(1)),
          ...appState.services.take(3).map((s) => ServiceListTile(
                service: s,
                categoryIcon: categoryById(s.categoryId).icon,
                masterName: appState.userById(s.masterId)!.name.split(' ').first,
                onBook: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BookingScreen(service: s))),
              )),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  final String firstName;
  const _Hero({required this.firstName});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 34),
      decoration: const BoxDecoration(
        gradient: LinearGradient(colors: [AppColors.plumDeep, AppColors.plum], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(children: const [
                Icon(Icons.spa_rounded, color: AppColors.goldSoft, size: 22),
                SizedBox(width: 8),
                Text('Аруузат', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
              ]),
              GestureDetector(
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Пока новых уведомлений нет'))),
                child: Container(
                  width: 38, height: 38,
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.12), borderRadius: BorderRadius.circular(19)),
                  child: const Icon(Icons.notifications_none_rounded, color: Colors.white, size: 19),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text('Кутман таң,\n$firstName!', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700, height: 1.25)),
          const SizedBox(height: 4),
          const Text('Готовы к новому образу на этой неделе?', style: TextStyle(color: Color(0xFFE7D3DE), fontSize: 13)),
        ],
      ),
    );
  }
}

class _Promo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: const Offset(0, -18),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [AppColors.goldSoft, AppColors.rose], begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Скидка 15% на первый визит', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.plumDeep)),
            const SizedBox(height: 5),
            const Text('Действует на все услуги для новых гостей салона', style: TextStyle(fontSize: 12, color: Color(0xFF5B3A2E))),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(color: AppColors.plumDeep, borderRadius: BorderRadius.circular(20)),
              child: const Text('Промокод ARUUZAT15', style: TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }
}

class _NextApptCard extends StatelessWidget {
  final Appointment appointment;
  const _NextApptCard({required this.appointment});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: AppColors.plumDeep, borderRadius: BorderRadius.circular(22)),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.12), borderRadius: BorderRadius.circular(14)),
            child: Column(children: [
              Text('${appointment.dateTime.day}', style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w700)),
              Text(monthShort(appointment.dateTime), style: const TextStyle(color: AppColors.goldSoft, fontSize: 10.5)),
            ]),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(appointment.serviceName, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
                const SizedBox(height: 3),
                Text('${appointment.masterName} · ${formatTime(appointment.dateTime)}', style: const TextStyle(color: Color(0xFFDCC7D3), fontSize: 12)),
              ],
            ),
          ),
          StatusBadge(status: appointment.status),
        ],
      ),
    );
  }
}

// =========================================================== SERVICES
class ClientServicesTab extends StatefulWidget {
  const ClientServicesTab({super.key});

  @override
  State<ClientServicesTab> createState() => _ClientServicesTabState();
}

class _ClientServicesTabState extends State<ClientServicesTab> {
  final _searchCtrl = TextEditingController();
  String _category = 'all';

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    if (appState.pendingCategoryFilter != null) {
      _category = appState.pendingCategoryFilter!;
      // сбрасываем разово, чтобы не мешать ручному выбору пользователя дальше
      WidgetsBinding.instance.addPostFrameCallback((_) => appState.setPendingCategoryFilter(null));
    }

    final query = _searchCtrl.text.toLowerCase();
    final list = appState.services.where((s) {
      final matchesCat = _category == 'all' || s.categoryId == _category;
      final matchesQuery = s.name.toLowerCase().contains(query);
      return matchesCat && matchesQuery;
    }).toList();

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Услуги', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                const SizedBox(height: 14),
                TextField(
                  controller: _searchCtrl,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(hintText: 'Маникюр, окрашивание...', prefixIcon: Icon(Icons.search_rounded, size: 20)),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
              children: [
                _FilterChip(label: 'Все', selected: _category == 'all', onTap: () => setState(() => _category = 'all')),
                ...serviceCategories.map((c) => _FilterChip(label: c.name, selected: _category == c.id, onTap: () => setState(() => _category = c.id))),
              ],
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? const EmptyState(icon: Icons.search_off_rounded, text: 'Ничего не найдено. Попробуйте другой запрос.')
                : ListView(
                    padding: const EdgeInsets.only(top: 4, bottom: 24),
                    children: list
                        .map((s) => ServiceListTile(
                              service: s,
                              categoryIcon: categoryById(s.categoryId).icon,
                              masterName: appState.userById(s.masterId)!.name.split(' ').first,
                              onBook: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BookingScreen(service: s))),
                            ))
                        .toList(),
                  ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _FilterChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.plumDeep : AppColors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? AppColors.plumDeep : AppColors.line),
        ),
        child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: selected ? Colors.white : AppColors.inkSoft)),
      ),
    );
  }
}

// =========================================================== MASTERS
class ClientMastersTab extends StatelessWidget {
  const ClientMastersTab({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 4),
            child: Text('Мастера', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text('${appState.masterProfiles.length} специалистов ждут вас в салоне', style: const TextStyle(fontSize: 12.5, color: AppColors.inkSoft)),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 14, crossAxisSpacing: 14, childAspectRatio: 0.82),
              itemCount: appState.masterProfiles.length,
              itemBuilder: (context, i) {
                final m = appState.masterProfiles[i];
                final mu = appState.userById(m.userId)!;
                return MasterCardTile(
                  name: mu.name,
                  role: m.specialty,
                  rating: m.rating,
                  color: m.color,
                  initials: mu.initials,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MasterDetailScreen(masterId: m.userId))),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// =========================================================== PROFILE
class ClientProfileTab extends StatefulWidget {
  const ClientProfileTab({super.key});

  @override
  State<ClientProfileTab> createState() => _ClientProfileTabState();
}

class _ClientProfileTabState extends State<ClientProfileTab> {
  bool _showUpcoming = true;

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final user = appState.currentUser!;
    final all = appState.appointmentsForClient(user.id);
    final upcoming = all.where((a) => a.status == AppointmentStatus.pending || a.status == AppointmentStatus.confirmed).toList();
    final history = all.where((a) => a.status == AppointmentStatus.completed || a.status == AppointmentStatus.cancelled).toList();
    final list = _showUpcoming ? upcoming : history;
    final completedCount = all.where((a) => a.status == AppointmentStatus.completed).length;
    final bonus = completedCount * 45 + 40;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          const Padding(padding: EdgeInsets.fromLTRB(20, 16, 20, 4), child: Text('Профиль', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700))),
          const SizedBox(height: 14),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: AppColors.plumDeep, borderRadius: BorderRadius.circular(22)),
            child: Row(children: [
              InitialsAvatar(initials: user.initials, color: AppColors.gold, size: 54),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.name, style: const TextStyle(color: Colors.white, fontSize: 15.5, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 3),
                    Text(user.phone, style: const TextStyle(color: Color(0xFFDCC7D3), fontSize: 12)),
                  ],
                ),
              ),
            ]),
          ),
          const SizedBox(height: 14),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(18),
                boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 16, offset: Offset(0, 8))]),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  const Text('Бонусный счёт', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.inkSoft)),
                  Text('$bonus баллов', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17, color: AppColors.plum)),
                ]),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(value: (bonus % 200) / 200, minHeight: 8, backgroundColor: AppColors.line, valueColor: const AlwaysStoppedAnimation(AppColors.gold)),
                ),
                const SizedBox(height: 8),
                const Text('Копите баллы за визиты и обменивайте на услуги', style: TextStyle(fontSize: 11, color: AppColors.inkSoft)),
              ],
            ),
          ),
          Container(
            margin: const EdgeInsets.fromLTRB(20, 22, 20, 12),
            child: Row(children: [
              _ProfileTabButton(label: 'Предстоящие', selected: _showUpcoming, onTap: () => setState(() => _showUpcoming = true)),
              const SizedBox(width: 22),
              _ProfileTabButton(label: 'История', selected: !_showUpcoming, onTap: () => setState(() => _showUpcoming = false)),
            ]),
          ),
          if (list.isEmpty)
            const EmptyState(icon: Icons.event_note_rounded, text: 'Здесь пока пусто. Запишитесь на первую процедуру!')
          else
            ...list.map((a) => AppointmentCard(
                  appointment: a,
                  subtitle: a.masterName,
                  actions: (a.status == AppointmentStatus.pending || a.status == AppointmentStatus.confirmed)
                      ? [
                          SmallActionButton(
                            label: 'Отменить запись',
                            filled: false,
                            color: AppColors.danger,
                            onTap: () => appState.cancelAppointment(a.id),
                          ),
                        ]
                      : [],
                )),
          const SizedBox(height: 10),
          const Divider(height: 1),
          _SettingsRow(icon: Icons.notifications_none_rounded, label: 'Уведомления'),
          _SettingsRow(icon: Icons.credit_card_rounded, label: 'Способы оплаты'),
          _SettingsRow(icon: Icons.support_agent_rounded, label: 'Поддержка'),
          _SettingsRow(icon: Icons.info_outline_rounded, label: 'О салоне «Аруузат»'),
          _SettingsRow(
            icon: Icons.logout_rounded,
            label: 'Выйти',
            danger: true,
            onTap: () => appState.logout(),
          ),
        ],
      ),
    );
  }
}

class _ProfileTabButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _ProfileTabButton({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Text(label, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: selected ? AppColors.plumDeep : AppColors.inkSoft)),
          const SizedBox(height: 8),
          Container(height: 2, width: 60, color: selected ? AppColors.plumDeep : Colors.transparent),
        ],
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool danger;
  final VoidCallback? onTap;
  const _SettingsRow({required this.icon, required this.label, this.danger = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppColors.danger : AppColors.plum;
    return InkWell(
      onTap: onTap ?? () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Раздел «$label» в разработке'))),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        child: Row(children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 14),
          Expanded(child: Text(label, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: danger ? AppColors.danger : AppColors.ink))),
        ]),
      ),
    );
  }
}
