import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_database/firebase_database.dart';

import '../data_engine/fleet_telemetry_stream.dart';
import '../style/transit_theme_palette.dart';
import 'cabin_seat_selector.dart';

class FleetRadarView extends StatefulWidget {
  final String busId;
  final String busName;
  final String routeName;

  const FleetRadarView({
    super.key,
    required this.busId,
    required this.busName,
    required this.routeName,
  });

  @override
  State<FleetRadarView> createState() => _FleetRadarViewState();
}

class _FleetRadarViewState extends State<FleetRadarView> {
  final FleetTelemetryStream _telemetryEngine = FleetTelemetryStream();
  final MapController _mapController = MapController();

  LatLng _currentLocation = const LatLng(6.927079, 79.861244);
  double _speed = 0.0;
  int _satellites = 0;
  bool _isOnline = false;
  bool _hasInitialPos = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        leading: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: TransitThemePalette.surfaceCard.withValues(alpha: 0.85),
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFF26354A)),
          ),
          child: IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: TransitThemePalette.textMain, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.busName,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: TransitThemePalette.textMain,
              ),
            ),
            Text(
              widget.routeName,
              style: const TextStyle(fontSize: 11, color: TransitThemePalette.textSub),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _isOnline
                  ? TransitThemePalette.emeraldNeon.withValues(alpha: 0.2)
                  : TransitThemePalette.coralAlert.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: _isOnline ? TransitThemePalette.emeraldNeon : TransitThemePalette.coralAlert,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _isOnline ? TransitThemePalette.emeraldNeon : TransitThemePalette.coralAlert,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  _isOnline ? 'LIVE' : 'OFFLINE',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: _isOnline ? TransitThemePalette.emeraldNeon : TransitThemePalette.coralAlert,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: StreamBuilder<DatabaseEvent>(
        stream: _telemetryEngine.watchVehicleTelemetry(widget.busId),
        builder: (context, snapshot) {
          if (snapshot.hasData && snapshot.data!.snapshot.value != null) {
            final data = Map<String, dynamic>.from(snapshot.data!.snapshot.value as Map);
            final double lat = (data['latitude'] ?? 6.927079).toDouble();
            final double lng = (data['longitude'] ?? 79.861244).toDouble();
            _speed = (data['speed'] ?? 0.0).toDouble();
            _satellites = (data['satellites'] ?? 0).toInt();
            _isOnline = (data['online'] ?? false) as bool;

            _currentLocation = LatLng(lat, lng);

            if (!_hasInitialPos) {
              _hasInitialPos = true;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _mapController.move(_currentLocation, 15.0);
              });
            }
          }

          return Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: _currentLocation,
                  initialZoom: 15.0,
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.bustrackerapp',
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: _currentLocation,
                        width: 70,
                        height: 70,
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: TransitThemePalette.surfaceCard,
                                shape: BoxShape.circle,
                                border: Border.all(color: TransitThemePalette.cyanPulse, width: 2),
                                boxShadow: [
                                  BoxShadow(
                                    color: TransitThemePalette.cyanPulse.withValues(alpha: 0.5),
                                    blurRadius: 16,
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.directions_bus_rounded,
                                color: TransitThemePalette.cyanPulse,
                                size: 26,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: TransitThemePalette.surfaceCard,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${_speed.toStringAsFixed(1)} km/h',
                                style: const TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: TransitThemePalette.textMain,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              // Telemetry Drawer Card
              Positioned(
                bottom: 24,
                left: 16,
                right: 16,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: TransitThemePalette.surfaceCard.withValues(alpha: 0.95),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFF1E293B)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildGaugeItem(
                            icon: Icons.speed_rounded,
                            label: 'Speed',
                            value: _speed.toStringAsFixed(1),
                            unit: 'km/h',
                            color: TransitThemePalette.cyanPulse,
                          ),
                          Container(width: 1, height: 40, color: const Color(0xFF26354A)),
                          _buildGaugeItem(
                            icon: Icons.satellite_alt_rounded,
                            label: 'Satellites',
                            value: '$_satellites',
                            unit: 'active',
                            color: TransitThemePalette.tealGlow,
                          ),
                          Container(width: 1, height: 40, color: const Color(0xFF26354A)),
                          _buildGaugeItem(
                            icon: Icons.my_location_rounded,
                            label: 'Coordinates',
                            value: _currentLocation.latitude.toStringAsFixed(3),
                            unit: _currentLocation.longitude.toStringAsFixed(3),
                            color: TransitThemePalette.emeraldNeon,
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),
                      const Divider(color: Color(0xFF1E293B)),
                      const SizedBox(height: 12),

                      Row(
                        children: [
                          IconButton.filledTonal(
                            onPressed: () {
                              _mapController.move(_currentLocation, 16.0);
                            },
                            icon: const Icon(Icons.gps_fixed_rounded),
                            style: IconButton.styleFrom(
                              backgroundColor: TransitThemePalette.surfaceElevated,
                              foregroundColor: TransitThemePalette.cyanPulse,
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
                                      busId: widget.busId,
                                      busName: widget.busName,
                                      routeName: widget.routeName,
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.event_seat_rounded, size: 20),
                              label: const Text('Reserve Seat Now'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: TransitThemePalette.cyanPulse,
                                foregroundColor: const Color(0xFF050912),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildGaugeItem({
    required IconData icon,
    required String label,
    required String value,
    required String unit,
    required Color color,
  }) {
    return Column(
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(label, style: const TextStyle(fontSize: 11, color: TransitThemePalette.textDim)),
          ],
        ),
        const SizedBox(height: 4),
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: value,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: TransitThemePalette.textMain,
                ),
              ),
              TextSpan(
                text: ' $unit',
                style: const TextStyle(fontSize: 10, color: TransitThemePalette.textSub),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
