import 'dart:math';

import 'package:latlong2/latlong.dart';

import 'models.dart';

const _metersPerDegree = 111320.0;

/// Where p falls along segment a→b (t: 0 = at a, 1 = at b) and how far it is from it in meters.
/// Flat-earth approximation, accurate enough at city scale.
({double t, double meters}) project(LatLng p, LatLng a, LatLng b) {
  final k = cos(a.latitude * pi / 180) * _metersPerDegree;
  final bx = (b.longitude - a.longitude) * k, by = (b.latitude - a.latitude) * _metersPerDegree;
  final px = (p.longitude - a.longitude) * k, py = (p.latitude - a.latitude) * _metersPerDegree;
  final len2 = bx * bx + by * by;
  final t = len2 == 0 ? 0.0 : ((px * bx + py * by) / len2).clamp(0.0, 1.0);
  final dx = px - t * bx, dy = py - t * by;
  return (t: t, meters: sqrt(dx * dx + dy * dy));
}

/// A passenger fits a ride when both points are near the route and pickup comes before dropoff.
// shortcut: the route is a straight line A→B, not the real road; switch to a road polyline
// (OSRM / Google Directions) once rides are stored on a backend.
bool fitsRoute(Ride ride, LatLng pickup, LatLng dropoff, {double maxMeters = 1000}) {
  final p = project(pickup, ride.from, ride.to);
  final d = project(dropoff, ride.from, ride.to);
  return p.meters <= maxMeters && d.meters <= maxMeters && p.t < d.t;
}
