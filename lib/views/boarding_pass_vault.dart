import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../data_engine/journey_reservation_store.dart';
import '../data_engine/transit_session_manager.dart';
import '../style/transit_theme_palette.dart';

class BoardingPassVault extends StatefulWidget {
  const BoardingPassVault({super.key});

  @override
  State<BoardingPassVault> createState() => _BoardingPassVaultState();
}

class _BoardingPassVaultState extends State<BoardingPassVault> {
  final JourneyReservationStore _reservationStore = JourneyReservationStore();
  final TransitSessionManager _sessionManager = TransitSessionManager();

  @override
  Widget build(BuildContext context) {
    final user = _sessionManager.activeUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Please log in to view your boarding passes')),
      );
    }

    return Scaffold(
      backgroundColor: TransitThemePalette.darkCanvas,
      appBar: AppBar(
        title: Text(
          'Digital Boarding Pass Vault',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _reservationStore.streamUserBoardingPasses(user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: TransitThemePalette.cyanPulse));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.confirmation_number_outlined, size: 64, color: TransitThemePalette.textDim.withValues(alpha: 0.5)),
                  const SizedBox(height: 16),
                  Text(
                    'Vault Empty',
                    style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  const Text('Reserve seats on active transit routes to generate passes.', style: TextStyle(color: TransitThemePalette.textDim)),
                ],
              ),
            );
          }

          final docs = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;
              final String busName = data['busName'] ?? 'Vehicle';
              final String routeName = data['routeName'] ?? 'Route';
              final String travelDate = data['travelDate'] ?? 'Date';
              final List<dynamic> seatNumbers = data['seatNumbers'] ?? [];
              final double totalPrice = (data['totalPrice'] ?? 0.0).toDouble();
              final String status = data['status'] ?? 'confirmed';
              final bool isCancelled = status == 'cancelled';

              return Container(
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: TransitThemePalette.surfaceCard,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: isCancelled ? TransitThemePalette.coralAlert.withValues(alpha: 0.3) : const Color(0xFF1E293B),
                  ),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isCancelled ? TransitThemePalette.coralAlert.withValues(alpha: 0.1) : TransitThemePalette.surfaceElevated,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.directions_bus_rounded, color: TransitThemePalette.cyanPulse, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                busName,
                                style: GoogleFonts.plusJakartaSans(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: isCancelled
                                  ? TransitThemePalette.coralAlert.withValues(alpha: 0.2)
                                  : TransitThemePalette.emeraldNeon.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              status.toUpperCase(),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: isCancelled ? TransitThemePalette.coralAlert : TransitThemePalette.emeraldNeon,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Route Pathway', style: TextStyle(fontSize: 11, color: TransitThemePalette.textDim)),
                                  const SizedBox(height: 2),
                                  Text(
                                    routeName,
                                    style: const TextStyle(fontWeight: FontWeight.w600, color: TransitThemePalette.textMain),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  const Text('Departure Date', style: TextStyle(fontSize: 11, color: TransitThemePalette.textDim)),
                                  const SizedBox(height: 2),
                                  Text(
                                    travelDate,
                                    style: const TextStyle(fontWeight: FontWeight.w600, color: TransitThemePalette.textMain),
                                  ),
                                ],
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),
                          const Divider(color: Color(0xFF1E293B)),
                          const SizedBox(height: 12),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Reserved Seats', style: TextStyle(fontSize: 11, color: TransitThemePalette.textDim)),
                                  const SizedBox(height: 4),
                                  Wrap(
                                    spacing: 4,
                                    children: seatNumbers
                                        .map(
                                          (s) => Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: TransitThemePalette.cyanPulse.withValues(alpha: 0.15),
                                              borderRadius: BorderRadius.circular(6),
                                              border: Border.all(color: TransitThemePalette.cyanPulse.withValues(alpha: 0.4)),
                                            ),
                                            child: Text(
                                              s.toString(),
                                              style: const TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                                color: TransitThemePalette.cyanPulse,
                                              ),
                                            ),
                                          ),
                                        )
                                        .toList(),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  const Text('Total Amount', style: TextStyle(fontSize: 11, color: TransitThemePalette.textDim)),
                                  const SizedBox(height: 2),
                                  Text(
                                    'LKR ${totalPrice.toStringAsFixed(2)}',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: TransitThemePalette.emeraldNeon,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    Row(
                      children: List.generate(
                        30,
                        (index) => Expanded(
                          child: Container(
                            height: 1,
                            color: index % 2 == 0 ? Colors.transparent : const Color(0xFF26354A),
                          ),
                        ),
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          const Icon(Icons.qr_code_2_rounded, size: 36, color: TransitThemePalette.textSub),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'PASS ID: ${doc.id.substring(0, 8).toUpperCase()}',
                                  style: const TextStyle(fontSize: 10, fontFamily: 'Monospace', color: TransitThemePalette.textDim),
                                ),
                                const Text(
                                  'Scan barcode at bus entryway',
                                  style: TextStyle(fontSize: 11, color: TransitThemePalette.textSub),
                                ),
                              ],
                            ),
                          ),
                          if (!isCancelled)
                            TextButton(
                              onPressed: () async {
                                final confirm = await showDialog<bool>(
                                  context: context,
                                  builder: (_) => AlertDialog(
                                    backgroundColor: TransitThemePalette.surfaceCard,
                                    title: const Text('Revoke Boarding Pass?'),
                                    content: const Text('Cancel this seat reservation?'),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep Pass')),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(backgroundColor: TransitThemePalette.coralAlert),
                                        onPressed: () => Navigator.pop(context, true),
                                        child: const Text('Revoke Pass'),
                                      ),
                                    ],
                                  ),
                                );
                                if (confirm == true) {
                                  await _reservationStore.revokeReservation(doc.id);
                                }
                              },
                              style: TextButton.styleFrom(foregroundColor: TransitThemePalette.coralAlert),
                              child: const Text('Cancel'),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
