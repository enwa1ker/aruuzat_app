import 'package:flutter/material.dart';
import '../models/models.dart';
import '../utils/formatters.dart';

/// Категории услуг салона.
const List<ServiceCategory> serviceCategories = [
  ServiceCategory(id: 'hair', name: 'Волосы', icon: Icons.content_cut_rounded),
  ServiceCategory(id: 'nails', name: 'Ногти', icon: Icons.back_hand_rounded),
  ServiceCategory(id: 'brows', name: 'Брови и ресницы', icon: Icons.visibility_rounded),
  ServiceCategory(id: 'face', name: 'Косметология', icon: Icons.face_retouching_natural_rounded),
  ServiceCategory(id: 'spa', name: 'Массаж и SPA', icon: Icons.spa_rounded),
  ServiceCategory(id: 'makeup', name: 'Макияж', icon: Icons.palette_rounded),
];

ServiceCategory categoryById(String id) =>
    serviceCategories.firstWhere((c) => c.id == id, orElse: () => serviceCategories.first);

/// Демонстрационные учётные записи.
/// Клиент:  0555123456 / 1234
/// Мастер:  0700111111 / 1234  (Айгерим, волосы)
/// Мастер:  0700222222 / 1234  (Нургуль, ногти)
/// Владелец: 0700000000 / admin
List<AppUser> buildSeedUsers() => [
      AppUser(id: 'c1', name: 'Айзада Токтогулова', phone: '0555123456', password: '1234', role: UserRole.client, initials: initialsOf('Айзада Токтогулова')),
      AppUser(id: 'm1', name: 'Айгерим Токоева', phone: '0700111111', password: '1234', role: UserRole.master, initials: initialsOf('Айгерим Токоева')),
      AppUser(id: 'm2', name: 'Нургуль Садыкова', phone: '0700222222', password: '1234', role: UserRole.master, initials: initialsOf('Нургуль Садыкова')),
      AppUser(id: 'm3', name: 'Жамиля Кубанычбек', phone: '0700333333', password: '1234', role: UserRole.master, initials: initialsOf('Жамиля Кубанычбек')),
      AppUser(id: 'm4', name: 'Динара Асанова', phone: '0700444444', password: '1234', role: UserRole.master, initials: initialsOf('Динара Асанова')),
      AppUser(id: 'm5', name: 'Салтанат Мамбетова', phone: '0700555555', password: '1234', role: UserRole.master, initials: initialsOf('Салтанат Мамбетова')),
      AppUser(id: 'm6', name: 'Бегимай Рыскулова', phone: '0700666666', password: '1234', role: UserRole.master, initials: initialsOf('Бегимай Рыскулова')),
      AppUser(id: 'o1', name: 'Гулмира Асанова', phone: '0700000000', password: 'admin', role: UserRole.owner, initials: initialsOf('Гулмира Асанова')),
    ];

List<MasterProfile> buildSeedMasterProfiles() => [
      MasterProfile(userId: 'm1', specialty: 'Стилист-парикмахер', bio: '12 лет в парикмахерском искусстве, специалист по сложному окрашиванию и стрижкам.', rating: 4.9, categoryId: 'hair', color: const Color(0xFF6B3654)),
      MasterProfile(userId: 'm2', specialty: 'Мастер маникюра', bio: 'Аккуратный маникюр и дизайн любой сложности, стерильные инструменты.', rating: 5.0, categoryId: 'nails', color: const Color(0xFFC79A56)),
      MasterProfile(userId: 'm3', specialty: 'Косметолог', bio: 'Уход за кожей лица, чистки и аппаратная косметология.', rating: 4.8, categoryId: 'face', color: const Color(0xFF6E7F62)),
      MasterProfile(userId: 'm4', specialty: 'Бровист-лешмейкер', bio: 'Коррекция формы бровей и объёмное наращивание ресниц.', rating: 4.9, categoryId: 'brows', color: const Color(0xFFD79CA4)),
      MasterProfile(userId: 'm5', specialty: 'Массажист', bio: 'Расслабляющий и лечебный массаж, ароматерапия.', rating: 4.9, categoryId: 'spa', color: const Color(0xFF8C4E6F)),
      MasterProfile(userId: 'm6', specialty: 'Визажист', bio: 'Вечерний и свадебный макияж, подбор образа под мероприятие.', rating: 5.0, categoryId: 'makeup', color: const Color(0xFFC79A56)),
    ];

List<Service> buildSeedServices() => [
      Service(id: 's1', categoryId: 'nails', name: 'Маникюр классический', durationMin: 60, price: 800, masterId: 'm2'),
      Service(id: 's2', categoryId: 'nails', name: 'Маникюр с покрытием гель-лак', durationMin: 90, price: 1200, masterId: 'm2'),
      Service(id: 's3', categoryId: 'nails', name: 'Педикюр аппаратный', durationMin: 75, price: 1000, masterId: 'm2'),
      Service(id: 's4', categoryId: 'hair', name: 'Стрижка женская', durationMin: 45, price: 900, masterId: 'm1'),
      Service(id: 's5', categoryId: 'hair', name: 'Окрашивание волос', durationMin: 120, price: 2500, masterId: 'm1'),
      Service(id: 's6', categoryId: 'hair', name: 'Укладка волос', durationMin: 40, price: 700, masterId: 'm1'),
      Service(id: 's7', categoryId: 'brows', name: 'Коррекция и окрашивание бровей', durationMin: 30, price: 500, masterId: 'm4'),
      Service(id: 's8', categoryId: 'brows', name: 'Наращивание ресниц 2D', durationMin: 120, price: 1800, masterId: 'm4'),
      Service(id: 's9', categoryId: 'face', name: 'Чистка лица', durationMin: 60, price: 1500, masterId: 'm3'),
      Service(id: 's10', categoryId: 'face', name: 'Массаж лица', durationMin: 45, price: 900, masterId: 'm3'),
      Service(id: 's11', categoryId: 'spa', name: 'Массаж спины', durationMin: 50, price: 1200, masterId: 'm5'),
      Service(id: 's12', categoryId: 'makeup', name: 'Вечерний макияж', durationMin: 60, price: 1500, masterId: 'm6'),
    ];

/// Пара демонстрационных записей, чтобы сразу было что посмотреть в интерфейсах.
List<Appointment> buildSeedAppointments() {
  final today = DateTime.now();
  return [
    Appointment(
      id: 'a1',
      clientId: 'c1',
      clientName: 'Айзада Токтогулова',
      masterId: 'm2',
      masterName: 'Нургуль Садыкова',
      serviceId: 's2',
      serviceName: 'Маникюр с покрытием гель-лак',
      price: 1200,
      dateTime: DateTime(today.year, today.month, today.day + 2, 14, 0),
      status: AppointmentStatus.confirmed,
    ),
    Appointment(
      id: 'a2',
      clientId: 'c1',
      clientName: 'Айзада Токтогулова',
      masterId: 'm1',
      masterName: 'Айгерим Токоева',
      serviceId: 's4',
      serviceName: 'Стрижка женская',
      price: 900,
      dateTime: DateTime(today.year, today.month, today.day + 1, 11, 0),
      status: AppointmentStatus.pending,
    ),
  ];
}
