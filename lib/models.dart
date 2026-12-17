import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:latlong2/latlong.dart';

enum RequestStatus { pending, approved, rejected }

const statusLabels = {
  RequestStatus.pending: 'Onay bekliyor',
  RequestStatus.approved: 'Onaylandı',
  RequestStatus.rejected: 'Reddedildi',
};

const dayNames = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];

/// Days are DateTime.monday (1) .. DateTime.sunday (7).
String daysLabel(Set<int> days) => (days.toList()..sort()).map((d) => dayNames[d - 1]).join(' ');

GeoPoint toGeoPoint(LatLng p) => GeoPoint(p.latitude, p.longitude);
LatLng _toLatLng(GeoPoint p) => LatLng(p.latitude, p.longitude);

/// A driver's recurring trip, e.g. Bornova → Konak, weekdays at 08:00.
class Ride {
  Ride({
    required this.id,
    required this.driverId,
    required this.driver,
    required this.from,
    required this.to,
    required this.fromName,
    required this.toName,
    required this.time,
    required this.days,
    required this.seats,
    required this.price,
    this.taken = 0,
    this.cancelledOn,
  });

  Ride.fromDoc(DocumentSnapshot<Map<String, dynamic>> d)
      : this(
          id: d.id,
          driverId: d['driverId'],
          driver: d['driver'],
          from: _toLatLng(d['from']),
          to: _toLatLng(d['to']),
          fromName: d['fromName'],
          toName: d['toName'],
          time: d['time'],
          days: Set<int>.from(d['days']),
          seats: d['seats'],
          price: d['price'],
          taken: d['taken'],
          cancelledOn: d['cancelledOn'],
        );

  final String id, driverId, driver, fromName, toName;
  final LatLng from, to;
  final String time; // "HH:mm"
  final Set<int> days;
  final int seats, taken;
  final int price; // TL per passenger per trip
  final String? cancelledOn; // "bugün sürmüyorum", yyyy-MM-dd

  int get seatsLeft => seats - taken;

  Map<String, dynamic> toMap() => {
        'driverId': driverId,
        'driver': driver,
        'from': toGeoPoint(from),
        'to': toGeoPoint(to),
        'fromName': fromName,
        'toName': toName,
        'time': time,
        'days': days.toList(),
        'seats': seats,
        'taken': taken,
        'price': price,
        'cancelledOn': cancelledOn,
      };
}

/// A passenger asking to join a ride every day it runs.
class JoinRequest {
  JoinRequest.fromDoc(DocumentSnapshot<Map<String, dynamic>> d)
      : id = d.id,
        rideId = d['rideId'],
        passenger = d['passenger'],
        status = RequestStatus.values.byName(d['status']),
        absentOn = d['absentOn'];

  final String id, rideId, passenger;
  final RequestStatus status;
  final String? absentOn; // "bugün yokum", yyyy-MM-dd
}
