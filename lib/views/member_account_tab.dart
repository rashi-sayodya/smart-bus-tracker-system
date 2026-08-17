import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data_engine/transit_session_manager.dart';
import '../style/transit_theme_palette.dart';
import 'command_center_dashboard.dart';
import 'transit_gateway_entry.dart';

class MemberAccountTab extends StatefulWidget {
  const MemberAccountTab({super.key});

  @override
  State<MemberAccountTab> createState() => _MemberAccountTabState();
}

class _MemberAccountTabState extends State<MemberAccountTab> {
  final TransitSessionManager _sessionManager = TransitSessionManager();
  String? _role;
  bool _loadingRole = true;

  @override
  void initState() {
    super.initState();
    _fetchUserRole();
  }

  Future<void> _fetchUserRole() async {
    final user = _sessionManager.activeUser;
    if (user != null) {
      final r = await _sessionManager.fetchRoleForUid(user.uid);
      if (mounted) {
        setState(() {
          _role = r;
          _loadingRole = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _sessionManager.activeUser;
    final name = user?.displayName ?? 'User';
    final email = user?.email ?? 'No email';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'U';

    return Scaffold(
      backgroundColor: TransitThemePalette.darkCanvas,
      appBar: AppBar(
        title: Text('Passenger Profile', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 10),

            Container(
              padding: const EdgeInsets.all(24),
              width: double.infinity,
              decoration: BoxDecoration(
                color: TransitThemePalette.surfaceCard,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFF1E293B)),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: TransitThemePalette.cyanPulse.withValues(alpha: 0.2),
                    child: Text(
                      initial,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: TransitThemePalette.cyanPulse,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    name,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: TransitThemePalette.textMain,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    email,
                    style: const TextStyle(fontSize: 13, color: TransitThemePalette.textDim),
                  ),
                  const SizedBox(height: 14),
                  if (!_loadingRole)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: _role == 'admin'
                            ? TransitThemePalette.amberSignal.withValues(alpha: 0.2)
                            : TransitThemePalette.cyanPulse.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: _role == 'admin' ? TransitThemePalette.amberSignal : TransitThemePalette.cyanPulse,
                        ),
                      ),
                      child: Text(
                        (_role ?? 'Passenger').toUpperCase(),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: _role == 'admin' ? TransitThemePalette.amberSignal : TransitThemePalette.cyanPulse,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            if (_role == 'admin') ...[
              Container(
                decoration: BoxDecoration(
                  gradient: TransitThemePalette.cyanGradient,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  leading: const Icon(Icons.admin_panel_settings_rounded, color: Color(0xFF050912)),
                  title: Text(
                    'Command Center Console',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF050912),
                    ),
                  ),
                  subtitle: const Text('Access admin fleet, users & reservations', style: TextStyle(color: Color(0xFF050912), fontSize: 11)),
                  trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Color(0xFF050912)),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CommandCenterDashboard()),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
            ],

            _buildTile(
              icon: Icons.shield_outlined,
              title: 'Privacy & Data Terms',
              onTap: () {},
            ),
            _buildTile(
              icon: Icons.help_outline_rounded,
              title: 'Transit Support & Help',
              onTap: () {},
            ),
            _buildTile(
              icon: Icons.info_outline_rounded,
              title: 'System Information',
              onTap: () {},
            ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () async {
                  await _sessionManager.terminateSession();
                  if (!context.mounted) return;
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const TransitGatewayEntry()),
                    (route) => false,
                  );
                },
                icon: const Icon(Icons.logout_rounded, color: TransitThemePalette.coralAlert),
                label: Text(
                  'Terminate Session',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.bold,
                    color: TransitThemePalette.coralAlert,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: TransitThemePalette.coralAlert.withValues(alpha: 0.15),
                  side: const BorderSide(color: TransitThemePalette.coralAlert),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: TransitThemePalette.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: ListTile(
        leading: Icon(icon, color: TransitThemePalette.cyanPulse, size: 22),
        title: Text(
          title,
          style: GoogleFonts.plusJakartaSans(fontSize: 14, color: TransitThemePalette.textMain),
        ),
        trailing: const Icon(Icons.chevron_right_rounded, color: TransitThemePalette.textDim),
        onTap: onTap,
      ),
    );
  }
}
