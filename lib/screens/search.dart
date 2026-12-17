import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../map_picker.dart';
import '../models.dart';
import '../store.dart';

/// Passenger picks where they get on and off; rides passing near both are listed.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  LatLng? pickup, dropoff;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final results = pickup != null && dropoff != null ? store.search(pickup!, dropoff!) : <Ride>[];

    return Column(children: [
      Padding(
        padding: const EdgeInsets.all(12),
        child: Text(
          pickup == null
              ? 'Haritada binmek istediğin noktaya dokun'
              : dropoff == null
                  ? 'Şimdi ineceğin noktaya dokun'
                  : '${results.length} uygun yolculuk bulundu',
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
      SizedBox(
        height: 300,
        child: MapPicker(a: pickup, b: dropoff, onChanged: (a, b) => setState(() { pickup = a; dropoff = b; })),
      ),
      Expanded(
        child: ListView(children: [
          for (final r in results)
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: ListTile(
                title: Text('${r.fromName} → ${r.toName}  ·  ${r.price} ₺'),
                subtitle: Text('${r.driver} · ${r.time} · ${daysLabel(r.days)} · ${r.seatsLeft} boş koltuk'),
                trailing: switch (store.myRequestFor(r)) {
                  final q? => Text(statusLabels[q.status]!),
                  null => FilledButton(
                      onPressed: () => store.requestJoin(r, pickup!, dropoff!),
                      child: const Text('Katıl'),
                    ),
                },
              ),
            ),
        ]),
      ),
    ]);
  }
}
