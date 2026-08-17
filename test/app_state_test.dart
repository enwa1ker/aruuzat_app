import 'package:aruuzat_app/models/models.dart';
import 'package:aruuzat_app/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppState state;

  setUp(() {
    state = AppState();
  });

  group('AppState auth', () {
    test('login succeeds with valid client credentials', () {
      final error = state.login('0555123456', '1234');
      expect(error, isNull);
      expect(state.currentUser?.role, UserRole.client);
      expect(state.currentUser?.name, contains('Айзада'));
    });

    test('login fails with wrong password', () {
      expect(state.login('0555123456', 'wrong'), 'Неверный пароль');
      expect(state.currentUser, isNull);
    });

    test('login fails with unknown phone', () {
      expect(state.login('0000000000', '1234'), 'Аккаунт с таким номером не найден');
    });

    test('logout clears current user', () {
      state.login('0555123456', '1234');
      state.logout();
      expect(state.currentUser, isNull);
    });

    test('register creates client and logs in', () {
      final error = state.register(
        name: 'Тест Клиент',
        phone: '0999888777',
        password: '4321',
      );
      expect(error, isNull);
      expect(state.currentUser?.role, UserRole.client);
      expect(state.users.any((u) => u.phone == '0999888777'), isTrue);
    });

    test('register rejects duplicate phone', () {
      state.register(name: 'Первый', phone: '0999111222', password: '1234');
      final error = state.register(name: 'Второй', phone: '0999111222', password: '5678');
      expect(error, 'Такой номер уже зарегистрирован');
    });
  });

  group('AppState appointments', () {
    test('createAppointment adds pending booking for logged-in client', () {
      state.login('0555123456', '1234');
      final service = state.services.first;
      final master = state.masterProfiles.firstWhere((m) => m.userId == service.masterId);
      final slot = DateTime(2026, 12, 1, 10, 0);

      final before = state.appointments.length;
      final appt = state.createAppointment(service: service, master: master, dateTime: slot);

      expect(state.appointments.length, before + 1);
      expect(appt.status, AppointmentStatus.pending);
      expect(appt.clientId, state.currentUser!.id);
      expect(state.isSlotTaken(masterId: master.userId, dateTime: slot), isTrue);
    });

    test('confirm and complete appointment updates status', () {
      state.login('0555123456', '1234');
      final service = state.services.first;
      final master = state.masterProfiles.firstWhere((m) => m.userId == service.masterId);
      final appt = state.createAppointment(
        service: service,
        master: master,
        dateTime: DateTime(2026, 12, 2, 11, 0),
      );

      state.confirmAppointment(appt.id);
      expect(state.appointments.firstWhere((a) => a.id == appt.id).status, AppointmentStatus.confirmed);

      state.completeAppointment(appt.id);
      expect(state.appointments.firstWhere((a) => a.id == appt.id).status, AppointmentStatus.completed);
    });

    test('cancelled slots become available again', () {
      state.login('0555123456', '1234');
      final service = state.services.first;
      final master = state.masterProfiles.firstWhere((m) => m.userId == service.masterId);
      final slot = DateTime(2026, 12, 3, 12, 0);
      final appt = state.createAppointment(service: service, master: master, dateTime: slot);

      expect(state.isSlotTaken(masterId: master.userId, dateTime: slot), isTrue);
      state.cancelAppointment(appt.id);
      expect(state.isSlotTaken(masterId: master.userId, dateTime: slot), isFalse);
    });
  });

  group('AppState owner operations', () {
    test('addMaster creates user profile and account', () {
      final before = state.masterProfiles.length;
      state.addMaster(
        name: 'Новый Мастер',
        phone: '0700999999',
        password: '1234',
        specialty: 'Барбер',
        categoryId: 'hair',
        bio: 'Тестовый мастер',
      );
      expect(state.masterProfiles.length, before + 1);
      expect(state.users.any((u) => u.phone == '0700999999' && u.role == UserRole.master), isTrue);
    });

    test('addService attaches service to master', () {
      final before = state.services.length;
      state.addService(
        name: 'Тестовая услуга',
        categoryId: 'hair',
        masterId: 'm1',
        duration: 30,
        price: 500,
      );
      expect(state.services.length, before + 1);
      expect(state.servicesForMaster('m1').any((s) => s.name == 'Тестовая услуга'), isTrue);
    });

    test('deleteMaster removes related services', () {
      final servicesBefore = state.servicesForMaster('m2').length;
      expect(servicesBefore, greaterThan(0));
      state.deleteMaster('m2');
      expect(state.masterProfiles.any((m) => m.userId == 'm2'), isFalse);
      expect(state.servicesForMaster('m2'), isEmpty);
    });

    test('owner stats reflect appointments', () {
      expect(state.pendingRequestsCount, greaterThanOrEqualTo(1));
      expect(state.totalBookings, greaterThanOrEqualTo(2));
      expect(state.activeMastersCount, greaterThanOrEqualTo(6));
    });
  });
}
