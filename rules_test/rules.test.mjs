import { readFileSync } from 'node:fs';
import { after, before, beforeEach, test } from 'node:test';
import { assertFails, assertSucceeds, initializeTestEnvironment } from '@firebase/rules-unit-testing';
import { GeoPoint, collection, deleteDoc, doc, getDoc, getDocs, query, setDoc, updateDoc, where, writeBatch } from 'firebase/firestore';

let env;
before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-boluselim',
    firestore: { rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8') },
  });
});
after(() => env.cleanup());

const as = (uid, email_verified = true) => env.authenticatedContext(uid, { email_verified }).firestore();
const ride = (over = {}) => ({
  driverId: 'driver', driver: 'Ahmet', from: new GeoPoint(38.46, 27.21), to: new GeoPoint(38.41, 27.12),
  fromName: 'Bornova', toName: 'Konak', time: '08:00', days: [1, 2], seats: 1, taken: 0, price: 40, cancelledOn: null, ...over,
});
const req = (over = {}) => ({
  rideId: 'r', driverId: 'driver', passengerId: 'ali', passenger: 'Ali',
  pickup: new GeoPoint(38.45, 27.19), dropoff: new GeoPoint(38.43, 27.15), status: 'pending', absentOn: null, ...over,
});
const approve = (db, id, taken) => {
  const b = writeBatch(db);
  b.update(doc(db, 'rides/r'), { taken });
  b.update(doc(db, 'requests/' + id), { status: 'approved' });
  return b.commit();
};

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (c) => {
    await setDoc(doc(c.firestore(), 'rides/r'), ride());
    await setDoc(doc(c.firestore(), 'requests/r_ali'), req());
    await setDoc(doc(c.firestore(), 'requests/r_can'), req({ passengerId: 'can', passenger: 'Can' }));
  });
});

test('only verified users read rides', async () => {
  await assertSucceeds(getDocs(collection(as('x'), 'rides')));
  await assertFails(getDocs(collection(as('x', false), 'rides')));
  await assertFails(getDocs(collection(env.unauthenticatedContext().firestore(), 'rides')));
});

test('a ride is created only for yourself and with valid fields', async () => {
  const db = as('driver');
  await assertSucceeds(setDoc(doc(db, 'rides/ok'), ride()));
  await assertFails(setDoc(doc(as('ali'), 'rides/x'), ride()));
  for (const bad of [{ price: 0 }, { price: '40' }, { seats: 9 }, { taken: 1 }, { time: '25:00' }, { days: [] }, { days: [8] }, { driver: '' }, { extra: 1 }]) {
    await assertFails(setDoc(doc(db, 'rides/x'), ride(bad)));
  }
});

test('only the driver changes a ride, and not its price', async () => {
  await assertSucceeds(updateDoc(doc(as('driver'), 'rides/r'), { cancelledOn: '2026-11-23' }));
  await assertFails(updateDoc(doc(as('driver'), 'rides/r'), { price: 99 }));
  await assertFails(updateDoc(doc(as('ali'), 'rides/r'), { cancelledOn: '2026-11-23' }));
  await assertFails(deleteDoc(doc(as('ali'), 'rides/r')));
});

test('requests are visible to their passenger and driver only', async () => {
  const mine = (uid, field) => getDocs(query(collection(as(uid), 'requests'), where(field, '==', uid)));
  await assertSucceeds(mine('ali', 'passengerId'));
  await assertSucceeds(mine('driver', 'driverId'));
  await assertFails(getDoc(doc(as('can'), 'requests/r_ali')));
  await assertFails(getDocs(collection(as('can'), 'requests')));
});

test('a request is made only as yourself, once, pending, to the real driver', async () => {
  const db = as('eda');
  const eda = (over) => req({ passengerId: 'eda', passenger: 'Eda', ...over });
  await assertFails(setDoc(doc(db, 'requests/r_eda'), eda({ status: 'approved' })));
  await assertFails(setDoc(doc(db, 'requests/r_eda'), eda({ driverId: 'can' })));
  await assertFails(setDoc(doc(db, 'requests/other'), eda()));
  await assertFails(setDoc(doc(db, 'requests/none_eda'), eda({ rideId: 'none' })));
  await assertFails(setDoc(doc(as('driver'), 'requests/r_driver'), req({ passengerId: 'driver' })));
  await assertFails(setDoc(doc(as('eda', false), 'requests/r_eda'), eda()));
  await assertSucceeds(setDoc(doc(db, 'requests/r_eda'), eda()));
  await assertFails(setDoc(doc(db, 'requests/r_eda'), eda({ passenger: 'Other' })));
});

test('passengers cannot approve themselves', async () => {
  await assertFails(updateDoc(doc(as('ali'), 'requests/r_ali'), { status: 'approved' }));
  await assertFails(approve(as('ali'), 'r_ali', 1));
});

test('approving takes a seat, and a full ride accepts no one', async () => {
  const db = as('driver');
  await assertFails(updateDoc(doc(db, 'requests/r_ali'), { status: 'approved' }));
  await assertSucceeds(approve(db, 'r_ali', 1));
  await assertFails(approve(db, 'r_can', 2));
  await assertFails(updateDoc(doc(db, 'requests/r_ali'), { status: 'rejected' }));
  await assertSucceeds(updateDoc(doc(db, 'requests/r_can'), { status: 'rejected' }));
});

test('only the passenger marks an absence', async () => {
  await assertSucceeds(updateDoc(doc(as('ali'), 'requests/r_ali'), { absentOn: '2026-11-23' }));
  await assertFails(updateDoc(doc(as('ali'), 'requests/r_ali'), { absentOn: 'today' }));
  await assertFails(updateDoc(doc(as('driver'), 'requests/r_ali'), { absentOn: '2026-11-23' }));
});
