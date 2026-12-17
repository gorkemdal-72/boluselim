import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'theme.dart';

const izmir = LatLng(38.4237, 27.1428);

/// Map where the first tap sets [a], the second sets [b], and a third starts over.
class MapPicker extends StatelessWidget {
  const MapPicker({super.key, required this.a, required this.b, required this.onChanged});

  final LatLng? a, b;
  final void Function(LatLng? a, LatLng? b) onChanged;

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      options: MapOptions(
        initialCenter: izmir,
        initialZoom: 11,
        onTap: (_, p) => a == null || b != null ? onChanged(p, null) : onChanged(a, p),
      ),
      children: [
        // shortcut: free OSM tiles have no SLA and forbid heavy use; move to a paid tile provider when traffic grows.
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.boluselim.app',
        ),
        if (a != null && b != null)
          PolylineLayer(polylines: [Polyline(points: [a!, b!], strokeWidth: 4, color: ink)]),
        MarkerLayer(markers: [
          if (a != null) Marker(point: a!, child: const Icon(Icons.trip_origin, color: ink)),
          if (b != null) Marker(point: b!, child: const Icon(Icons.location_on, color: swissRed)),
        ]),
        const SimpleAttributionWidget(source: Text('OpenStreetMap contributors')),
      ],
    );
  }
}
