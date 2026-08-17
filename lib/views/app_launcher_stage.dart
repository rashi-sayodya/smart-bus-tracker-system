import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data_engine/transit_session_manager.dart';
import '../style/transit_theme_palette.dart';
import 'command_center_dashboard.dart';
import 'passenger_dock_scaffold.dart';
import 'transit_gateway_entry.dart';

class AppLauncherStage extends StatefulWidget {
  const AppLauncherStage({super.key});

  @override
  State<AppLauncherStage> createState() => _AppLauncherStageState();
}

class _AppLauncherStageState extends State<AppLauncherStage>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _scaleAnim;

  final TransitSessionManager _sessionManager = TransitSessionManager();

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1800),
      vsync: this,
    );

    _scaleAnim = Tween<double>(begin: 0.88, end: 1.04).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _pulseController.repeat(reverse: true);
    _initializeStartupSequence();
  }

  Future<void> _initializeStartupSequence() async {
    await Future.delayed(const Duration(milliseconds: 2200));
    if (!mounted) return;

    final user = _sessionManager.activeUser;
    if (user != null) {
      final role = await _sessionManager.fetchRoleForUid(user.uid);
      if (!mounted) return;

      if (role == 'admin') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const CommandCenterDashboard()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const PassengerDockScaffold()),
        );
      }
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const TransitGatewayEntry()),
      );
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: TransitThemePalette.appBgGradient,
        ),
        child: Stack(
          children: [
            Positioned(
              top: -60,
              right: -60,
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: TransitThemePalette.surfaceElevated,
                  boxShadow: [
                    BoxShadow(
                      color: TransitThemePalette.cyanPulse.withValues(alpha: 0.12),
                      blurRadius: 80,
                      spreadRadius: 20,
                    ),
                  ],
                ),
              ),
            ),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ScaleTransition(
                    scale: _scaleAnim,
                    child: Container(
                      width: 105,
                      height: 105,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: TransitThemePalette.cyanGradient,
                        boxShadow: [
                          BoxShadow(
                            color: TransitThemePalette.cyanPulse.withValues(alpha: 0.4),
                            blurRadius: 30,
                            spreadRadius: 3,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.radar_rounded,
                        size: 54,
                        color: Color(0xFF050912),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    'TransitPulse',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.5,
                      color: TransitThemePalette.textMain,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'NEXT-GEN TELEMETRY NETWORK',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2.0,
                      color: TransitThemePalette.cyanPulse,
                    ),
                  ),
                  const SizedBox(height: 48),
                  const SizedBox(
                    width: 26,
                    height: 26,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(TransitThemePalette.cyanPulse),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
