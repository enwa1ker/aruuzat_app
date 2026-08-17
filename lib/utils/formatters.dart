const List<String> _weekdaysShort = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];
const List<String> _monthsShort = [
  'янв', 'фев', 'мар', 'апр', 'мая', 'июн',
  'июл', 'авг', 'сен', 'окт', 'ноя', 'дек',
];

String weekdayShort(DateTime d) => _weekdaysShort[d.weekday - 1];

String monthShort(DateTime d) => _monthsShort[d.month - 1];

/// «Сб, 16 авг»
String formatDateLabel(DateTime d) => '${weekdayShort(d)}, ${d.day} ${monthShort(d)}';

/// «14:30»
String formatTime(DateTime d) => '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

/// Ближайшие 7 дней начиная с сегодняшнего, время обнулено.
List<DateTime> nextSevenDays() {
  final today = DateTime.now();
  final base = DateTime(today.year, today.month, today.day);
  return List.generate(7, (i) => base.add(Duration(days: i)));
}

/// Слоты времени работы салона.
const List<String> workingTimeSlots = [
  '09:00', '10:00', '11:00', '12:00',
  '13:00', '14:00', '15:00', '16:00',
  '17:00', '18:00', '19:00', '20:00',
];

DateTime combineDayAndTime(DateTime day, String time) {
  final parts = time.split(':');
  return DateTime(day.year, day.month, day.day, int.parse(parts[0]), int.parse(parts[1]));
}

String initialsOf(String name) {
  final parts = name.trim().split(RegExp(r'\s+'));
  if (parts.isEmpty) return '?';
  if (parts.length == 1) return parts[0].substring(0, 1).toUpperCase();
  return (parts[0].substring(0, 1) + parts[1].substring(0, 1)).toUpperCase();
}
