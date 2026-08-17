import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data_engine/journey_reservation_store.dart';
import '../data_engine/transit_session_manager.dart';
import '../style/transit_theme_palette.dart';

class CabinSeatSelector extends StatefulWidget {
  final String busId;
  final String busName;
  final String routeName;

  const CabinSeatSelector({
    super.key,
    required this.busId,
    required this.busName,
    required this.routeName,
  });

  @override
  State<CabinSeatSelector> createState() => _CabinSeatSelectorState();
}

class _CabinSeatSelectorState extends State<CabinSeatSelector> {
  final JourneyReservationStore _reservationStore = JourneyReservationStore();
  final TransitSessionManager _sessionManager = TransitSessionManager();

  late String _selectedDate;
  final List<String> _selectedSeats = [];
  final double _pricePerSeat = 850.0;
  bool _isSubmitting = false;

  final List<String> _dateOptions = [];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    for (int i = 0; i < 7; i++) {
      final date = now.add(Duration(days: i));
      final formatted = "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
      _dateOptions.add(formatted);
    }
    _selectedDate = _dateOptions.first;
  }

  Future<void> _handleConfirmBooking() async {
    final user = _sessionManager.activeUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in to complete booking')),
      );
      return;
    }

    if (_selectedSeats.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least 1 seat')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final totalPrice = _selectedSeats.length * _pricePerSeat;
      await _reservationStore.submitSeatReservation(
        busId: widget.busId,
        busName: widget.busName,
        routeName: widget.routeName,
        userId: user.uid,
        passengerName: user.displayName ?? user.email ?? 'Passenger',
        seatNumbers: _selectedSeats,
        totalPrice: totalPrice,
        travelDate: _selectedDate,
      );

      if (!mounted) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          backgroundColor: TransitThemePalette.surfaceCard,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: TransitThemePalette.emeraldNeon, size: 28),
              const SizedBox(width: 10),
              Text(
                'Reservation Confirmed!',
                style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Bus: ${widget.busName}', style: const TextStyle(color: TransitThemePalette.textSub)),
              Text('Route: ${widget.routeName}', style: const TextStyle(color: TransitThemePalette.textSub)),
              Text('Date: $_selectedDate', style: const TextStyle(color: TransitThemePalette.textSub)),
              Text('Seats: ${_selectedSeats.join(", ")}', style: const TextStyle(fontWeight: FontWeight.bold, color: TransitThemePalette.cyanPulse)),
              const SizedBox(height: 12),
              Text('Total Paid: LKR ${totalPrice.toStringAsFixed(2)}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: TransitThemePalette.emeraldNeon)),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text('View Pass Vault'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: TransitThemePalette.coralAlert,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TransitThemePalette.darkCanvas,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Cabin Seat Picker',
              style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              '${widget.busName} • ${widget.routeName}',
              style: const TextStyle(fontSize: 11, color: TransitThemePalette.textSub),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Date Pills Header
          Container(
            height: 70,
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _dateOptions.length,
              itemBuilder: (context, index) {
                final dateStr = _dateOptions[index];
                final isSelected = dateStr == _selectedDate;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedDate = dateStr;
                      _selectedSeats.clear();
                    });
                  },
                  child: Container(
                    margin: const EdgeInsets.only(right: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? TransitThemePalette.cyanPulse : TransitThemePalette.surfaceElevated,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected ? TransitThemePalette.cyanPulse : const Color(0xFF26354A),
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          dateStr,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isSelected ? const Color(0xFF050912) : TransitThemePalette.textMain,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Legend Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            color: TransitThemePalette.surfaceCard.withValues(alpha: 0.5),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildLegendItem('Available', TransitThemePalette.surfaceElevated, const BorderSide(color: TransitThemePalette.cyanPulse)),
                _buildLegendItem('Selected', TransitThemePalette.cyanPulse, null),
                _buildLegendItem('Booked', const Color(0xFF1E293B), null),
              ],
            ),
          ),

          // Bus Cabin Layout View
          Expanded(
            child: StreamBuilder<List<String>>(
              stream: _reservationStore.streamOccupiedSeats(widget.busId, _selectedDate),
              builder: (context, snapshot) {
                final bookedSeats = snapshot.data ?? [];

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: TransitThemePalette.surfaceCard,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: const Color(0xFF1E293B)),
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                          decoration: BoxDecoration(
                            color: TransitThemePalette.surfaceElevated,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFF26354A)),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.directions_bus_filled_rounded, color: TransitThemePalette.tealGlow, size: 20),
                                  SizedBox(width: 8),
                                  Text(
                                    'Driver Cockpit',
                                    style: TextStyle(fontSize: 12, color: TransitThemePalette.textDim, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                              Icon(Icons.shield_rounded, color: TransitThemePalette.textDim, size: 18),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        Column(
                          children: List.generate(10, (rowIndex) {
                            final rowNum = rowIndex + 1;
                            final seatA1 = 'A$rowNum';
                            final seatA2 = 'B$rowNum';
                            final seatB1 = 'C$rowNum';
                            final seatB2 = 'D$rowNum';

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Row(
                                children: [
                                  Expanded(child: _buildSeatTile(seatA1, bookedSeats)),
                                  const SizedBox(width: 8),
                                  Expanded(child: _buildSeatTile(seatA2, bookedSeats)),

                                  SizedBox(
                                    width: 32,
                                    child: Center(
                                      child: Text(
                                        '$rowNum',
                                        style: const TextStyle(fontSize: 10, color: TransitThemePalette.textDim),
                                      ),
                                    ),
                                  ),

                                  Expanded(child: _buildSeatTile(seatB1, bookedSeats)),
                                  const SizedBox(width: 8),
                                  Expanded(child: _buildSeatTile(seatB2, bookedSeats)),
                                ],
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Bottom Bar
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: TransitThemePalette.surfaceCard,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              border: Border.all(color: const Color(0xFF1E293B)),
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${_selectedSeats.length} Seats Selected',
                        style: const TextStyle(fontSize: 12, color: TransitThemePalette.textSub),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'LKR ${(_selectedSeats.length * _pricePerSeat).toStringAsFixed(2)}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: TransitThemePalette.emeraldNeon,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: (_selectedSeats.isEmpty || _isSubmitting) ? null : _handleConfirmBooking,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: TransitThemePalette.cyanPulse,
                      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF050912))),
                          )
                        : const Text('Checkout Seat Pass'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color bg, BorderSide? border) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(4),
            border: border != null ? Border.fromBorderSide(border) : null,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: TransitThemePalette.textSub),
        ),
      ],
    );
  }

  Widget _buildSeatTile(String seatNo, List<String> bookedSeats) {
    final isBooked = bookedSeats.contains(seatNo);
    final isSelected = _selectedSeats.contains(seatNo);

    Color bgColor = TransitThemePalette.surfaceElevated;
    Color textColor = TransitThemePalette.textMain;
    BorderSide borderSide = const BorderSide(color: Color(0xFF26354A));

    if (isBooked) {
      bgColor = const Color(0xFF1E293B);
      textColor = TransitThemePalette.textDim;
      borderSide = BorderSide.none;
    } else if (isSelected) {
      bgColor = TransitThemePalette.cyanPulse;
      textColor = const Color(0xFF050912);
      borderSide = const BorderSide(color: TransitThemePalette.cyanPulse);
    }

    return GestureDetector(
      onTap: isBooked
          ? null
          : () {
              setState(() {
                if (isSelected) {
                  _selectedSeats.remove(seatNo);
                } else {
                  _selectedSeats.add(seatNo);
                }
              });
            },
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.fromBorderSide(borderSide),
        ),
        child: Center(
          child: isBooked
              ? const Icon(Icons.lock_rounded, size: 14, color: TransitThemePalette.textDim)
              : Text(
                  seatNo,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
        ),
      ),
    );
  }
}
