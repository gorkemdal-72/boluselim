import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:boluselim/geo.dart';
import 'package:boluselim/models.dart';
import 'package:boluselim/store.dart';

Ride _ride({String id = 'r', String driverId = 'ahmet', int seats = 1}) => Ride(
      id: id,
      driverId: driverId,
      driver: 'Ahmet',
      from: const LatLng(38.4622, 27.2166), // Bornova
      to: const LatLng(38.4189, 27.1287), // Konak
      fromName: 'Bornova',
      toName: 'Konak',
      time: '08:00',
      days: {1, 2, 3, 4, 5},
      seats: seats,
      price: 40,
    );

void main() {
  const onRouteEarly = LatLng(38.4510, 27.1940);
  const onRouteLate = LatLng(38.4300, 27.1510);
  const farAway = LatLng(38.3000, 27.0000);

  late FakeFirebaseFirestore db;
  late AppStore driver, passenger;

  setUp(() {
    db = FakeFirebaseFirestore();
    driver = AppStore(uid: 'ahmet', name: 'Ahmet', db: db);
    passenger = AppStore(uid: 'ali', name: 'Ali', db: db);
  });
  tearDown(() {
    driver.dispose();
    passenger.dispose();
  });

  test('passenger on the route in the right direction matches', () {
    final r = _ride();
    expect(fitsRoute(r, onRouteEarly, onRouteLate), isTrue);
    expect(fitsRoute(r, onRouteLate, onRouteEarly), isFalse, reason: 'wrong direction');
    expect(fitsRoute(r, onRouteEarly, farAway), isFalse, reason: 'dropoff off route');
  });

  test('join, approve and full rides', () async {
    await driver.addRide(_ride());
    await passenger.addRide(_ride(id: 'own', driverId: 'ali'));
    await pumpEventQueue();
    expect(passenger.search(onRouteEarly, onRouteLate).map((r) => r.id), ['r'], reason: 'own ride hidden');

    await passenger.requestJoin(passenger.rideById('r')!, onRouteEarly, onRouteLate);
    final other = AppStore(uid: 'can', name: 'Can', db: db);
    addTearDown(other.dispose);
    await other.requestJoin(_ride(), onRouteEarly, onRouteLate);
    await pumpEventQueue();

    final requests = driver.requestsFor(driver.rideById('r')!);
    expect(requests.map((q) => q.passenger), ['Ali', 'Can']);
    await driver.approve(requests[0]);
    await driver.approve(requests[1]);
    await pumpEventQueue();

    expect(driver.rideById('r')!.seatsLeft, 0);
    expect(driver.error, isNotNull, reason: 'second approval has no seat');
    expect(other.myRequests.single.status, RequestStatus.pending);
    expect(passenger.myRequests.single.status, RequestStatus.approved);
    expect(passenger.search(onRouteEarly, onRouteLate), isEmpty);
  });

  test('today toggles on and off', () async {
    await driver.addRide(_ride());
    await driver.setCancelledToday(_ride(), true);
    await pumpEventQueue();
    expect(passenger.rideById('r')!.cancelledOn, passenger.today);
    await driver.setCancelledToday(_ride(), false);
    await pumpEventQueue();
    expect(passenger.rideById('r')!.cancelledOn, isNull);
  });
}
