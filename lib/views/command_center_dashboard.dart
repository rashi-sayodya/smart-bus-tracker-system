import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../data_engine/fleet_telemetry_stream.dart';
import '../data_engine/journey_reservation_store.dart';
import '../data_engine/transit_session_manager.dart';
import '../style/transit_theme_palette.dart';
import 'passenger_dock_scaffold.dart';
import 'transit_gateway_entry.dart';

class CommandCenterDashboard extends StatefulWidget {
  const CommandCenterDashboard({super.key});

  @override
  State<CommandCenterDashboard> createState() => _CommandCenterDashboardState();
}

class _CommandCenterDashboardState extends State<CommandCenterDashboard>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final FleetTelemetryStream _telemetryEngine = FleetTelemetryStream();
  final JourneyReservationStore _reservationStore = JourneyReservationStore();
  final TransitSessionManager _sessionManager = TransitSessionManager();

  int _vehicleCount = 0;
  int _userCount = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadMetrics();
  }

  Future<void> _loadMetrics() async {
    final buses = await _telemetryEngine.totalFleetCount();
    final users = await _telemetryEngine.totalUserCount();
    if (mounted) {
      setState(() {
        _vehicleCount = buses;
        _userCount = users;
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showAddVehicleSheet() {
    final busIdCtrl = TextEditingController();
    final busNameCtrl = TextEditingController();
    final routeNameCtrl = TextEditingController();
    final driverNameCtrl = TextEditingController();
    final plateNumberCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool isSaving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: TransitThemePalette.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                top: 24,
                left: 24,
                right: 24,
              ),
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Register Vehicle',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: TransitThemePalette.textMain,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, color: TransitThemePalette.textDim),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: busIdCtrl,
                        decoration: const InputDecoration(hintText: 'Bus ID (e.g. bus01)'),
                        validator: (v) => v == null || v.trim().isEmpty ? 'Bus ID required' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: busNameCtrl,
                        decoration: const InputDecoration(hintText: 'Bus Name (e.g. Rapid Line A)'),
                        validator: (v) => v == null || v.trim().isEmpty ? 'Bus name required' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: routeNameCtrl,
                        decoration: const InputDecoration(hintText: 'Route Pathway (e.g. Colombo - Kandy)'),
                        validator: (v) => v == null || v.trim().isEmpty ? 'Route required' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: driverNameCtrl,
                        decoration: const InputDecoration(hintText: 'Driver Name (Optional)'),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: plateNumberCtrl,
                        decoration: const InputDecoration(hintText: 'Plate Number (Optional)'),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: isSaving
                              ? null
                              : () async {
                                  if (!formKey.currentState!.validate()) return;
                                  setModalState(() => isSaving = true);
                                  try {
                                    await _telemetryEngine.addFleetVehicle(
                                      busId: busIdCtrl.text.trim(),
                                      busName: busNameCtrl.text.trim(),
                                      routeName: routeNameCtrl.text.trim(),
                                      driverName: driverNameCtrl.text.trim(),
                                      plateNumber: plateNumberCtrl.text.trim(),
                                    );
                                    if (ctx.mounted) Navigator.pop(ctx);
                                    _loadMetrics();
                                  } catch (e) {
                                    if (ctx.mounted) {
                                      ScaffoldMessenger.of(ctx).showSnackBar(
                                        SnackBar(content: Text(e.toString()), backgroundColor: TransitThemePalette.coralAlert),
                                      );
                                    }
                                  } finally {
                                    if (ctx.mounted) setModalState(() => isSaving = false);
                                  }
                                },
                          child: isSaving
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF050912))),
                                )
                              : const Text('Add Vehicle to Fleet'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _sessionManager.activeUser;

    return Scaffold(
      backgroundColor: TransitThemePalette.darkCanvas,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: TransitThemePalette.amberSignal.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.admin_panel_settings_rounded, color: TransitThemePalette.amberSignal, size: 20),
            ),
            const SizedBox(width: 10),
            Text(
              'Command Center',
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.swap_horiz_rounded, color: TransitThemePalette.cyanPulse),
            tooltip: 'Switch to Passenger View',
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const PassengerDockScaffold()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: TransitThemePalette.coralAlert),
            onPressed: () async {
              await _sessionManager.terminateSession();
              if (!context.mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const TransitGatewayEntry()),
                (route) => false,
              );
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: TransitThemePalette.cyanPulse,
          labelColor: TransitThemePalette.cyanPulse,
          unselectedLabelColor: TransitThemePalette.textDim,
          labelStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 13),
          tabs: const [
            Tab(text: 'Fleet Directory'),
            Tab(text: 'User Directory'),
            Tab(text: 'All Passes'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddVehicleSheet,
        backgroundColor: TransitThemePalette.cyanPulse,
        foregroundColor: const Color(0xFF050912),
        icon: const Icon(Icons.add_rounded),
        label: Text('New Vehicle', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: TransitThemePalette.surfaceCard,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF1E293B)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildMetricItem('Vehicles', '$_vehicleCount', Icons.directions_bus_rounded, TransitThemePalette.cyanPulse),
                Container(width: 1, height: 36, color: const Color(0xFF26354A)),
                _buildMetricItem('Users', '$_userCount', Icons.group_rounded, TransitThemePalette.tealGlow),
                Container(width: 1, height: 36, color: const Color(0xFF26354A)),
                _buildMetricItem('Operator', user?.displayName?.split(' ').first ?? 'Admin', Icons.verified_user_rounded, TransitThemePalette.amberSignal),
              ],
            ),
          ),

          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildFleetTab(),
                _buildUserTab(),
                _buildPassesTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricItem(String label, String value, IconData icon, Color color) {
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
        Text(
          value,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: TransitThemePalette.textMain,
          ),
        ),
      ],
    );
  }

  Widget _buildFleetTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: _telemetryEngine.watchFleetStream(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: TransitThemePalette.cyanPulse));
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(
            child: Text('No vehicles registered. Tap "New Vehicle" to register.', style: TextStyle(color: TransitThemePalette.textDim)),
          );
        }

        final docs = snapshot.data!.docs;

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final doc = docs[index];
            final data = doc.data() as Map<String, dynamic>;
            final busId = data['busId'] ?? doc.id;
            final busName = data['busName'] ?? 'Vehicle';
            final routeName = data['routeName'] ?? 'Route';
            final driverName = data['driverName'] ?? '';
            final plateNumber = data['plateNumber'] ?? '';
            final isActive = (data['isActive'] ?? true) as bool;

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: TransitThemePalette.surfaceCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF1E293B)),
              ),
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: TransitThemePalette.surfaceElevated,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.directions_bus_rounded, color: TransitThemePalette.cyanPulse),
                ),
                title: Text(busName, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold)),
                subtitle: Text('$routeName • ID: $busId\nPlate: ${plateNumber.isEmpty ? "N/A" : plateNumber} | Driver: ${driverName.isEmpty ? "N/A" : driverName}', style: const TextStyle(fontSize: 11, color: TransitThemePalette.textDim)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Switch(
                      value: isActive,
                      activeThumbColor: TransitThemePalette.emeraldNeon,
                      onChanged: (val) {
                        _telemetryEngine.updateFleetVehicle(busId: busId, updateData: {'isActive': val});
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded, color: TransitThemePalette.coralAlert),
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (_) => AlertDialog(
                            backgroundColor: TransitThemePalette.surfaceCard,
                            title: const Text('Delete Vehicle?'),
                            content: Text('Remove "$busName" ($busId) from fleet?'),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(backgroundColor: TransitThemePalette.coralAlert),
                                onPressed: () => Navigator.pop(context, true),
                                child: const Text('Delete'),
                              ),
                            ],
                          ),
                        );
                        if (confirm == true) {
                          await _telemetryEngine.removeFleetVehicle(busId);
                          _loadMetrics();
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildUserTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: _telemetryEngine.watchUserDirectory(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: TransitThemePalette.cyanPulse));
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text('No users in directory.', style: TextStyle(color: TransitThemePalette.textDim)));
        }

        final docs = snapshot.data!.docs;

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final doc = docs[index];
            final data = doc.data() as Map<String, dynamic>;
            final uid = doc.id;
            final name = data['name'] ?? 'User';
            final email = data['email'] ?? 'No email';
            final role = data['role'] ?? 'passenger';

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: TransitThemePalette.surfaceCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF1E293B)),
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: role == 'admin' ? TransitThemePalette.amberSignal.withValues(alpha: 0.2) : TransitThemePalette.cyanPulse.withValues(alpha: 0.2),
                  child: Text(
                    name.isNotEmpty ? name[0].toUpperCase() : 'U',
                    style: TextStyle(
                      color: role == 'admin' ? TransitThemePalette.amberSignal : TransitThemePalette.cyanPulse,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                title: Text(name, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold)),
                subtitle: Text(email, style: const TextStyle(fontSize: 12, color: TransitThemePalette.textDim)),
                trailing: PopupMenuButton<String>(
                  color: TransitThemePalette.surfaceElevated,
                  icon: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: role == 'admin' ? TransitThemePalette.amberSignal.withValues(alpha: 0.2) : TransitThemePalette.cyanPulse.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      role.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: role == 'admin' ? TransitThemePalette.amberSignal : TransitThemePalette.cyanPulse,
                      ),
                    ),
                  ),
                  onSelected: (newRole) async {
                    if (newRole == 'delete') {
                      await _telemetryEngine.purgeUserRecord(uid);
                      _loadMetrics();
                    } else {
                      await _telemetryEngine.modifyUserRole(uid, newRole);
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: 'passenger', child: Text('Passenger Role')),
                    const PopupMenuItem(value: 'admin', child: Text('Admin Role')),
                    const PopupMenuDivider(),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Text('Purge Account', style: TextStyle(color: TransitThemePalette.coralAlert)),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPassesTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: _reservationStore.streamGlobalReservations(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: TransitThemePalette.cyanPulse));
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text('No boarding passes found.', style: TextStyle(color: TransitThemePalette.textDim)));
        }

        final docs = snapshot.data!.docs;

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final doc = docs[index];
            final data = doc.data() as Map<String, dynamic>;
            final busName = data['busName'] ?? 'Vehicle';
            final passengerName = data['passengerName'] ?? 'Passenger';
            final travelDate = data['travelDate'] ?? 'Date';
            final List<dynamic> seats = data['seatNumbers'] ?? [];
            final double price = (data['totalPrice'] ?? 0.0).toDouble();
            final status = data['status'] ?? 'confirmed';

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: TransitThemePalette.surfaceCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF1E293B)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(passengerName, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 15)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: status == 'confirmed' ? TransitThemePalette.emeraldNeon.withValues(alpha: 0.2) : TransitThemePalette.coralAlert.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          status.toUpperCase(),
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: status == 'confirmed' ? TransitThemePalette.emeraldNeon : TransitThemePalette.coralAlert,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text('$busName • Date: $travelDate', style: const TextStyle(fontSize: 12, color: TransitThemePalette.textSub)),
                  Text('Seats: ${seats.join(", ")} | LKR ${price.toStringAsFixed(2)}', style: const TextStyle(fontSize: 12, color: TransitThemePalette.cyanPulse, fontWeight: FontWeight.bold)),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
