import 'package:aruuzat_app/utils/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatters', () {
    test('formatDateLabel returns weekday, day and month', () {
      final date = DateTime(2026, 8, 17); // Monday
      expect(formatDateLabel(date), contains('17'));
      expect(formatDateLabel(date), contains('авг'));
    });

    test('formatTime pads hours and minutes', () {
      expect(formatTime(DateTime(2026, 1, 1, 9, 5)), '09:05');
      expect(formatTime(DateTime(2026, 1, 1, 14, 30)), '14:30');
    });

    test('nextSevenDays returns 7 days starting today', () {
      final days = nextSevenDays();
      expect(days, hasLength(7));
      expect(days.first.hour, 0);
      expect(days.first.minute, 0);
      expect(days[1].difference(days[0]).inDays, 1);
    });

    test('combineDayAndTime merges date and slot', () {
      final day = DateTime(2026, 8, 17);
      final result = combineDayAndTime(day, '14:30');
      expect(result, DateTime(2026, 8, 17, 14, 30));
    });

    test('initialsOf handles single and multi-word names', () {
      expect(initialsOf('Айзада'), 'А');
      expect(initialsOf('Айзада Токтогулова'), 'АТ');
      expect(initialsOf('  '), '?');
    });
  });
}
