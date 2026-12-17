import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

import 'geo.dart';
import 'models.dart';

/// Live view of Firestore for the signed-in user. Who may write what is enforced in firestore.rules.
class AppStore extends ChangeNotifier {
  AppStore({required this.uid, required this.name, FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance {
    // shortcut: every client streams all rides; switch to geohash queries before the free 50K reads/day run out.
    _listen(_rides, (docs) => rides = docs.map(Ride.fromDoc).toList());
    _listen(_requests.where('driverId', isEqualTo: uid), (docs) => _incoming = docs.map(JoinRequest.fromDoc).toList());
    _listen(_requests.where('passengerId', isEqualTo: uid), (docs) => myRequests = docs.map(JoinRequest.fromDoc).toList());
  }

  final String uid, name;
  final FirebaseFirestore _db;
  final _subscriptions = <StreamSubscription>[];
  bool _disposed = false;

  List<Ride> rides = [];
  List<JoinRequest> myRequests = [];
  List<JoinRequest> _incoming = [];
  String? error;

  CollectionReference<Map<String, dynamic>> get _rides => _db.collection('rides');
  CollectionReference<Map<String, dynamic>> get _requests => _db.collection('requests');

  String get today => DateTime.now().toIso8601String().substring(0, 10);

  List<Ride> get myRides => rides.where((r) => r.driverId == uid).toList();
  List<JoinRequest> requestsFor(Ride r) => _incoming.where((q) => q.rideId == r.id).toList();
  Ride? rideById(String id) => rides.where((r) => r.id == id).firstOrNull;
  JoinRequest? myRequestFor(Ride r) => myRequests.where((q) => q.rideId == r.id).firstOrNull;

  List<Ride> search(LatLng pickup, LatLng dropoff) =>
      rides.where((r) => r.driverId != uid && r.seatsLeft > 0 && fitsRoute(r, pickup, dropoff)).toList();

  String newId() => _rides.doc().id;

  Future<void> addRide(Ride r) => _run(() => _rides.doc(r.id).set(r.toMap()));

  // The id makes a second request for the same ride impossible.
  Future<void> requestJoin(Ride r, LatLng pickup, LatLng dropoff) => _run(() => _requests.doc('${r.id}_$uid').set({
        'rideId': r.id,
        'driverId': r.driverId,
        'passengerId': uid,
        'passenger': name,
        'pickup': toGeoPoint(pickup),
        'dropoff': toGeoPoint(dropoff),
        'status': RequestStatus.pending.name,
        'absentOn': null,
      }));

  Future<void> approve(JoinRequest q) => _run(() => _db.runTransaction((t) async {
        final ride = Ride.fromDoc(await t.get(_rides.doc(q.rideId)));
        if (ride.seatsLeft <= 0) throw StateError('full');
        t.update(_rides.doc(ride.id), {'taken': ride.taken + 1});
        t.update(_requests.doc(q.id), {'status': RequestStatus.approved.name});
      }));

  Future<void> reject(JoinRequest q) => _run(() => _requests.doc(q.id).update({'status': RequestStatus.rejected.name}));

  Future<void> setCancelledToday(Ride r, bool on) => _run(() => _rides.doc(r.id).update({'cancelledOn': on ? today : null}));

  Future<void> setAbsentToday(JoinRequest q, bool on) =>
      _run(() => _requests.doc(q.id).update({'absentOn': on ? today : null}));

  void clearError() {
    error = null;
    notifyListeners();
  }

  Future<void> _run(Future<void> Function() write) async {
    try {
      await write();
    } catch (e) {
      _fail('İşlem kaydedilemedi, tekrar dene.', e);
    }
  }

  void _listen(
    Query<Map<String, dynamic>> query,
    void Function(List<QueryDocumentSnapshot<Map<String, dynamic>>> docs) onDocs,
  ) {
    _subscriptions.add(query.snapshots().listen((s) {
      onDocs(s.docs);
      notifyListeners();
    }, onError: (e) => _fail('Veriler yüklenemedi.', e)));
  }

  void _fail(String message, Object e) {
    debugPrint('$message $e');
    if (_disposed) return;
    error = message;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    for (final s in _subscriptions) {
      s.cancel();
    }
    super.dispose();
  }
}
