import 'package:flutter/material.dart';

/// Роль пользователя в системе. От неё зависит, какой интерфейс он видит.
enum UserRole { client, master, owner }

/// Учётная запись — используется и для клиента, и для мастера, и для владельца.
class AppUser {
  final String id;
  String name;
  String phone;
  String password;
  final UserRole role;
  final String initials;

  AppUser({
    required this.id,
    required this.name,
    required this.phone,
    required this.password,
    required this.role,
    required this.initials,
  });
}

/// Профиль мастера — привязан к AppUser.id через [userId].
class MasterProfile {
  final String userId;
  String specialty;
  String bio;
  double rating;
  String categoryId;
  final Color color;

  MasterProfile({
    required this.userId,
    required this.specialty,
    required this.bio,
    required this.rating,
    required this.categoryId,
    required this.color,
  });
}

class ServiceCategory {
  final String id;
  final String name;
  final IconData icon;

  const ServiceCategory({required this.id, required this.name, required this.icon});
}

class Service {
  final String id;
  String categoryId;
  String name;
  int durationMin;
  int price;
  String masterId;

  Service({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.durationMin,
    required this.price,
    required this.masterId,
  });
}

enum AppointmentStatus { pending, confirmed, completed, cancelled }

extension AppointmentStatusX on AppointmentStatus {
  String get label {
    switch (this) {
      case AppointmentStatus.pending:
        return 'Ожидает подтверждения';
      case AppointmentStatus.confirmed:
        return 'Подтверждено';
      case AppointmentStatus.completed:
        return 'Завершено';
      case AppointmentStatus.cancelled:
        return 'Отменено';
    }
  }

  Color get color {
    switch (this) {
      case AppointmentStatus.pending:
        return const Color(0xFFC79A56);
      case AppointmentStatus.confirmed:
        return const Color(0xFF6E7F62);
      case AppointmentStatus.completed:
        return const Color(0xFF6B3654);
      case AppointmentStatus.cancelled:
        return const Color(0xFFB24A4A);
    }
  }
}

class Appointment {
  final String id;
  final String clientId;
  final String clientName;
  final String masterId;
  final String masterName;
  final String serviceId;
  final String serviceName;
  final int price;
  final DateTime dateTime;
  AppointmentStatus status;

  Appointment({
    required this.id,
    required this.clientId,
    required this.clientName,
    required this.masterId,
    required this.masterName,
    required this.serviceId,
    required this.serviceName,
    required this.price,
    required this.dateTime,
    this.status = AppointmentStatus.pending,
  });
}
