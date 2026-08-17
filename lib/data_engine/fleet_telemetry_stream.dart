import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';

class FleetTelemetryStream {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseDatabase _rtdb = FirebaseDatabase.instance;

  // =====================================================
  // FIRESTORE: FLEET OPERATIONS
  // =====================================================

  Future<void> addFleetVehicle({
    required String busId,
    required String busName,
    required String routeName,
    String? driverName,
    String? plateNumber,
  }) async {
    final existing = await _firestore.collection('buses').doc(busId).get();
    if (existing.exists) {
      throw 'A vehicle with ID "$busId" already exists.';
    }

    await _firestore.collection('buses').doc(busId).set({
      'busId': busId,
      'busName': busName,
      'routeName': routeName,
      'driverName': driverName ?? '',
      'plateNumber': plateNumber ?? '',
      'isActive': true,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateFleetVehicle({
    required String busId,
    required Map<String, dynamic> updateData,
  }) async {
    await _firestore.collection('buses').doc(busId).update(updateData);
  }

  Future<void> removeFleetVehicle(String busId) async {
    await _firestore.collection('buses').doc(busId).delete();
  }

  Stream<QuerySnapshot> watchFleetStream() {
    return _firestore
        .collection('buses')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<Map<String, dynamic>?> fetchVehicleDetails(String busId) async {
    final doc = await _firestore.collection('buses').doc(busId).get();
    if (doc.exists) {
      return doc.data();
    }
    return null;
  }

  Future<int> totalFleetCount() async {
    final snapshot = await _firestore.collection('buses').count().get();
    return snapshot.count ?? 0;
  }

  // =====================================================
  // REALTIME DATABASE: GPS TELEMETRY LISTENER
  // Path: busTracker/{busId}/
  //   ├── latitude, longitude, speed, satellites, online, timestamp
  // =====================================================

  Stream<DatabaseEvent> watchVehicleTelemetry(String busId) {
    return _rtdb.ref('busTracker/$busId').onValue;
  }

  Future<Map<String, dynamic>?> fetchTelemetrySnapshot(String busId) async {
    final snapshot = await _rtdb.ref('busTracker/$busId').get();
    if (snapshot.exists) {
      return Map<String, dynamic>.from(snapshot.value as Map);
    }
    return null;
  }

  Stream<DatabaseEvent> watchEntireFleetTelemetry() {
    return _rtdb.ref('busTracker').onValue;
  }

  // =====================================================
  // FIRESTORE: USER MANAGEMENT
  // =====================================================

  Stream<QuerySnapshot> watchUserDirectory() {
    return _firestore
        .collection('users')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<int> totalUserCount() async {
    final snapshot = await _firestore.collection('users').count().get();
    return snapshot.count ?? 0;
  }

  Future<void> modifyUserRole(String uid, String role) async {
    await _firestore.collection('users').doc(uid).update({'role': role});
  }

  Future<void> purgeUserRecord(String uid) async {
    await _firestore.collection('users').doc(uid).delete();
  }
}
