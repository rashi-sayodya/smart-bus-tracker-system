import 'package:cloud_firestore/cloud_firestore.dart';

class JourneyReservationStore {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get _bookingsRef => _firestore.collection('bookings');

  Future<String> submitSeatReservation({
    required String busId,
    required String busName,
    required String routeName,
    required String userId,
    required String passengerName,
    required List<String> seatNumbers,
    required double totalPrice,
    required String travelDate,
  }) async {
    final currentlyBooked = await fetchBookedSeatsForDate(busId, travelDate);
    final overlaps = seatNumbers.where((seat) => currentlyBooked.contains(seat)).toList();

    if (overlaps.isNotEmpty) {
      throw 'Seat(s) ${overlaps.join(', ')} reserved already for date $travelDate.';
    }

    final docRef = await _bookingsRef.add({
      'busId': busId,
      'busName': busName,
      'routeName': routeName,
      'userId': userId,
      'passengerName': passengerName,
      'seatNumbers': seatNumbers,
      'totalPrice': totalPrice,
      'travelDate': travelDate,
      'createdAt': FieldValue.serverTimestamp(),
      'createdAtMillis': DateTime.now().millisecondsSinceEpoch,
      'status': 'confirmed',
    });

    return docRef.id;
  }

  Stream<List<String>> streamOccupiedSeats(String busId, String travelDate) {
    return _bookingsRef
        .where('busId', isEqualTo: busId)
        .snapshots()
        .map((snapshot) {
      List<String> booked = [];
      for (var doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final String docTravelDate = data['travelDate'] ?? '';
        final String status = data['status'] ?? '';

        if (docTravelDate == travelDate && status == 'confirmed') {
          final seats = List<String>.from(data['seatNumbers'] ?? []);
          booked.addAll(seats);
        }
      }
      return booked;
    });
  }

  Future<List<String>> fetchBookedSeatsForDate(String busId, String travelDate) async {
    final snapshot = await _bookingsRef.where('busId', isEqualTo: busId).get();
    List<String> booked = [];
    for (var doc in snapshot.docs) {
      final data = doc.data() as Map<String, dynamic>;
      final String docTravelDate = data['travelDate'] ?? '';
      final String status = data['status'] ?? '';

      if (docTravelDate == travelDate && status == 'confirmed') {
        final seats = List<String>.from(data['seatNumbers'] ?? []);
        booked.addAll(seats);
      }
    }
    return booked;
  }

  Stream<QuerySnapshot> streamUserBoardingPasses(String userId) {
    return _bookingsRef.where('userId', isEqualTo: userId).snapshots();
  }

  Stream<QuerySnapshot> streamGlobalReservations() {
    return _bookingsRef.snapshots();
  }

  Future<void> revokeReservation(String bookingId) async {
    await _bookingsRef.doc(bookingId).update({'status': 'cancelled'});
  }
}
