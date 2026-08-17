import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/mock_data.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/widgets.dart';
import 'booking_screen.dart';

class MasterDetailScreen extends StatelessWidget {
  final String masterId;
  const MasterDetailScreen({super.key, required this.masterId});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final master = appState.masterProfileById(masterId)!;
    final user = appState.userById(masterId)!;
    final myServices = appState.servicesForMaster(masterId);

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(title: Text(user.name)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 20),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  InitialsAvatar(initials: user.initials, color: master.color, size: 72),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(master.specialty, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 6),
                        Row(children: [
                          const Icon(Icons.star_rounded, size: 16, color: AppColors.gold),
                          const SizedBox(width: 3),
                          Text('${master.rating} · ${myServices.length} услуг', style: const TextStyle(fontSize: 12.5, color: AppColors.inkSoft)),
                        ]),
                      ],
                    ),
                  ),
                ]),
                const SizedBox(height: 18),
                Text(master.bio, style: const TextStyle(fontSize: 13, color: AppColors.inkSoft, height: 1.55)),
                const SizedBox(height: 22),
                const Text('Услуги мастера', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ...myServices.map((s) => ServiceListTile(
                service: s,
                categoryIcon: categoryById(s.categoryId).icon,
                masterName: user.name.split(' ').first,
                onBook: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BookingScreen(service: s, preselectedMasterId: masterId))),
              )),
        ],
      ),
    );
  }
}
