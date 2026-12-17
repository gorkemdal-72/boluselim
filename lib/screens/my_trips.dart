import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../store.dart';

/// Passenger side: rides I asked to join, and "I'm not coming today".
class MyTripsScreen extends StatelessWidget {
  const MyTripsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    // A request can arrive before its ride has loaded.
    final trips = [
      for (final q in store.myRequests)
        if (store.rideById(q.rideId) case final r?) (q, r),
    ];

    if (trips.isEmpty) {
      return const Center(child: Text('Henüz bir yolculuğa katılmadın'));
    }
    return ListView(children: [
      for (final (q, r) in trips)
        Card(
          margin: const EdgeInsets.all(12),
          child: Column(children: [
            ListTile(
              title: Text('${r.fromName} → ${r.toName}  ·  ${r.price} ₺'),
              subtitle: Text('${r.driver} · ${r.time} · ${daysLabel(r.days)}\n${statusLabels[q.status]}'
                  '${r.cancelledOn == store.today ? ' · sürücü bugün gitmiyor' : ''}'),
              isThreeLine: true,
            ),
            if (q.status == RequestStatus.approved)
              SwitchListTile(
                title: const Text('Bugün yokum'),
                value: q.absentOn == store.today,
                onChanged: (on) => store.setAbsentToday(q, on),
              ),
          ]),
        ),
    ]);
  }
}
