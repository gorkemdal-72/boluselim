import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../store.dart';
import '../theme.dart';
import 'create_ride.dart';

/// Driver side: my routes, incoming join requests, and "not driving today".
class MyRidesScreen extends StatelessWidget {
  const MyRidesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final rides = store.myRides;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateRideScreen())),
        icon: const Icon(Icons.add),
        label: const Text('Güzergah ekle'),
      ),
      body: rides.isEmpty
          ? const Center(child: Text('Henüz güzergahın yok'))
          : ListView(padding: const EdgeInsets.only(bottom: 80), children: [
              for (final r in rides)
                Card(
                  margin: const EdgeInsets.all(12),
                  child: Column(children: [
                    ListTile(
                      title: Text('${r.fromName} → ${r.toName}'),
                      subtitle: Text('${r.time} · ${daysLabel(r.days)} · ${r.price} ₺ · '
                          '${r.seatsLeft}/${r.seats} koltuk boş'),
                    ),
                    SwitchListTile(
                      title: const Text('Bugün sürmüyorum'),
                      value: r.cancelledOn == store.today,
                      onChanged: (on) => store.setCancelledToday(r, on),
                    ),
                    for (final q in store.requestsFor(r))
                      ListTile(
                        leading: const Icon(Icons.person),
                        title: Text(q.passenger),
                        subtitle: Text(statusLabels[q.status]! +
                            (q.absentOn == store.today ? ' · bugün gelmiyor' : '')),
                        trailing: q.status != RequestStatus.pending
                            ? null
                            : Row(mainAxisSize: MainAxisSize.min, children: [
                                IconButton(
                                  tooltip: 'Onayla',
                                  icon: const Icon(Icons.check, color: ink),
                                  onPressed: r.seatsLeft > 0
                                      ? () => store.approve(q)
                                      : null,
                                ),
                                IconButton(
                                  tooltip: 'Reddet',
                                  icon: const Icon(Icons.close, color: swissRed),
                                  onPressed: () => store.reject(q),
                                ),
                              ]),
                      ),
                  ]),
                ),
            ]),
    );
  }
}
