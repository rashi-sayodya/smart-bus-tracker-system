import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';

import '../data_engine/fleet_telemetry_stream.dart';
import '../data_engine/transit_session_manager.dart';
import '../style/transit_theme_palette.dart';
import 'cabin_seat_selector.dart';
import 'fleet_radar_view.dart';

class ExplorerDiscoveryTab extends StatefulWidget {
  const ExplorerDiscoveryTab({super.key});

  @override
  State<ExplorerDiscoveryTab> createState() => _ExplorerDiscoveryTabState();
}

class _ExplorerDiscoveryTabState extends State<ExplorerDiscoveryTab> {
  final FleetTelemetryStream _telemetryEngine = FleetTelemetryStream();
  final TransitSessionManager _sessionManager = TransitSessionManager();

  String _searchFilter = '';
  String _activeCategory = 'All';

  final List<String> _categoryOptions = ['All', 'Express', 'Urban', 'Intercity'];

  @override
  Widget build(BuildContext context) {
    final user = _sessionManager.activeUser;
    final userName = user?.displayName ?? 'Passenger';

    return Scaffold(
      backgroundColor: TransitThemePalette.darkCanvas,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome, $userName 👋',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: TransitThemePalette.textMain,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Live GPS Transit & Route Radar',
                        style: TextStyle(fontSize: 13, color: TransitThemePalette.textDim),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: TransitThemePalette.surfaceElevated,
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFF26354A)),
                    ),
                    child: const Icon(Icons.notifications_none_rounded, color: TransitThemePalette.cyanPulse),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              TextField(
                onChanged: (val) => setState(() => _searchFilter = val.toLowerCase()),
                style: const TextStyle(color: TransitThemePalette.textMain),
                decoration: InputDecoration(
                  hintText: 'Search bus ID, route, destination...',
                  prefixIcon: const Icon(Icons.search_rounded, color: TransitThemePalette.cyanPulse),
                  suffixIcon: _searchFilter.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded, color: TransitThemePalette.textDim),
                          onPressed: () => setState(() => _searchFilter = ''),
                        )
                      : null,
                ),
              ),

              const SizedBox(height: 20),

              SizedBox(
                height: 38,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _categoryOptions.length,
                  itemBuilder: (context, index) {
                    final cat = _categoryOptions[index];
                    final isSelected = cat == _activeCategory;
                    return GestureDetector(
                      onTap: () => setState(() => _activeCategory = cat),
                      child: Container(
                        margin: const EdgeInsets.only(right: 10),
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? TransitThemePalette.cyanPulse : TransitThemePalette.surfaceElevated,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected ? TransitThemePalette.cyanPulse : const Color(0xFF26354A),
                          ),
                        ),
                        child: Text(
                          cat,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isSelected ? const Color(0xFF050912) : TransitThemePalette.textMain,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 28),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Active Transit Fleet',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: TransitThemePalette.textMain,
                    ),
                  ),
                  const Text(
                    'Live Telemetry',
                    style: TextStyle(fontSize: 12, color: TransitThemePalette.cyanPulse, fontWeight: FontWeight.bold),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              StreamBuilder<QuerySnapshot>(
                stream: _telemetryEngine.watchFleetStream(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(40),
                        child: CircularProgressIndicator(color: TransitThemePalette.cyanPulse),
                      ),
                    );
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return Container(
                      padding: const EdgeInsets.all(30),
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: TransitThemePalette.surfaceCard,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFF1E293B)),
                      ),
                      child: const Column(
                        children: [
                          Icon(Icons.directions_bus_outlined, size: 48, color: TransitThemePalette.textDim),
                          SizedBox(height: 12),
                          Text('No transit vehicles active.', style: TextStyle(color: TransitThemePalette.textDim)),
                        ],
                      ),
                    );
                  }

                  final docs = snapshot.data!.docs.where((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    final busName = (data['busName'] ?? '').toString().toLowerCase();
                    final routeName = (data['routeName'] ?? '').toString().toLowerCase();
                    final busId = (data['busId'] ?? '').toString().toLowerCase();
                    return busName.contains(_searchFilter) ||
                        routeName.contains(_searchFilter) ||
                        busId.contains(_searchFilter);
                  }).toList();

                  if (docs.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(20.0),
                      child: Text('No vehicles match search.', style: TextStyle(color: TransitThemePalette.textDim)),
                    );
                  }

                  return Column(
                    children: docs.map((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      final String busId = data['busId'] ?? doc.id;
                      final String busName = data['busName'] ?? 'Bus';
                      final String routeName = data['routeName'] ?? 'Route';
                      final String driverName = data['driverName'] ?? '';
                      final String plateNumber = data['plateNumber'] ?? '';

                      return StreamBuilder<DatabaseEvent>(
                        stream: _telemetryEngine.watchVehicleTelemetry(busId),
                        builder: (context, rtdbSnapshot) {
                          bool isOnline = false;
                          double speed = 0.0;
                          if (rtdbSnapshot.hasData && rtdbSnapshot.data!.snapshot.value != null) {
                            final rtdbMap = Map<String, dynamic>.from(rtdbSnapshot.data!.snapshot.value as Map);
                            isOnline = (rtdbMap['online'] ?? false) as bool;
                            speed = (rtdbMap['speed'] ?? 0.0).toDouble();
                          }

                          return Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: TransitThemePalette.surfaceCard,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: const Color(0xFF1E293B)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            color: TransitThemePalette.surfaceElevated,
                                            borderRadius: BorderRadius.circular(14),
                                            border: Border.all(color: TransitThemePalette.cyanPulse.withValues(alpha: 0.3)),
                                          ),
                                          child: const Icon(Icons.directions_bus_rounded, color: TransitThemePalette.cyanPulse, size: 24),
                                        ),
                                        const SizedBox(width: 14),
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              busName,
                                              style: GoogleFonts.plusJakartaSans(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                color: TransitThemePalette.textMain,
                                              ),
                                            ),
                                            Text(
                                              'ID: $busId ${plateNumber.isNotEmpty ? "• $plateNumber" : ""}',
                                              style: const TextStyle(fontSize: 11, color: TransitThemePalette.textDim),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),

                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: isOnline
                                            ? TransitThemePalette.emeraldNeon.withValues(alpha: 0.15)
                                            : TransitThemePalette.coralAlert.withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(
                                            width: 6,
                                            height: 6,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: isOnline ? TransitThemePalette.emeraldNeon : TransitThemePalette.coralAlert,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            isOnline ? '${speed.toStringAsFixed(0)} km/h' : 'Offline',
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              color: isOnline ? TransitThemePalette.emeraldNeon : TransitThemePalette.coralAlert,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 16),

                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: TransitThemePalette.surfaceElevated,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.route_rounded, size: 16, color: TransitThemePalette.tealGlow),
                                      const SizedBox(width: 8),
                                      Text(
                                        routeName,
                                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: TransitThemePalette.textSub),
                                      ),
                                      if (driverName.isNotEmpty) ...[
                                        const Spacer(),
                                        const Icon(Icons.person_outline, size: 14, color: TransitThemePalette.textDim),
                                        const SizedBox(width: 4),
                                        Text(
                                          driverName,
                                          style: const TextStyle(fontSize: 11, color: TransitThemePalette.textDim),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),

                                const SizedBox(height: 16),

                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => FleetRadarView(
                                                busId: busId,
                                                busName: busName,
                                                routeName: routeName,
                                              ),
                                            ),
                                          );
                                        },
                                        icon: const Icon(Icons.radar_rounded, size: 18),
                                        label: const Text('Live Telemetry'),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: TransitThemePalette.cyanPulse,
                                          side: const BorderSide(color: TransitThemePalette.cyanPulse),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => CabinSeatSelector(
                                                busId: busId,
                                                busName: busName,
                                                routeName: routeName,
                                              ),
                                            ),
                                          );
                                        },
                                        icon: const Icon(Icons.event_seat_rounded, size: 18),
                                        label: const Text('Book Seats'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: TransitThemePalette.cyanPulse,
                                          foregroundColor: const Color(0xFF050912),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
