import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

/// Заголовок секции с опциональной ссылкой «Все →».
class SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;

  const SectionHeader({super.key, required this.title, this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          if (onSeeAll != null)
            GestureDetector(
              onTap: onSeeAll,
              child: const Text('Все →', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.plum)),
            ),
        ],
      ),
    );
  }
}

/// Круглый аватар с инициалами — вместо стоковых фото мастеров.
class InitialsAvatar extends StatelessWidget {
  final String initials;
  final Color color;
  final double size;

  const InitialsAvatar({super.key, required this.initials, required this.color, this.size = 52});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: color,
      child: Text(
        initials,
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: size * 0.32),
      ),
    );
  }
}

/// Плашка статуса записи.
class StatusBadge extends StatelessWidget {
  final AppointmentStatus status;
  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: status.color.withOpacity(0.13), borderRadius: BorderRadius.circular(20)),
      child: Text(status.label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: status.color)),
    );
  }
}

/// Карточка услуги с кнопкой записи (используется у клиента).
class ServiceListTile extends StatelessWidget {
  final Service service;
  final IconData categoryIcon;
  final String masterName;
  final VoidCallback onBook;

  const ServiceListTile({
    super.key,
    required this.service,
    required this.categoryIcon,
    required this.masterName,
    required this.onBook,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 16, offset: Offset(0, 8))],
      ),
      child: Row(
        children: [
          Container(
            width: 46, height: 46,
            decoration: BoxDecoration(color: const Color(0xFFF3E9DC), borderRadius: BorderRadius.circular(14)),
            child: Icon(categoryIcon, color: AppColors.plum, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(service.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                const SizedBox(height: 3),
                Text('${service.durationMin} мин · $masterName', style: const TextStyle(fontSize: 11.5, color: AppColors.inkSoft)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${service.price} сом', style: const TextStyle(fontFamily: 'Georgia', fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.plum)),
              const SizedBox(height: 6),
              GestureDetector(
                onTap: onBook,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(color: AppColors.plum, borderRadius: BorderRadius.circular(10)),
                  child: const Text('Записаться', style: TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Компактная карточка мастера для горизонтальных и сеточных списков.
class MasterCardTile extends StatelessWidget {
  final String name;
  final String role;
  final double rating;
  final Color color;
  final String initials;
  final VoidCallback onTap;

  const MasterCardTile({
    super.key,
    required this.name,
    required this.role,
    required this.rating,
    required this.color,
    required this.initials,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 148,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 16, offset: Offset(0, 8))],
        ),
        child: Column(
          children: [
            InitialsAvatar(initials: initials, color: color, size: 60),
            const SizedBox(height: 10),
            Text(name, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(role, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: AppColors.inkSoft)),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.star_rounded, size: 14, color: AppColors.gold),
                const SizedBox(width: 2),
                Text(rating.toStringAsFixed(1), style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.gold)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Карточка записи — используется и у клиента, и у мастера, и у владельца.
class AppointmentCard extends StatelessWidget {
  final Appointment appointment;
  final String subtitle;
  final List<Widget> actions;

  const AppointmentCard({super.key, required this.appointment, required this.subtitle, this.actions = const []});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 16, offset: Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: Text(appointment.serviceName, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700))),
              StatusBadge(status: appointment.status),
            ],
          ),
          const SizedBox(height: 6),
          Text(subtitle, style: const TextStyle(fontSize: 12.5, color: AppColors.inkSoft)),
          const SizedBox(height: 4),
          Text('${formatDateLabel(appointment.dateTime)} · ${formatTime(appointment.dateTime)}',
              style: const TextStyle(fontSize: 12.5, color: AppColors.inkSoft)),
          const SizedBox(height: 8),
          Text('${appointment.price} сом', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.plum)),
          if (actions.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(children: actions),
          ],
        ],
      ),
    );
  }
}

/// Заглушка для пустых списков.
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String text;
  const EmptyState({super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 32),
      child: Column(
        children: [
          Icon(icon, size: 44, color: AppColors.gold),
          const SizedBox(height: 14),
          Text(text, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.inkSoft, fontSize: 13)),
        ],
      ),
    );
  }
}

/// Небольшая кнопка-действие для карточек (Подтвердить / Отклонить / Отменить …).
class SmallActionButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool filled;
  final Color? color;

  const SmallActionButton({super.key, required this.label, required this.onTap, this.filled = true, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.plumDeep;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.only(right: 8),
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: filled ? c : Colors.transparent,
              border: Border.all(color: c, width: 1.4),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Text(label, style: TextStyle(color: filled ? Colors.white : c, fontSize: 12.5, fontWeight: FontWeight.w700)),
          ),
        ),
      ),
    );
  }
}
