import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import '../models/models.dart';
import '../utils/formatters.dart';

/// Единый источник правды для всего приложения.
///
/// В реальном проекте методы ниже отправляли бы запросы на сервер
/// (REST/Firebase и т.п.). Здесь они работают с данными в памяти —
/// это позволяет полноценно протестировать все сценарии (запись,
/// подтверждение мастером, управление владельцем) без бэкенда.
class AppState extends ChangeNotifier {
  AppState() {
    _users = buildSeedUsers();
    _masterProfiles = buildSeedMasterProfiles();
    _services = buildSeedServices();
    _appointments = buildSeedAppointments();
  }

  late List<AppUser> _users;
  late List<MasterProfile> _masterProfiles;
  late List<Service> _services;
  late List<Appointment> _appointments;

  AppUser? currentUser;

  /// Категория, выбранная на главном экране, чтобы сразу открыть
  /// вкладку «Услуги» с нужным фильтром.
  String? pendingCategoryFilter;
  void setPendingCategoryFilter(String? categoryId) {
    pendingCategoryFilter = categoryId;
    notifyListeners();
  }

  // ---------------------------------------------------------------- read
  List<ServiceCategory> get categories => serviceCategories;
  List<Service> get services => List.unmodifiable(_services);
  List<MasterProfile> get masterProfiles => List.unmodifiable(_masterProfiles);
  List<Appointment> get appointments => List.unmodifiable(_appointments);
  List<AppUser> get users => List.unmodifiable(_users);

  AppUser? userById(String id) {
    for (final u in _users) {
      if (u.id == id) return u;
    }
    return null;
  }

  MasterProfile? masterProfileById(String id) {
    for (final m in _masterProfiles) {
      if (m.userId == id) return m;
    }
    return null;
  }

  List<Service> servicesForMaster(String masterId) =>
      _services.where((s) => s.masterId == masterId).toList();

  List<MasterProfile> mastersForCategory(String categoryId) =>
      _masterProfiles.where((m) => m.categoryId == categoryId).toList();

  // ---------------------------------------------------------------- auth
  String? login(String phone, String password) {
    AppUser? found;
    for (final u in _users) {
      if (u.phone == phone.trim()) {
        found = u;
        break;
      }
    }
    if (found == null) return 'Аккаунт с таким номером не найден';
    if (found.password != password) return 'Неверный пароль';
    currentUser = found;
    notifyListeners();
    return null;
  }

  void logout() {
    currentUser = null;
    notifyListeners();
  }

  /// Самостоятельная регистрация доступна только клиентам.
  /// Возвращает текст ошибки либо null при успехе.
  String? register({required String name, required String phone, required String password}) {
    if (name.trim().isEmpty) return 'Введите имя';
    if (phone.trim().length < 6) return 'Введите корректный номер телефона';
    if (password.length < 4) return 'Пароль должен быть не короче 4 символов';
    if (_users.any((u) => u.phone == phone.trim())) return 'Такой номер уже зарегистрирован';

    final id = 'c${DateTime.now().millisecondsSinceEpoch}';
    final user = AppUser(
      id: id,
      name: name.trim(),
      phone: phone.trim(),
      password: password,
      role: UserRole.client,
      initials: initialsOf(name.trim()),
    );
    _users.add(user);
    currentUser = user;
    notifyListeners();
    return null;
  }

  // --------------------------------------------------------- appointments
  List<Appointment> appointmentsForClient(String clientId) =>
      _appointments.where((a) => a.clientId == clientId).toList()
        ..sort((a, b) => b.dateTime.compareTo(a.dateTime));

  List<Appointment> appointmentsForMaster(String masterId) =>
      _appointments.where((a) => a.masterId == masterId).toList()
        ..sort((a, b) => a.dateTime.compareTo(b.dateTime));

  bool isSlotTaken({required String masterId, required DateTime dateTime}) {
    return _appointments.any((a) =>
        a.masterId == masterId &&
        a.status != AppointmentStatus.cancelled &&
        a.dateTime.isAtSameMomentAs(dateTime));
  }

  /// Клиент создаёт заявку на запись. Статус всегда стартует с "pending" —
  /// мастер должен её подтвердить, это и даёт мастеру реальную функцию.
  Appointment createAppointment({
    required Service service,
    required MasterProfile master,
    required DateTime dateTime,
  }) {
    final client = currentUser!;
    final masterUser = userById(master.userId)!;
    final appt = Appointment(
      id: 'a${DateTime.now().millisecondsSinceEpoch}',
      clientId: client.id,
      clientName: client.name,
      masterId: master.userId,
      masterName: masterUser.name,
      serviceId: service.id,
      serviceName: service.name,
      price: service.price,
      dateTime: dateTime,
    );
    _appointments.insert(0, appt);
    notifyListeners();
    return appt;
  }

  void _setStatus(String appointmentId, AppointmentStatus status) {
    final appt = _appointments.firstWhere((a) => a.id == appointmentId);
    appt.status = status;
    notifyListeners();
  }

  void cancelAppointment(String appointmentId) => _setStatus(appointmentId, AppointmentStatus.cancelled);
  void confirmAppointment(String appointmentId) => _setStatus(appointmentId, AppointmentStatus.confirmed);
  void declineAppointment(String appointmentId) => _setStatus(appointmentId, AppointmentStatus.cancelled);
  void completeAppointment(String appointmentId) => _setStatus(appointmentId, AppointmentStatus.completed);

  // -------------------------------------------------------- owner: masters
  void addMaster({
    required String name,
    required String phone,
    required String password,
    required String specialty,
    required String categoryId,
    required String bio,
  }) {
    final id = 'm${DateTime.now().millisecondsSinceEpoch}';
    _users.add(AppUser(
      id: id,
      name: name,
      phone: phone,
      password: password,
      role: UserRole.master,
      initials: initialsOf(name),
    ));
    const palette = [
      Color(0xFF6B3654), Color(0xFFC79A56), Color(0xFF6E7F62),
      Color(0xFFD79CA4), Color(0xFF8C4E6F),
    ];
    _masterProfiles.add(MasterProfile(
      userId: id,
      specialty: specialty,
      bio: bio,
      rating: 5.0,
      categoryId: categoryId,
      color: palette[_masterProfiles.length % palette.length],
    ));
    notifyListeners();
  }

  void updateMasterProfile(String masterId, {String? specialty, String? bio, String? categoryId}) {
    final m = masterProfileById(masterId);
    if (m == null) return;
    if (specialty != null) m.specialty = specialty;
    if (bio != null) m.bio = bio;
    if (categoryId != null) m.categoryId = categoryId;
    notifyListeners();
  }

  void deleteMaster(String masterId) {
    _users.removeWhere((u) => u.id == masterId);
    _masterProfiles.removeWhere((m) => m.userId == masterId);
    _services.removeWhere((s) => s.masterId == masterId);
    notifyListeners();
  }

  // ------------------------------------------------------- owner: services
  void addService({
    required String name,
    required String categoryId,
    required String masterId,
    required int duration,
    required int price,
  }) {
    _services.add(Service(
      id: 's${DateTime.now().millisecondsSinceEpoch}',
      categoryId: categoryId,
      name: name,
      durationMin: duration,
      price: price,
      masterId: masterId,
    ));
    notifyListeners();
  }

  void updateService(String id, {String? name, int? duration, int? price}) {
    final s = _services.firstWhere((x) => x.id == id);
    if (name != null) s.name = name;
    if (duration != null) s.durationMin = duration;
    if (price != null) s.price = price;
    notifyListeners();
  }

  void deleteService(String id) {
    _services.removeWhere((s) => s.id == id);
    notifyListeners();
  }

  // -------------------------------------------------------------- owner stats
  int get pendingRequestsCount => _appointments.where((a) => a.status == AppointmentStatus.pending).length;

  int get totalRevenue => _appointments
      .where((a) => a.status == AppointmentStatus.completed || a.status == AppointmentStatus.confirmed)
      .fold(0, (sum, a) => sum + a.price);

  int get activeMastersCount => _masterProfiles.length;

  int get totalBookings => _appointments.length;
}
