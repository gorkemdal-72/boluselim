import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../map_picker.dart';
import '../models.dart';
import '../store.dart';

/// Driver publishes a recurring route: A → B, time, days, seats, price.
class CreateRideScreen extends StatefulWidget {
  const CreateRideScreen({super.key});

  @override
  State<CreateRideScreen> createState() => _CreateRideScreenState();
}

class _CreateRideScreenState extends State<CreateRideScreen> {
  LatLng? from, to;
  final fromName = TextEditingController(), toName = TextEditingController(), price = TextEditingController();
  TimeOfDay time = const TimeOfDay(hour: 8, minute: 0);
  final days = {1, 2, 3, 4, 5};
  int seats = 3;

  String get timeText => '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

  @override
  void dispose() {
    fromName.dispose();
    toName.dispose();
    price.dispose();
    super.dispose();
  }

  void _save() {
    final p = int.tryParse(price.text.trim());
    final error = from == null || to == null
        ? 'Haritada başlangıç ve varış noktasını seç'
        : fromName.text.trim().isEmpty || toName.text.trim().isEmpty
            ? 'Başlangıç ve varış yerinin adını yaz'
            : days.isEmpty
                ? 'En az bir gün seç'
                : p == null || p <= 0 || p > 100000
                    ? 'Geçerli bir ücret gir'
                    : null;
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    final store = context.read<AppStore>();
    store.addRide(Ride(
      id: store.newId(),
      driverId: store.uid,
      driver: store.name,
      from: from!,
      to: to!,
      fromName: fromName.text.trim(),
      toName: toName.text.trim(),
      time: timeText,
      days: {...days},
      seats: seats,
      price: p!,
    ));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Yeni güzergah')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(from == null ? 'Haritada başlangıç noktasına dokun' : to == null ? 'Şimdi varış noktasına dokun' : 'Rota seçildi'),
        const SizedBox(height: 8),
        SizedBox(
          height: 260,
          child: MapPicker(a: from, b: to, onChanged: (a, b) => setState(() { from = a; to = b; })),
        ),
        TextField(controller: fromName, maxLength: 80, decoration: const InputDecoration(labelText: 'Nereden (ör. Bornova)')),
        TextField(controller: toName, maxLength: 80, decoration: const InputDecoration(labelText: 'Nereye (ör. Alsancak)')),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.schedule),
          title: const Text('Kalkış saati'),
          trailing: Text(timeText),
          onTap: () async {
            final t = await showTimePicker(context: context, initialTime: time);
            if (t != null) setState(() => time = t);
          },
        ),
        Wrap(spacing: 6, children: [
          for (var d = 1; d <= 7; d++)
            FilterChip(
              label: Text(dayNames[d - 1]),
              selected: days.contains(d),
              onSelected: (on) => setState(() => on ? days.add(d) : days.remove(d)),
            ),
        ]),
        DropdownButtonFormField<int>(
          initialValue: seats,
          decoration: const InputDecoration(labelText: 'Boş koltuk'),
          items: [for (var i = 1; i <= 6; i++) DropdownMenuItem(value: i, child: Text('$i'))],
          onChanged: (v) => setState(() => seats = v!),
        ),
        TextField(
          controller: price,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Kişi başı ücret (₺ / yolculuk)',
            helperText: 'Masraf paylaşımı: yakıt + köprü/otoyol payı',
          ),
        ),
        const SizedBox(height: 24),
        FilledButton(onPressed: _save, child: const Text('Yayınla')),
      ]),
    );
  }
}
